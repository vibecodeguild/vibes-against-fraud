/*
Question: Which non-government grant recipients received overlapping awards
          from different agencies for identical or highly similar projects?
Tables: v_grant_awards, d_entity_names, d_entities
Date: 2026-07-18

This is a candidate generator. Similar titles and overlapping dates may reflect
legitimate braided funding, phased work, or required matching funds. Each pair
requires abstracts, budgets, and deliverables before it becomes a finding.
*/

WITH awards AS (
    SELECT
        n.entity_id,
        e.canonical_name,
        g.PortalID,
        g.GrantID,
        g.FiscalYear,
        g.AgencyDept,
        g.ProjectTitle,
        trim(regexp_replace(lower(g.ProjectTitle), '[^a-z0-9]+', ' ', 'g')) AS normalized_title,
        g.RecipientType,
        g.RecipientName,
        g.award_amount,
        g.project_start,
        g.project_end,
        g.CountiesServed
    FROM v_grant_awards g
    JOIN d_entity_names n
      ON n.source_table = 'grant_awards'
     AND n.raw_name = g.RecipientName
    JOIN d_entities e USING (entity_id)
    WHERE g.RecipientType IN ('Nonprofit', 'Business', 'Other Legal Entity', 'Tribal Government')
      AND g.award_amount > 0
      AND g.ProjectTitle IS NOT NULL
),
pairs AS (
    SELECT
        a.entity_id,
        a.canonical_name,
        a.RecipientType,
        a.PortalID AS portal_id_a,
        b.PortalID AS portal_id_b,
        a.AgencyDept AS agency_a,
        b.AgencyDept AS agency_b,
        a.ProjectTitle AS project_a,
        b.ProjectTitle AS project_b,
        a.award_amount AS amount_a,
        b.award_amount AS amount_b,
        a.project_start AS start_a,
        a.project_end AS end_a,
        b.project_start AS start_b,
        b.project_end AS end_b,
        a.CountiesServed AS counties_a,
        b.CountiesServed AS counties_b,
        jaro_winkler_similarity(a.normalized_title, b.normalized_title) AS title_similarity,
        a.normalized_title = b.normalized_title AS identical_normalized_title
    FROM awards a
    JOIN awards b
      ON a.entity_id = b.entity_id
     AND a.PortalID < b.PortalID
     AND a.AgencyDept <> b.AgencyDept
     AND COALESCE(a.project_start, DATE '1900-01-01') <= COALESCE(b.project_end, DATE '9999-12-31')
     AND COALESCE(b.project_start, DATE '1900-01-01') <= COALESCE(a.project_end, DATE '9999-12-31')
    WHERE jaro_winkler_similarity(a.normalized_title, b.normalized_title) >= 0.88
)
SELECT
    *,
    ROUND(amount_a + amount_b, 2) AS combined_award_amount,
    CASE
        WHEN identical_normalized_title THEN 'identical-title overlap'
        WHEN title_similarity >= 0.95 THEN 'very-similar-title overlap'
        ELSE 'similar-title overlap'
    END AS candidate_type
FROM pairs
ORDER BY
    identical_normalized_title DESC,
    title_similarity DESC,
    combined_award_amount DESC
LIMIT 200;
