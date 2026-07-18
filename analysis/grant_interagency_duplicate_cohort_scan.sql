/*
Question: Are there other multi-award cohorts in the California Grants Portal
          that appear to be published by two different agencies?
Tables: v_grant_awards
Date: 2026-07-18

Conservative screen:
  - same fiscal year and exact award amount
  - different agencies
  - non-generic project titles with Jaro-Winkler similarity >= 0.90
  - recipient similarity >= 0.75, unless title similarity is >= 0.96
  - mutual best row match within each GrantID pair

This is a candidate generator, not proof of duplication. Exact-amount matching
will miss amended/mistyped amounts (such as Livingston B Street in F-012), and
string thresholds will miss materially renamed projects. Every candidate cohort
must be checked against official award documents.
*/

WITH base AS (
    SELECT
        g.*,
        REGEXP_REPLACE(UPPER(COALESCE(ProjectTitle, '')), '[^A-Z0-9]', '', 'g')
            AS normalized_title,
        REGEXP_REPLACE(UPPER(COALESCE(RecipientName, '')), '[^A-Z0-9]', '', 'g')
            AS normalized_recipient
    FROM v_grant_awards g
    WHERE award_amount > 0
),
raw_candidates AS (
    SELECT
        a.GrantID AS grant_id_a,
        b.GrantID AS grant_id_b,
        a.AgencyDept AS agency_a,
        b.AgencyDept AS agency_b,
        a.PortalID AS portal_id_a,
        b.PortalID AS portal_id_b,
        a.ProjectTitle AS project_title_a,
        b.ProjectTitle AS project_title_b,
        a.RecipientName AS recipient_a,
        b.RecipientName AS recipient_b,
        a.FiscalYear,
        a.award_amount,
        JARO_WINKLER_SIMILARITY(a.normalized_title, b.normalized_title)
            AS title_similarity,
        JARO_WINKLER_SIMILARITY(a.normalized_recipient, b.normalized_recipient)
            AS recipient_similarity
    FROM base a
    JOIN base b
      ON a.FiscalYear = b.FiscalYear
     AND a.award_amount = b.award_amount
     AND a.AgencyDept <> b.AgencyDept
     AND a.PortalID < b.PortalID
    WHERE LENGTH(a.normalized_title) >= 8
      AND LENGTH(b.normalized_title) >= 8
      AND a.normalized_title NOT IN ('GRANTAWARD', 'GRANTPROGRAM', 'GRANTFUNDING')
      AND b.normalized_title NOT IN ('GRANTAWARD', 'GRANTPROGRAM', 'GRANTFUNDING')
      AND JARO_WINKLER_SIMILARITY(a.normalized_title, b.normalized_title) >= 0.90
      AND (
          JARO_WINKLER_SIMILARITY(a.normalized_recipient, b.normalized_recipient) >= 0.75
          OR JARO_WINKLER_SIMILARITY(a.normalized_title, b.normalized_title) >= 0.96
      )
),
ranked AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY grant_id_a, grant_id_b, portal_id_a
            ORDER BY title_similarity DESC, recipient_similarity DESC, portal_id_b
        ) AS rank_for_a,
        ROW_NUMBER() OVER (
            PARTITION BY grant_id_a, grant_id_b, portal_id_b
            ORDER BY title_similarity DESC, recipient_similarity DESC, portal_id_a
        ) AS rank_for_b
    FROM raw_candidates
),
matched AS (
    SELECT * EXCLUDE (rank_for_a, rank_for_b)
    FROM ranked
    WHERE rank_for_a = 1 AND rank_for_b = 1
),
grant_sizes AS (
    SELECT GrantID, COUNT(*) AS grant_rows, SUM(award_amount) AS grant_total
    FROM v_grant_awards
    GROUP BY GrantID
),
cohorts AS (
    SELECT
        m.grant_id_a,
        m.grant_id_b,
        m.agency_a,
        m.agency_b,
        COUNT(*) AS matched_rows,
        SUM(m.award_amount) AS matched_amount,
        MIN(m.title_similarity) AS minimum_title_similarity,
        AVG(m.title_similarity) AS average_title_similarity,
        MIN(m.recipient_similarity) AS minimum_recipient_similarity,
        sa.grant_rows AS grant_rows_a,
        sb.grant_rows AS grant_rows_b
    FROM matched m
    JOIN grant_sizes sa ON sa.GrantID = m.grant_id_a
    JOIN grant_sizes sb ON sb.GrantID = m.grant_id_b
    GROUP BY ALL
)
SELECT
    grant_id_a,
    grant_id_b,
    agency_a,
    agency_b,
    matched_rows,
    ROUND(matched_amount, 0) AS matched_amount,
    grant_rows_a,
    grant_rows_b,
    ROUND(matched_rows * 100.0 / LEAST(grant_rows_a, grant_rows_b), 1)
        AS smaller_cohort_coverage_pct,
    ROUND(minimum_title_similarity, 3) AS minimum_title_similarity,
    ROUND(average_title_similarity, 3) AS average_title_similarity,
    ROUND(minimum_recipient_similarity, 3) AS minimum_recipient_similarity
FROM cohorts
WHERE matched_rows >= 2
ORDER BY matched_amount DESC, matched_rows DESC;
