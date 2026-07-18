/*
Question: How do the 136 LTC facilities disclosing Mark Hancock and/or Jason
          Murray as >=5% owners compare with locally matched investor-owned SNFs?
Tables: ltc_ownership_relationships_2024, ltc_financial_selected_2024,
        ltc_related_party_transactions_2024,
        v_ltc_facility_financial_enforcement_2024
Date: 2026-07-18

Method: each cluster facility is compared with up to five non-cluster,
investor-owned SNFs in the same county having the closest average bed count.
Results require at least three peers. The 2024 reports are in process/unaudited.
Historical enforcement measures are normalized per 100 average beds.
*/

CREATE OR REPLACE VIEW v_ltc_hancock_murray_matched_peers AS
WITH owner_cluster AS (
    SELECT DISTINCT LPAD(CAST(facility_id AS VARCHAR), 9, '0') AS hcai_id
    FROM ltc_ownership_relationships_2024
    WHERE relationship_type = 'owner_5pct_or_more'
      AND UPPER(TRIM(related_name)) IN ('MARK HANCOCK', 'JASON MURRAY')
),
latest_financial AS (
    SELECT *, LPAD(CAST(FAC_NO AS VARCHAR), 9, '0') AS hcai_id
    FROM ltc_financial_selected_2024
    WHERE FAC_NO IS NOT NULL
    QUALIFY ROW_NUMBER() OVER (
        PARTITION BY FAC_NO ORDER BY END_DATE DESC NULLS LAST, DAY_PER DESC NULLS LAST
    ) = 1
),
related_transactions AS (
    SELECT
        LPAD(CAST(facility_id AS VARCHAR), 9, '0') AS hcai_id,
        report_end_date,
        COUNT(*) AS related_transaction_lines,
        SUM(COALESCE(transaction_amount, 0)) AS gross_related_transactions,
        SUM(COALESCE(adjustment_amount, 0)) AS related_transaction_adjustments
    FROM ltc_related_party_transactions_2024
    GROUP BY 1, 2
),
metrics AS (
    SELECT
        f.hcai_id,
        f.FAC_NAME AS facility_name,
        f.COUNTY AS county,
        f.BED_AVG AS average_beds,
        f.LIC_CAT AS license_category,
        f.TYPE_CNTRL AS control_type,
        f.END_DATE AS report_end_date,
        f.TOT_HC_REV / NULLIF(f.DAY_TOTL, 0) AS revenue_per_patient_day,
        (f.EXP_SAL + f.EXP_BEN) / NULLIF(f.DAY_TOTL, 0) AS labor_cost_per_patient_day,
        f.EXP_LEASE / NULLIF(f.DAY_TOTL, 0) AS lease_cost_per_patient_day,
        f.PRDHR_TOTL / NULLIF(f.DAY_TOTL, 0) AS productive_hours_per_patient_day,
        f.NET_INCOME / NULLIF(f.TOT_HC_REV, 0) AS net_margin,
        COALESCE(t.gross_related_transactions, 0) / NULLIF(f.TOT_HC_REV, 0)
            AS gross_related_transactions_pct_revenue,
        COALESCE(t.related_transaction_lines, 0) AS related_transaction_lines,
        COALESCE(t.gross_related_transactions, 0) AS gross_related_transactions,
        COALESCE(t.related_transaction_adjustments, 0) AS related_transaction_adjustments,
        v.enforcement_actions / NULLIF(f.BED_AVG, 0) * 100 AS actions_per_100_beds,
        v.death_related_actions / NULLIF(f.BED_AVG, 0) * 100 AS death_actions_per_100_beds,
        v.final_penalty_amount / NULLIF(f.BED_AVG, 0) AS penalties_per_bed
    FROM latest_financial f
    LEFT JOIN related_transactions t
      ON t.hcai_id = f.hcai_id
     AND t.report_end_date = f.END_DATE
    LEFT JOIN v_ltc_facility_financial_enforcement_2024 v ON v.hcai_id = f.hcai_id
),
cluster AS (
    SELECT m.* FROM metrics m JOIN owner_cluster USING (hcai_id)
),
eligible_peers AS (
    SELECT m.*
    FROM metrics m
    LEFT JOIN owner_cluster c USING (hcai_id)
    WHERE c.hcai_id IS NULL
      AND m.license_category = 'SNF'
      AND m.control_type = 'Investor Owned'
),
nearest_peers AS (
    SELECT c.hcai_id, p.* EXCLUDE (hcai_id)
    FROM cluster c
    JOIN eligible_peers p ON p.county = c.county
    QUALIFY ROW_NUMBER() OVER (
        PARTITION BY c.hcai_id
        ORDER BY ABS(p.average_beds - c.average_beds), p.hcai_id
    ) <= 5
),
peer_medians AS (
    SELECT
        hcai_id,
        COUNT(*) AS peer_count,
        MEDIAN(revenue_per_patient_day) AS peer_revenue_per_patient_day,
        MEDIAN(labor_cost_per_patient_day) AS peer_labor_cost_per_patient_day,
        MEDIAN(lease_cost_per_patient_day) AS peer_lease_cost_per_patient_day,
        MEDIAN(productive_hours_per_patient_day) AS peer_productive_hours_per_patient_day,
        MEDIAN(net_margin) AS peer_net_margin,
        MEDIAN(gross_related_transactions_pct_revenue)
            AS peer_gross_related_transactions_pct_revenue,
        MEDIAN(actions_per_100_beds) AS peer_actions_per_100_beds,
        MEDIAN(death_actions_per_100_beds) AS peer_death_actions_per_100_beds,
        MEDIAN(penalties_per_bed) AS peer_penalties_per_bed
    FROM nearest_peers
    GROUP BY hcai_id
    HAVING COUNT(*) >= 3
)
SELECT
    c.*,
    p.* EXCLUDE (hcai_id),
    (c.revenue_per_patient_day / NULLIF(p.peer_revenue_per_patient_day, 0) - 1)
        AS revenue_premium,
    (c.labor_cost_per_patient_day / NULLIF(p.peer_labor_cost_per_patient_day, 0) - 1)
        AS labor_cost_premium,
    (c.lease_cost_per_patient_day / NULLIF(p.peer_lease_cost_per_patient_day, 0) - 1)
        AS lease_cost_premium,
    c.productive_hours_per_patient_day - p.peer_productive_hours_per_patient_day
        AS productive_hours_delta,
    c.net_margin - p.peer_net_margin AS net_margin_delta,
    c.gross_related_transactions_pct_revenue
        - p.peer_gross_related_transactions_pct_revenue AS related_transactions_share_delta,
    c.actions_per_100_beds - p.peer_actions_per_100_beds AS actions_delta_per_100_beds,
    c.death_actions_per_100_beds - p.peer_death_actions_per_100_beds
        AS death_actions_delta_per_100_beds,
    c.penalties_per_bed - p.peer_penalties_per_bed AS penalty_delta_per_bed
FROM cluster c
JOIN peer_medians p USING (hcai_id);

SELECT
    COUNT(*) AS matched_facilities,
    ROUND(MEDIAN(revenue_premium) * 100, 1) AS median_revenue_premium_pct,
    ROUND(MEDIAN(labor_cost_premium) * 100, 1) AS median_labor_cost_premium_pct,
    ROUND(MEDIAN(lease_cost_premium) * 100, 1) AS median_lease_cost_premium_pct,
    ROUND(MEDIAN(productive_hours_delta), 2) AS median_hours_delta,
    ROUND(MEDIAN(net_margin_delta) * 100, 2) AS median_margin_delta_points,
    ROUND(MEDIAN(related_transactions_share_delta) * 100, 2)
        AS median_related_transactions_share_delta_points,
    ROUND(MEDIAN(actions_delta_per_100_beds), 2) AS median_actions_delta_per_100_beds,
    ROUND(MEDIAN(death_actions_delta_per_100_beds), 2)
        AS median_death_actions_delta_per_100_beds,
    ROUND(MEDIAN(penalty_delta_per_bed), 0) AS median_penalty_delta_per_bed
FROM v_ltc_hancock_murray_matched_peers;
