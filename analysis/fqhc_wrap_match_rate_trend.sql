/*
Question: What share of FQHC wrap-payment records matched a managed-care
          encounter statewide in each available year?
Table: v_medi_cal_fqhc_wrap_encounters
Date: 2026-07-18

Counts are records, not dollars. A non-match can result from timing, identifier,
submission, or other reconciliation issues and is not evidence of fraud.
*/

SELECT
    calendar_year,
    SUM(wrap_payment_count) AS wrap_payment_records,
    SUM(wrap_encounter_count) AS managed_care_encounter_records,
    SUM(matched_count) AS matched_records,
    SUM(wrap_payment_count) - SUM(matched_count) AS unmatched_wrap_records,
    ROUND(100.0 * SUM(matched_count) / NULLIF(SUM(wrap_payment_count), 0), 2)
        AS statewide_match_pct,
    COUNT(*) FILTER (
        WHERE wrap_payment_count > 0 AND COALESCE(matched_count, 0) = 0
    ) AS facility_year_rows_with_zero_matches
FROM v_medi_cal_fqhc_wrap_encounters
GROUP BY calendar_year
ORDER BY calendar_year;
