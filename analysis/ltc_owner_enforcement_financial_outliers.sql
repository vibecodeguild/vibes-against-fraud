/*
Question: Which long-term-care facilities and disclosed owner/parent groups combine
          high financial exposure, unusual cost/profit signals, and enforcement history?
Tables: ltc_financial_selected_2024, ltc_financial_selected_2022,
        ltc_ownership_relationships_2024, licensed_facility_crosswalk,
        health_facility_enforcement_actions
Date: 2026-07-18

Important: the 2024 financial reports are marked "In Process" and are not audited.
The score is a triage device, not evidence of fraud or poor quality of care.
*/

CREATE OR REPLACE VIEW v_ltc_facility_financial_enforcement_2024 AS
WITH latest_2024 AS (
    SELECT *
    FROM ltc_financial_selected_2024
    WHERE FAC_NO IS NOT NULL
    QUALIFY ROW_NUMBER() OVER (
        PARTITION BY FAC_NO ORDER BY END_DATE DESC NULLS LAST, DAY_PER DESC NULLS LAST
    ) = 1
),
latest_2022 AS (
    SELECT FAC_NO, END_DATE, TOT_HC_REV, TOT_HC_EXP, NET_INCOME, EXP_LEASE
    FROM ltc_financial_selected_2022
    WHERE FAC_NO IS NOT NULL
    QUALIFY ROW_NUMBER() OVER (
        PARTITION BY FAC_NO ORDER BY END_DATE DESC NULLS LAST, DAY_PER DESC NULLS LAST
    ) = 1
),
facility_map AS (
    SELECT DISTINCT
        LPAD(HCAI_ID, 9, '0') AS hcai_id,
        LPAD(ELMS_FACID, 9, '0') AS elms_facility_id
    FROM licensed_facility_crosswalk
    WHERE HCAI_ID IS NOT NULL AND ELMS_FACID IS NOT NULL
),
enforcement_dedup AS (
    SELECT DISTINCT
        FACID, PENALTY_NUMBER, EVENTID, PENALTY_ISSUE_DATE, PENALTY_TYPE,
        TOTAL_AMOUNT_DUE_FINAL, TOTAL_BALANCE_DUE, DEATH_RELATED
    FROM health_facility_enforcement_actions
),
enforcement AS (
    SELECT
        m.hcai_id,
        COUNT(*) AS enforcement_actions,
        COUNT(*) FILTER (
            WHERE UPPER(COALESCE(e.DEATH_RELATED, '')) IN ('Y', 'YES', 'TRUE')
        ) AS death_related_actions,
        SUM(COALESCE(e.TOTAL_AMOUNT_DUE_FINAL, 0)) AS final_penalty_amount,
        SUM(COALESCE(e.TOTAL_BALANCE_DUE, 0)) AS penalty_balance_due,
        MAX(e.PENALTY_ISSUE_DATE) AS latest_penalty_date
    FROM facility_map m
    JOIN enforcement_dedup e ON e.FACID = m.elms_facility_id
    GROUP BY m.hcai_id
),
relationships AS (
    SELECT
        LPAD(CAST(facility_id AS VARCHAR), 9, '0') AS hcai_id,
        COUNT(DISTINCT CASE WHEN relationship_type = 'owner_5pct_or_more' THEN related_name END)
            AS disclosed_owner_count,
        STRING_AGG(DISTINCT CASE WHEN relationship_type = 'parent_organization' THEN related_name END, '; ')
            AS disclosed_parent_names
    FROM ltc_ownership_relationships_2024
    GROUP BY 1
),
base AS (
    SELECT
        LPAD(CAST(f.FAC_NO AS VARCHAR), 9, '0') AS hcai_id,
        f.FAC_NAME AS facility_name,
        f.COUNTY AS county,
        f.TYPE_CNTRL AS control_type,
        f.LEGAL_ORG AS legal_organization,
        f.END_DATE AS report_end_date,
        f.DATA_IND AS report_status,
        f.RELATED AS related_party_indicator,
        f.PARENT AS reported_parent,
        r.disclosed_parent_names,
        COALESCE(r.disclosed_owner_count, 0) AS disclosed_owner_count,
        f.BED_AVG AS average_beds,
        f.DAY_TOTL AS patient_days,
        f.OCCUP AS occupancy,
        f.TOT_HC_REV AS healthcare_revenue,
        f.TOT_HC_EXP AS healthcare_expense,
        f.NET_INCOME AS net_income,
        f.EXP_LEASE AS lease_expense,
        f.EXP_SAL AS salary_expense,
        f.EXP_BEN AS benefit_expense,
        f.REL_PAY_CR AS current_related_party_payables,
        f.REL_PAY_LT AS long_term_related_party_payables,
        f.TOT_ASST AS total_assets,
        p.TOT_HC_REV AS healthcare_revenue_2022,
        p.NET_INCOME AS net_income_2022,
        CASE WHEN f.TOT_HC_REV > 0 THEN f.NET_INCOME / f.TOT_HC_REV END AS net_margin,
        CASE WHEN f.DAY_TOTL > 0 THEN f.EXP_LEASE / f.DAY_TOTL END AS lease_expense_per_patient_day,
        CASE WHEN p.TOT_HC_REV > 0 THEN (f.TOT_HC_REV - p.TOT_HC_REV) / p.TOT_HC_REV END
            AS revenue_change_vs_2022,
        COALESCE(e.enforcement_actions, 0) AS enforcement_actions,
        COALESCE(e.death_related_actions, 0) AS death_related_actions,
        COALESCE(e.final_penalty_amount, 0) AS final_penalty_amount,
        COALESCE(e.penalty_balance_due, 0) AS penalty_balance_due,
        e.latest_penalty_date
    FROM latest_2024 f
    LEFT JOIN latest_2022 p ON p.FAC_NO = f.FAC_NO
    LEFT JOIN enforcement e ON e.hcai_id = LPAD(CAST(f.FAC_NO AS VARCHAR), 9, '0')
    LEFT JOIN relationships r ON r.hcai_id = LPAD(CAST(f.FAC_NO AS VARCHAR), 9, '0')
),
ranked AS (
    SELECT
        *,
        PERCENT_RANK() OVER (ORDER BY enforcement_actions) AS enforcement_rank,
        PERCENT_RANK() OVER (ORDER BY penalty_balance_due) AS balance_rank,
        PERCENT_RANK() OVER (ORDER BY net_margin NULLS FIRST) AS margin_rank,
        PERCENT_RANK() OVER (ORDER BY lease_expense_per_patient_day NULLS FIRST) AS lease_rank,
        PERCENT_RANK() OVER (ORDER BY total_assets NULLS FIRST) AS asset_rank
    FROM base
)
SELECT
    *,
    ROUND(
        30 * enforcement_rank
        + 15 * LEAST(death_related_actions / 3.0, 1)
        + 15 * balance_rank
        + 15 * margin_rank
        + 10 * lease_rank
        + 10 * CASE WHEN related_party_indicator THEN 1 ELSE 0 END
        + 5 * asset_rank,
        1
    ) AS review_priority_score,
    CASE
        WHEN review_priority_score >= 75 THEN 'high'
        WHEN review_priority_score >= 55 THEN 'medium'
        ELSE 'lower'
    END AS review_tier
FROM ranked;

CREATE OR REPLACE VIEW v_ltc_owner_group_review_2024 AS
WITH names AS (
    SELECT DISTINCT
        LPAD(CAST(facility_id AS VARCHAR), 9, '0') AS hcai_id,
        relationship_type,
        UPPER(TRIM(REGEXP_REPLACE(related_name, '[^A-Za-z0-9]+', ' ', 'g'))) AS normalized_related_name,
        related_name
    FROM ltc_ownership_relationships_2024
    WHERE related_name IS NOT NULL
      AND LENGTH(TRIM(related_name)) >= 3
      AND UPPER(TRIM(related_name)) NOT IN ('NONE', 'N/A', 'NA', 'UNKNOWN', 'NOT APPLICABLE')
),
grouped AS (
    SELECT
        n.normalized_related_name,
        ANY_VALUE(n.related_name) AS example_disclosed_name,
        STRING_AGG(DISTINCT n.relationship_type, ', ') AS relationship_types,
        COUNT(DISTINCT n.hcai_id) AS facility_count,
        SUM(f.healthcare_revenue) AS combined_healthcare_revenue,
        SUM(f.net_income) AS combined_net_income,
        SUM(f.lease_expense) AS combined_lease_expense,
        SUM(f.enforcement_actions) AS enforcement_actions,
        SUM(f.death_related_actions) AS death_related_actions,
        SUM(f.final_penalty_amount) AS final_penalty_amount,
        SUM(f.penalty_balance_due) AS penalty_balance_due,
        AVG(f.review_priority_score) AS average_facility_review_score,
        MAX(f.review_priority_score) AS maximum_facility_review_score
    FROM names n
    JOIN v_ltc_facility_financial_enforcement_2024 f USING (hcai_id)
    GROUP BY n.normalized_related_name
)
SELECT *
FROM grouped
WHERE facility_count >= 2 OR enforcement_actions >= 3;

SELECT
    hcai_id, facility_name, county, reported_parent,
    healthcare_revenue, net_income, net_margin,
    lease_expense_per_patient_day, enforcement_actions,
    death_related_actions, final_penalty_amount, penalty_balance_due,
    review_priority_score, review_tier
FROM v_ltc_facility_financial_enforcement_2024
ORDER BY review_priority_score DESC
LIMIT 30;
