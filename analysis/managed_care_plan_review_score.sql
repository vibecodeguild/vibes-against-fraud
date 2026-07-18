/*
Question: Which current Medi-Cal medical plan groups warrant priority review
          based on scale, enrollment growth, rate pressure, and independent
          DMHC enforcement history?
Tables: d_managed_care_plans, d_managed_care_plan_names,
        v_medi_cal_managed_care_enrollment, v_medi_cal_capitation_rates,
        dmhc_enforcement_actions
Date: 2026-07-18

This is a triage score, not a fraud score. `relative_exposure_index` multiplies
enrollment by a median published rate cell only to rank scale; it is NOT an
actual or estimated payment because category-of-aid mix is unavailable.
*/

CREATE OR REPLACE VIEW v_managed_care_plan_review_score AS
WITH enrollment_by_month AS (
    SELECT
        n.plan_key,
        e.enrollment_month,
        SUM(e.enrollee_count) AS enrollment
    FROM v_medi_cal_managed_care_enrollment e
    JOIN d_managed_care_plan_names n
      ON n.source_table = 'v_medi_cal_managed_care_enrollment'
     AND n.raw_name = e.plan_name
    GROUP BY 1, 2
),
enrollment_dates AS (
    SELECT MAX(enrollment_month) AS latest_month FROM enrollment_by_month
),
enrollment_summary AS (
    SELECT
        m.plan_key,
        MAX(m.enrollment) FILTER (WHERE m.enrollment_month = d.latest_month) AS latest_enrollment,
        MAX(m.enrollment) FILTER (WHERE m.enrollment_month = d.latest_month - INTERVAL 12 MONTH) AS enrollment_12m_prior
    FROM enrollment_by_month m
    CROSS JOIN enrollment_dates d
    GROUP BY 1
),
rate_cells AS (
    SELECT
        n.plan_key,
        r.calendar_year,
        r.county,
        median(COALESCE(r.midpoint, (r.lower_bound + r.upper_bound) / 2.0)) AS median_rate
    FROM v_medi_cal_capitation_rates r
    JOIN d_managed_care_plan_names n
      ON n.source_table = 'v_medi_cal_capitation_rates'
     AND n.raw_name = r.plan_name
    GROUP BY 1, 2, 3
),
latest_rate_year AS (
    SELECT plan_key, MAX(calendar_year) AS latest_year
    FROM rate_cells
    GROUP BY 1
),
rate_summary AS (
    SELECT
        r.plan_key,
        MAX(l.latest_year) AS latest_rate_year,
        median(r.median_rate) FILTER (WHERE r.calendar_year = l.latest_year) AS latest_median_rate,
        median(r.median_rate) FILTER (WHERE r.calendar_year = l.latest_year - 1) AS prior_median_rate
    FROM rate_cells r
    JOIN latest_rate_year l USING (plan_key)
    GROUP BY 1
),
latest_enrollment_detail AS (
    SELECT
        n.plan_key,
        e.county,
        SUM(e.enrollee_count) AS enrollment
    FROM v_medi_cal_managed_care_enrollment e
    JOIN d_managed_care_plan_names n
      ON n.source_table = 'v_medi_cal_managed_care_enrollment'
     AND n.raw_name = e.plan_name
    WHERE e.enrollment_month = (SELECT latest_month FROM enrollment_dates)
    GROUP BY 1, 2
),
relative_exposure AS (
    SELECT
        e.plan_key,
        SUM(e.enrollment * r.median_rate) AS relative_exposure_index,
        SUM(e.enrollment) FILTER (WHERE r.median_rate IS NOT NULL) AS enrollment_with_rate_match
    FROM latest_enrollment_detail e
    LEFT JOIN rate_cells r
      ON r.plan_key = e.plan_key
     AND r.county = e.county
     AND r.calendar_year = (SELECT latest_year FROM latest_rate_year y WHERE y.plan_key = e.plan_key)
    GROUP BY 1
),
dmhc_dates AS (
    SELECT MAX(ActionDate) AS latest_action_date FROM dmhc_enforcement_actions
),
enforcement_summary AS (
    SELECT
        n.plan_key,
        COUNT(*) AS enforcement_actions_all_time,
        SUM(COALESCE(a.PenaltyAmount, 0)) AS penalties_all_time,
        COUNT(*) FILTER (WHERE a.ActionDate >= d.latest_action_date - INTERVAL 5 YEAR) AS enforcement_actions_5y,
        SUM(COALESCE(a.PenaltyAmount, 0)) FILTER (
            WHERE a.ActionDate >= d.latest_action_date - INTERVAL 5 YEAR
        ) AS penalties_5y,
        MAX(a.ActionDate) AS latest_enforcement_action
    FROM dmhc_enforcement_actions a
    JOIN d_managed_care_plan_names n
      ON n.source_table = 'dmhc_enforcement_actions'
     AND n.raw_name = a.OrganizationName
    CROSS JOIN dmhc_dates d
    GROUP BY 1
),
metrics AS (
    SELECT
        p.plan_key,
        p.canonical_name,
        e.latest_enrollment,
        e.enrollment_12m_prior,
        e.latest_enrollment - e.enrollment_12m_prior AS enrollment_change_12m,
        (e.latest_enrollment - e.enrollment_12m_prior)::DOUBLE
            / NULLIF(e.enrollment_12m_prior, 0) AS enrollment_growth_12m,
        x.relative_exposure_index,
        x.enrollment_with_rate_match,
        r.latest_rate_year,
        r.latest_median_rate,
        (r.latest_median_rate - r.prior_median_rate) / NULLIF(r.prior_median_rate, 0)
            AS median_rate_change,
        COALESCE(d.enforcement_actions_5y, 0) AS enforcement_actions_5y,
        COALESCE(d.penalties_5y, 0) AS penalties_5y,
        COALESCE(d.enforcement_actions_all_time, 0) AS enforcement_actions_all_time,
        COALESCE(d.penalties_all_time, 0) AS penalties_all_time,
        d.latest_enforcement_action
    FROM d_managed_care_plans p
    LEFT JOIN enrollment_summary e USING (plan_key)
    LEFT JOIN relative_exposure x USING (plan_key)
    LEFT JOIN rate_summary r USING (plan_key)
    LEFT JOIN enforcement_summary d USING (plan_key)
    WHERE e.latest_enrollment IS NOT NULL
),
ranked AS (
    SELECT
        *,
        percent_rank() OVER (ORDER BY COALESCE(relative_exposure_index, latest_enrollment)) AS scale_rank,
        percent_rank() OVER (ORDER BY GREATEST(COALESCE(enrollment_change_12m, 0), 0)) AS growth_rank,
        percent_rank() OVER (ORDER BY GREATEST(COALESCE(median_rate_change, 0), 0)) AS rate_pressure_rank,
        percent_rank() OVER (ORDER BY penalties_5y) AS penalty_rank,
        percent_rank() OVER (ORDER BY enforcement_actions_5y) AS enforcement_frequency_rank
    FROM metrics
)
SELECT
    *,
    ROUND(
        30 * scale_rank
        + 15 * growth_rank
        + 10 * rate_pressure_rank
        + 25 * penalty_rank
        + 20 * enforcement_frequency_rank,
        1
    ) AS review_priority_score,
    CASE
        WHEN 30 * scale_rank + 15 * growth_rank + 10 * rate_pressure_rank
           + 25 * penalty_rank + 20 * enforcement_frequency_rank >= 70 THEN 'high'
        WHEN 30 * scale_rank + 15 * growth_rank + 10 * rate_pressure_rank
           + 25 * penalty_rank + 20 * enforcement_frequency_rank >= 40 THEN 'medium'
        ELSE 'lower'
    END AS review_tier
FROM ranked;

SELECT
    plan_key,
    canonical_name,
    latest_enrollment,
    enrollment_change_12m,
    ROUND(100 * enrollment_growth_12m, 1) AS enrollment_growth_pct,
    ROUND(relative_exposure_index, 0) AS relative_exposure_index,
    enforcement_actions_5y,
    ROUND(penalties_5y, 0) AS penalties_5y,
    ROUND(100 * median_rate_change, 1) AS median_rate_change_pct,
    review_priority_score,
    review_tier
FROM v_managed_care_plan_review_score
ORDER BY review_priority_score DESC;
