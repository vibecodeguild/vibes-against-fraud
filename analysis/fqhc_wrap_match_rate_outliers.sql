/*
Question: Which FQHCs have persistently low matching between wrap-payment
          records and managed-care encounters, after requiring useful volume?
Table: v_medi_cal_fqhc_wrap_encounters
Date: 2026-07-18

Low match rates indicate data/reconciliation gaps that warrant review; they do
not establish that any payment was improper. `Wrap Payment` is a record count,
not a dollar amount. The publisher defines the match percentage as matches
divided by wrap-payment count.
*/

WITH facility_year AS (
    SELECT
        npi,
        fqhc_name,
        calendar_year,
        wrap_payment_count,
        wrap_encounter_count,
        matched_count,
        matched_count::DOUBLE / NULLIF(wrap_payment_count, 0) AS calculated_match_rate
    FROM v_medi_cal_fqhc_wrap_encounters
    WHERE wrap_payment_count IS NOT NULL
      AND matched_count IS NOT NULL
),
facility_summary AS (
    SELECT
        npi,
        mode(fqhc_name) AS fqhc_name,
        COUNT(*) AS reported_years,
        COUNT(*) FILTER (WHERE calculated_match_rate < 0.50) AS years_below_50pct,
        SUM(wrap_payment_count) AS wrap_payment_records,
        SUM(wrap_encounter_count) AS encounter_records,
        SUM(matched_count) AS matched_records,
        SUM(matched_count)::DOUBLE / NULLIF(SUM(wrap_payment_count), 0)
            AS weighted_match_rate
    FROM facility_year
    GROUP BY npi
)
SELECT
    npi,
    fqhc_name,
    reported_years,
    years_below_50pct,
    wrap_payment_records,
    matched_records,
    wrap_payment_records - matched_records AS unmatched_wrap_records,
    ROUND(100.0 * weighted_match_rate, 2) AS weighted_match_pct
FROM facility_summary
WHERE wrap_payment_records >= 1000
  AND years_below_50pct >= 2
  AND encounter_records > 0
ORDER BY wrap_payment_records - matched_records DESC
LIMIT 50;
