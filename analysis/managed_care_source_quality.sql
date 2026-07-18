/*
Question: Do the newly ingested managed-care enrollment and DMHC enforcement
          sources have the expected date coverage and basic integrity?
Tables: medi_cal_managed_care_enrollment, dmhc_enforcement_actions
Date: 2026-07-18
*/

WITH enrollment_stats AS (
    SELECT
        MIN("Enrollment Month") AS enrollment_min_month,
        MAX("Enrollment Month") AS enrollment_max_month,
        COUNT(*) AS enrollment_rows,
        COUNT(DISTINCT "Plan Name") AS enrollment_plan_names,
        COUNT(DISTINCT County) AS enrollment_counties,
        COUNT(*) FILTER (WHERE column7 IS NOT NULL) AS nonempty_trailing_column
    FROM medi_cal_managed_care_enrollment
),
enforcement_stats AS (
    SELECT
        MIN(ActionDate) AS enforcement_min_date,
        MAX(ActionDate) AS enforcement_max_date,
        COUNT(*) AS enforcement_rows,
        COUNT(DISTINCT OrganizationName) AS enforcement_organizations,
        COUNT(*) FILTER (WHERE PenaltyAmount > 0) AS actions_with_penalty,
        SUM(PenaltyAmount) AS total_penalties
    FROM dmhc_enforcement_actions
)
SELECT *
FROM enrollment_stats
CROSS JOIN enforcement_stats;
