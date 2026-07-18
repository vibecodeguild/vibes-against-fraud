/*
Question: Which facilities had the largest open enforcement-penalty balances
          in the CDPH snapshot through 2024-06-30?
Table: v_health_facility_enforcement_actions
Date: 2026-07-18

An open balance can reflect an appeal, payment timing, adjustment, collection
process, or stale source status. It is a review lead, not proof of nonpayment or
misconduct. The workbook is a historical snapshot, not current receivables.
*/

WITH open_actions AS (
    SELECT *
    FROM v_health_facility_enforcement_actions
    WHERE disposition = 'Open'
      AND balance_due > 0
),
facility_summary AS (
    SELECT
        facility_id,
        mode(facility_name) AS facility_name,
        mode(long_term_care_status) AS long_term_care_status,
        COUNT(*) AS open_actions,
        COUNT(*) FILTER (WHERE appealed) AS appealed_actions,
        MIN(penalty_issue_date) AS oldest_issue_date,
        MAX(penalty_issue_date) AS newest_issue_date,
        ROUND(SUM(final_penalty_amount), 2) AS final_penalty_amount,
        ROUND(SUM(collected_amount), 2) AS collected_amount,
        ROUND(SUM(balance_due), 2) AS balance_due
    FROM open_actions
    GROUP BY facility_id
)
SELECT *
FROM facility_summary
ORDER BY balance_due DESC, open_actions DESC
LIMIT 50;
