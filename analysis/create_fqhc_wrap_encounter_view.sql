/*
Question: How should the FQHC wrap-payment/managed-care encounter file be
          typed for reproducible ratio and cross-dataset analysis?
Table: medi_cal_fqhc_wrap_encounters
Date: 2026-07-18

Despite its label, `Wrap Payment` is a count of wrap claims/payments, not a
dollar amount. NPI remains text so leading zeroes are never lost.
*/

CREATE OR REPLACE VIEW v_medi_cal_fqhc_wrap_encounters AS
SELECT
    "FQHC Name" AS fqhc_name,
    "FQHC NPI" AS npi,
    try_cast(regexp_replace("Calendar Year", '[^0-9]', '', 'g') AS INTEGER)
        AS calendar_year,
    try_cast(replace("Wrap Payment", ',', '') AS BIGINT) AS wrap_payment_count,
    try_cast(replace("Wrap Encounters", ',', '') AS BIGINT) AS wrap_encounter_count,
    try_cast(replace("Matches", ',', '') AS BIGINT) AS matched_count,
    try_cast(replace("Match Percentage", '%', '') AS DOUBLE) / 100.0
        AS publisher_match_rate,
    ANNOTATION AS annotation,
    ANNOTATION_DESC AS annotation_description
FROM medi_cal_fqhc_wrap_encounters;

SELECT
    COUNT(*) AS rows,
    COUNT(DISTINCT npi) AS distinct_npis,
    COUNT(DISTINCT fqhc_name) AS distinct_names,
    MIN(calendar_year) AS min_year,
    MAX(calendar_year) AS max_year,
    COUNT(*) FILTER (WHERE wrap_payment_count IS NULL) AS missing_wrap_counts,
    COUNT(*) FILTER (WHERE publisher_match_rate IS NULL) AS missing_match_rates,
    COUNT(*) FILTER (WHERE annotation IS NOT NULL) AS annotated_rows
FROM v_medi_cal_fqhc_wrap_encounters;
