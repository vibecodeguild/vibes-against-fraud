/*
Question: How should the CDPH health-facility enforcement workbook be exposed
          with stable identifiers and analysis-friendly names?
Table: health_facility_enforcement_actions
Date: 2026-07-18

FACID is a publisher-defined nine-digit identifier and must remain text.
Amounts are penalties/collections in dollars, not healthcare spending.
*/

CREATE OR REPLACE VIEW v_health_facility_enforcement_actions AS
SELECT
    FACID AS facility_id,
    FACILITY_NAME AS facility_name,
    LTC AS long_term_care_status,
    FAC_TYPE_CODE AS facility_type_code,
    FAC_FDR AS federal_status,
    DISTRICT_OFFICE AS district_office,
    PENALTY_ISSUE_DATE AS penalty_issue_date,
    PENALTY_NUMBER AS penalty_number,
    DISPOSITION AS disposition,
    PENALTY_TYPE AS penalty_type,
    PENALTY_DETAIL AS penalty_detail,
    PENALTY_CATEGORY AS penalty_category,
    PENALTY_CATEGORY_OTHER AS penalty_category_other,
    VIOLATION_FROM_DATE AS violation_from_date,
    VIOLATION_TO_DATE AS violation_to_date,
    APPEALED AS appealed,
    APPEAL_DUE_DATE AS appeal_due_date,
    APPEAL_RECEIVED_DATE AS appeal_received_date,
    CLASS_ASSESSED_INITIAL AS class_assessed_initial,
    CLASS_ASSESSED_FINAL AS class_assessed_final,
    TOTAL_AMOUNT_INITIAL AS initial_penalty_amount,
    TOTAL_AMOUNT_DUE_FINAL AS final_penalty_amount,
    TOTAL_PENALTY_OFFSET_AMOUNT AS penalty_offset_amount,
    TOTAL_COLLECTED_AMOUNT AS collected_amount,
    TOTAL_BALANCE_DUE AS balance_due,
    ACLAIMS_VISIT_NUMBER AS claims_visit_number,
    EVENTID AS event_id,
    DEATH_RELATED AS death_related,
    INTAKEID_ALL AS intake_ids,
    PRIORITY_ALL AS priorities,
    SFY AS state_fiscal_year
FROM health_facility_enforcement_actions;

SELECT
    COUNT(*) AS rows,
    COUNT(DISTINCT facility_id) AS facilities,
    MIN(penalty_issue_date) AS first_issue_date,
    MAX(penalty_issue_date) AS last_issue_date,
    SUM(final_penalty_amount) AS final_penalties,
    SUM(collected_amount) AS collected,
    SUM(balance_due) AS balance_due
FROM v_health_facility_enforcement_actions;
