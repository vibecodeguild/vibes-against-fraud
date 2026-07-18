/*
Question: How should the raw Medi-Cal managed-care enrollment source be made
          analysis-ready without changing the ingested source table?
Tables: medi_cal_managed_care_enrollment
Date: 2026-07-18
*/

CREATE OR REPLACE VIEW v_medi_cal_managed_care_enrollment AS
SELECT
    strptime("Enrollment Month", '%Y-%m')::DATE AS enrollment_month,
    trim("Plan Type") AS plan_type,
    trim(County) AS county,
    trim("Plan Name") AS plan_name,
    regexp_replace(trim("Count of Enrollees"), ',', '', 'g')::BIGINT AS enrollee_count,
    NULLIF(trim("Count of Enrollees Annotation Code"), 'None') AS annotation_code,
    NULLIF(trim("Count of Enrollees Annotation Description"), 'None') AS annotation_description
FROM medi_cal_managed_care_enrollment;
