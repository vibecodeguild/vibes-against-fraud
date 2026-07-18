-- Purpose: cleaned v_ views over raw tables whose money columns loaded as VARCHAR
--          ($ signs, commas). Raw tables stay untouched per AGENTS.md.
-- Tables:  grant_awards_*, purchase_orders_2012_2015, contracts_etp_covid_*
-- Date:    2026-07-18 (Claude)
-- Rerun-safe: CREATE OR REPLACE VIEW.

CREATE OR REPLACE VIEW v_grant_awards AS
SELECT
    PortalID,
    GrantID,
    FiscalYear,
    AgencyDept,
    ProjectTitle,
    RecipientType,
    RecipientName,
    TRY_CAST(REPLACE(REPLACE(TRIM(TotalAwardAmount), '$', ''), ',', '') AS DOUBLE)      AS award_amount,
    TRY_CAST(REPLACE(REPLACE(TRIM(MatchingFundingAmount), '$', ''), ',', '') AS DOUBLE) AS matching_amount,
    CAST(ProjectStartDate AS DATE) AS project_start,
    CAST(ProjectEndDate AS DATE)   AS project_end,
    CountiesServed,
    ProjectStatus
FROM (
    SELECT * FROM grant_awards_2022_2023
    UNION ALL BY NAME
    SELECT * EXCLUDE (TotalAwardUsed), CAST(TotalAwardUsed AS VARCHAR) AS TotalAwardUsed FROM grant_awards_2023_2024
    UNION ALL BY NAME
    SELECT * EXCLUDE (TotalAwardUsed), CAST(TotalAwardUsed AS VARCHAR) AS TotalAwardUsed FROM grant_awards_2024_2025
);

CREATE OR REPLACE VIEW v_purchase_orders AS
SELECT
    "Creation Date"        AS creation_date,
    "Purchase Date"        AS purchase_date,
    "Fiscal Year"          AS fiscal_year,
    "Purchase Order Number" AS po_number,
    "Acquisition Type"     AS acquisition_type,
    "Acquisition Method"   AS acquisition_method,
    "Department Name"      AS department,
    "Supplier Code"        AS supplier_code,
    "Supplier Name"        AS supplier_name,
    "Supplier Zip Code"    AS supplier_zip,
    CalCard                AS calcard,
    "Item Name"            AS item_name,
    Quantity               AS quantity,
    TRY_CAST(REPLACE(REPLACE(TRIM("Unit Price"), '$', ''), ',', '') AS DOUBLE)  AS unit_price,
    TRY_CAST(REPLACE(REPLACE(TRIM("Total Price"), '$', ''), ',', '') AS DOUBLE) AS total_price,
    "Commodity Title"      AS commodity_title,
    "Segment Title"        AS segment_title
FROM purchase_orders_2012_2015;

CREATE OR REPLACE VIEW v_contracts_etp AS
SELECT 'pilot' AS program, "CONTRACT #" AS contract_no, "COMPANY NAME" AS company_name,
       STATUS AS status, "CONTRACT TYPE" AS contract_type,
       TRY_CAST(REPLACE(REPLACE(TRIM("APPROVED AMOUNT"), '$', ''), ',', '') AS DOUBLE) AS approved_amount,
       "ESTIMATED TRAINEES" AS estimated_trainees
FROM contracts_etp_covid_pilot
UNION ALL
SELECT 'response', "CONTRACT #", "COMPANY NAME", STATUS, "CONTRACT TYPE",
       TRY_CAST(REPLACE(REPLACE(TRIM("APPROVED AMOUNT"), '$', ''), ',', '') AS DOUBLE),
       "ESTIMATED TRAINEES"
FROM contracts_etp_covid_response
UNION ALL
SELECT 'respond', "CONTRACT #", "COMPANY NAME", STATUS, "CONTRACT TYPE",
       TRY_CAST(REPLACE(REPLACE(TRIM("APPROVED AMOUNT"), '$', ''), ',', '') AS DOUBLE),
       "ESTIMATED TRAINEES"
FROM contracts_etp_covid_respond;
