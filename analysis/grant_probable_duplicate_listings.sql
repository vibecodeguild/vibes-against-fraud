/*
Question: Does the Grants Portal contain the same apparent award reported by
          more than one agency, inflating naive portfolio totals?
Tables: v_grant_awards, d_entity_names, d_entities
Date: 2026-07-18

Pairs require the same resolved recipient, normalized project title, award
amount, and fiscal year but different agencies. They are probable duplicate
portal listings, not duplicate payments; source award documents must confirm.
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
        g.award_amount
    FROM v_grant_awards g
    JOIN d_entity_names n
      ON n.source_table = 'grant_awards'
     AND n.raw_name = g.RecipientName
    JOIN d_entities e USING (entity_id)
    WHERE g.ProjectTitle IS NOT NULL
      AND g.award_amount > 0
),
duplicate_groups AS (
    SELECT
        entity_id,
        canonical_name,
        normalized_title,
        mode(ProjectTitle) AS project_title,
        award_amount,
        FiscalYear,
        COUNT(*) AS listing_count,
        COUNT(DISTINCT AgencyDept) AS agency_count,
        string_agg(AgencyDept, ' | ' ORDER BY AgencyDept) AS reporting_agencies,
        string_agg(CAST(PortalID AS VARCHAR), ',' ORDER BY PortalID) AS portal_ids
    FROM awards
    GROUP BY entity_id, canonical_name, normalized_title, award_amount, FiscalYear
    HAVING COUNT(DISTINCT AgencyDept) > 1
)
SELECT
    *,
    ROUND(award_amount * listing_count, 2) AS listed_total,
    ROUND(award_amount * (listing_count - 1), 2) AS potential_duplicate_excess
FROM duplicate_groups
ORDER BY potential_duplicate_excess DESC;
