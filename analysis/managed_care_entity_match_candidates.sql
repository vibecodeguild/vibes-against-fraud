/*
Question: How many enrollment and DMHC organization names can be safely mapped
          to current capitation plan names under the project entity-resolution
          thresholds?
Tables: v_medi_cal_capitation_rates, v_medi_cal_managed_care_enrollment,
        dmhc_enforcement_actions
Date: 2026-07-18

This query audits candidates only. It does not join these names in a finding.
*/

WITH current_capitation AS (
    SELECT DISTINCT plan_name
    FROM v_medi_cal_capitation_rates
    WHERE plan_name IS NOT NULL
      AND calendar_year = (
          SELECT MAX(r2.calendar_year)
          FROM v_medi_cal_capitation_rates r2
          WHERE r2.source_model = v_medi_cal_capitation_rates.source_model
      )
),
anchors AS (
    SELECT
        plan_name AS canonical_name,
        trim(regexp_replace(lower(plan_name), '[^a-z0-9]+', ' ', 'g')) AS normalized_name
    FROM current_capitation
),
source_names AS (
    SELECT DISTINCT
        'v_medi_cal_managed_care_enrollment' AS source_table,
        regexp_replace(plan_name, '/[^/]+$', '') AS raw_name
    FROM v_medi_cal_managed_care_enrollment
    WHERE plan_name IS NOT NULL

    UNION ALL

    SELECT DISTINCT
        'dmhc_enforcement_actions',
        OrganizationName
    FROM dmhc_enforcement_actions
    WHERE OrganizationType = 'Health Plan'
      AND OrganizationName IS NOT NULL
),
normalized_sources AS (
    SELECT
        source_table,
        raw_name,
        trim(regexp_replace(lower(raw_name), '[^a-z0-9]+', ' ', 'g')) AS normalized_name
    FROM source_names
),
ranked_matches AS (
    SELECT
        s.source_table,
        s.raw_name,
        a.canonical_name,
        jaro_winkler_similarity(s.normalized_name, a.normalized_name) AS confidence,
        row_number() OVER (
            PARTITION BY s.source_table, s.raw_name
            ORDER BY jaro_winkler_similarity(s.normalized_name, a.normalized_name) DESC,
                     a.canonical_name
        ) AS match_rank
    FROM normalized_sources s
    CROSS JOIN anchors a
),
best_matches AS (
    SELECT
        source_table,
        raw_name,
        canonical_name,
        confidence,
        CASE
            WHEN confidence >= 0.95 THEN 'auto_accept'
            WHEN confidence >= 0.85 THEN 'human_review'
            ELSE 'new_entity'
        END AS disposition
    FROM ranked_matches
    WHERE match_rank = 1
)
SELECT
    source_table,
    disposition,
    COUNT(*) AS distinct_names,
    MIN(confidence) AS min_confidence,
    MAX(confidence) AS max_confidence
FROM best_matches
GROUP BY 1, 2
ORDER BY 1, 2;
