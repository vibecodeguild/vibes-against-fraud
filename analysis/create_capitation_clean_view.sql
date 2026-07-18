/*
Question: How can the seven Medi-Cal managed-care capitation model resources
          be represented in one analysis-ready schema without changing raw data?
Tables: medi_cal_capitation_cohs, medi_cal_capitation_gmc,
        medi_cal_capitation_pace, medi_cal_capitation_regional,
        medi_cal_capitation_scan, medi_cal_capitation_single_plan,
        medi_cal_capitation_two_plan
Date: 2026-07-18
*/

CREATE OR REPLACE VIEW v_medi_cal_capitation_rates AS
SELECT
    'cohs' AS source_model,
    trim("Rating Period") AS rate_period,
    "Calendar Year" AS calendar_year,
    trim(Model) AS model,
    trim(County) AS county,
    trim("Health Plan") AS plan_name,
    trim("Category of Aid") AS category_of_aid,
    TRY_CAST(NULLIF(regexp_replace(trim("Lower Bound"), '[$,]', '', 'g'), '') AS DOUBLE) AS lower_bound,
    TRY_CAST(NULLIF(regexp_replace(trim(Midpoint), '[$,]', '', 'g'), '') AS DOUBLE) AS midpoint,
    TRY_CAST(NULLIF(regexp_replace(trim("Upper Bound"), '[$,]', '', 'g'), '') AS DOUBLE) AS upper_bound,
    NULL::DOUBLE AS awop
FROM medi_cal_capitation_cohs

UNION ALL

SELECT
    'gmc', trim("Rate Period"), Calendar, trim(Model), trim(County),
    trim("Health Plan"), trim("Category of Aid"),
    TRY_CAST(NULLIF(regexp_replace(trim("Lower Bound"), '[$,]', '', 'g'), '') AS DOUBLE),
    TRY_CAST(NULLIF(regexp_replace(trim(Midpoint), '[$,]', '', 'g'), '') AS DOUBLE),
    TRY_CAST(NULLIF(regexp_replace(trim("Upper Bound"), '[$,]', '', 'g'), '') AS DOUBLE),
    NULL::DOUBLE
FROM medi_cal_capitation_gmc

UNION ALL

SELECT
    'pace', trim("Rating Period"), "Calendar Year", trim(Model), trim(County),
    trim("PACE Organization"), trim("Category of Aid"),
    TRY_CAST(NULLIF(regexp_replace(trim("Lower Bound"), '[$,]', '', 'g'), '') AS DOUBLE),
    TRY_CAST(NULLIF(regexp_replace(trim(Midpoint), '[$,]', '', 'g'), '') AS DOUBLE),
    TRY_CAST(NULLIF(regexp_replace(trim("Upper Bound"), '[$,]', '', 'g'), '') AS DOUBLE),
    TRY_CAST(NULLIF(regexp_replace(trim(AWOP), '[$,]', '', 'g'), '') AS DOUBLE)
FROM medi_cal_capitation_pace

UNION ALL

SELECT
    'regional', trim("Rating Period"), "Calendar Year", trim(Model), trim(County),
    trim("Health Plan"), trim("Category of Aid"),
    TRY_CAST(NULLIF(regexp_replace(trim("Lower Bound"), '[$,]', '', 'g'), '') AS DOUBLE),
    TRY_CAST(NULLIF(regexp_replace(trim(Midpoint), '[$,]', '', 'g'), '') AS DOUBLE),
    TRY_CAST(NULLIF(regexp_replace(trim("Upper Bound"), '[$,]', '', 'g'), '') AS DOUBLE),
    NULL::DOUBLE
FROM medi_cal_capitation_regional

UNION ALL

SELECT
    'scan', trim("Rating Period"), "Calendar Year", trim(Model), trim(County),
    NULL::VARCHAR, trim("Category of Aid"),
    TRY_CAST(NULLIF(regexp_replace(trim("Lower Bound"), '[$,]', '', 'g'), '') AS DOUBLE),
    TRY_CAST(NULLIF(regexp_replace(trim(Midpoint), '[$,]', '', 'g'), '') AS DOUBLE),
    TRY_CAST(NULLIF(regexp_replace(trim("Upper Bound"), '[$,]', '', 'g'), '') AS DOUBLE),
    NULL::DOUBLE
FROM medi_cal_capitation_scan

UNION ALL

SELECT
    'single_plan', trim("Rating Period"), "Calendar Year", trim(Model), trim(County),
    trim("Health Plan Name"), trim("Category of Aid"),
    TRY_CAST(NULLIF(regexp_replace(trim("Lower Bound"), '[$,]', '', 'g'), '') AS DOUBLE),
    NULL::DOUBLE,
    TRY_CAST(NULLIF(regexp_replace(trim("Upper Bound"), '[$,]', '', 'g'), '') AS DOUBLE),
    NULL::DOUBLE
FROM medi_cal_capitation_single_plan

UNION ALL

SELECT
    'two_plan', trim("Rating Period"), "Calendar Year", trim(Model), trim(County),
    trim("Health Plan"), trim("Category of Aid"),
    TRY_CAST(NULLIF(regexp_replace(trim("Lower Bound"), '[$,]', '', 'g'), '') AS DOUBLE),
    TRY_CAST(NULLIF(regexp_replace(trim(Midpoint), '[$,]', '', 'g'), '') AS DOUBLE),
    TRY_CAST(NULLIF(regexp_replace(trim("Upper Bound"), '[$,]', '', 'g'), '') AS DOUBLE),
    NULL::DOUBLE
FROM medi_cal_capitation_two_plan;
