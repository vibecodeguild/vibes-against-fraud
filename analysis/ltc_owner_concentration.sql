/*
Question: Which disclosed LTC owners or parent organizations span the most
          California facilities, and which owner pairs recur together?
Tables: ltc_ownership_relationships_2024,
        v_ltc_facility_financial_enforcement_2024
Date: 2026-07-18

Names come from in-process 2024 facility disclosures. Common names and name
variants need independent identity verification before public attribution.
*/

WITH owner_facilities AS (
    SELECT DISTINCT
        UPPER(TRIM(REGEXP_REPLACE(related_name, '[^A-Za-z0-9]+', ' ', 'g'))) AS owner_name,
        LPAD(CAST(facility_id AS VARCHAR), 9, '0') AS hcai_id
    FROM ltc_ownership_relationships_2024
    WHERE relationship_type = 'owner_5pct_or_more'
      AND related_name IS NOT NULL
      AND UPPER(TRIM(related_name)) NOT IN ('NONE', 'N/A', 'NA', 'UNKNOWN', 'NOT APPLICABLE')
),
owner_summary AS (
    SELECT
        o.owner_name,
        COUNT(*) AS facility_count,
        SUM(f.healthcare_revenue) AS combined_healthcare_revenue,
        SUM(f.net_income) AS combined_net_income,
        SUM(f.enforcement_actions) AS enforcement_actions,
        SUM(f.death_related_actions) AS death_related_actions,
        SUM(f.final_penalty_amount) AS final_penalty_amount,
        SUM(f.penalty_balance_due) AS penalty_balance_due
    FROM owner_facilities o
    JOIN v_ltc_facility_financial_enforcement_2024 f USING (hcai_id)
    GROUP BY o.owner_name
),
owner_pairs_undirected AS (
    SELECT
        a.owner_name AS owner_a,
        b.owner_name AS owner_b,
        COUNT(*) AS shared_facilities
    FROM owner_facilities a
    JOIN owner_facilities b
      ON a.hcai_id = b.hcai_id
     AND a.owner_name < b.owner_name
    GROUP BY 1, 2
),
owner_pairs AS (
    SELECT owner_a, owner_b, shared_facilities FROM owner_pairs_undirected
    UNION ALL
    SELECT owner_b AS owner_a, owner_a AS owner_b, shared_facilities FROM owner_pairs_undirected
),
largest_pair AS (
    SELECT *
    FROM owner_pairs
    QUALIFY ROW_NUMBER() OVER (PARTITION BY owner_a ORDER BY shared_facilities DESC, owner_b) = 1
)
SELECT
    s.*,
    p.owner_b AS most_frequent_co_owner,
    p.shared_facilities
FROM owner_summary s
LEFT JOIN largest_pair p ON p.owner_a = s.owner_name
WHERE s.facility_count >= 5
ORDER BY s.facility_count DESC, s.combined_healthcare_revenue DESC;
