-- Question: What does our database show for Epidaurus dba Amity Foundation
--          (grants, NCB contracts, historical POs, leases)?
-- Tables:   contracts_ncb, grant_awards_*, purchase_orders / v_purchase_orders,
--           dgs_leases, d_entity_names (if present)
-- Date:     2026-07-18
-- Author:   Grok
-- Narrative: docs/RESEARCH_epidaurus_amity_foundation.md
-- Findings:  F-002, F-009 in docs/FINDINGS.md
--
-- IMPORTANT: Do NOT sum every NCB amended_amount row — those are amendment
-- chains. Prefer latest concurrent totals (e.g. approved_on = max date for
-- the three active tracks). See research brief §3A.

-- ---------------------------------------------------------------------------
-- 1) All NCB rows for Amity / Epidaurus (ordered)
-- ---------------------------------------------------------------------------
SELECT
    ncb_number,
    ncb_type,
    approved_on,
    requesting_org,
    contractor_or_commodity,
    original_amount,
    amended_amount,
    amended_amount - original_amount AS delta,
    acquisition_type
FROM contracts_ncb
WHERE contractor_or_commodity ILIKE '%amity%'
   OR contractor_or_commodity ILIKE '%epidaurus%'
ORDER BY approved_on, ncb_number;

-- ---------------------------------------------------------------------------
-- 2) Concurrent authorization snapshot (latest approval date in file)
--    As of research date, Mar 2025 triple ≈ $304.7M concurrent.
-- ---------------------------------------------------------------------------
WITH amity AS (
    SELECT *
    FROM contracts_ncb
    WHERE contractor_or_commodity ILIKE '%amity%'
       OR contractor_or_commodity ILIKE '%epidaurus%'
),
latest AS (
    SELECT MAX(approved_on) AS max_dt FROM amity
)
SELECT
    a.approved_on,
    COUNT(*) AS n_approvals,
    SUM(a.original_amount) AS sum_original,
    SUM(a.amended_amount) AS sum_amended
FROM amity a
CROSS JOIN latest l
WHERE a.approved_on = l.max_dt
GROUP BY a.approved_on;

-- Naive sum of ALL amended rows (OVERCOUNTS chains — for comparison only)
SELECT
    COUNT(*) AS n_rows,
    SUM(original_amount) AS sum_original_all_rows,
    SUM(amended_amount) AS sum_amended_all_rows_OVERCOUNT
FROM contracts_ncb
WHERE contractor_or_commodity ILIKE '%amity%'
   OR contractor_or_commodity ILIKE '%epidaurus%';

-- ---------------------------------------------------------------------------
-- 3) Rank among all NCB contractors (naive sum — use carefully)
-- ---------------------------------------------------------------------------
SELECT
    contractor_or_commodity,
    COUNT(*) AS ncb_rows,
    SUM(amended_amount) AS sum_amended_naive,
    MAX(amended_amount) AS max_single_amended,
    MAX(approved_on) AS latest_approval
FROM contracts_ncb
GROUP BY 1
ORDER BY sum_amended_naive DESC NULLS LAST
LIMIT 20;

-- ---------------------------------------------------------------------------
-- 4) Grant awards (all three FY tables if present)
-- ---------------------------------------------------------------------------
SELECT '2022-2023' AS fy_file, AgencyDept, ProjectTitle, RecipientName,
       TotalAwardAmount, ProjectStartDate, ProjectEndDate, CountiesServed
FROM grant_awards_2022_2023
WHERE RecipientName ILIKE '%amity%'
   OR RecipientName ILIKE '%epidaurus%'
   OR RecipientName ILIKE '%epidaraus%'
   OR ProjectTitle ILIKE '%amity%'

UNION ALL

SELECT '2023-2024', AgencyDept, ProjectTitle, RecipientName,
       TotalAwardAmount, ProjectStartDate, ProjectEndDate, CountiesServed
FROM grant_awards_2023_2024
WHERE RecipientName ILIKE '%amity%'
   OR RecipientName ILIKE '%epidaurus%'
   OR RecipientName ILIKE '%epidaraus%'
   OR ProjectTitle ILIKE '%amity%'

UNION ALL

SELECT '2024-2025', AgencyDept, ProjectTitle, RecipientName,
       TotalAwardAmount, ProjectStartDate, ProjectEndDate, CountiesServed
FROM grant_awards_2024_2025
WHERE RecipientName ILIKE '%amity%'
   OR RecipientName ILIKE '%epidaurus%'
   OR RecipientName ILIKE '%epidaraus%'
   OR ProjectTitle ILIKE '%amity%';

-- ---------------------------------------------------------------------------
-- 5) Historical POs (schema may be snake_case cleaned view OR raw spaces)
--    Prefer v_purchase_orders if it exists; else edit to raw column names.
-- ---------------------------------------------------------------------------
-- SELECT fiscal_year, department_name, supplier_name, acquisition_method,
--        total_price, item_name, item_description
-- FROM v_purchase_orders
-- WHERE supplier_name ILIKE '%amity%' OR supplier_name ILIKE '%epidaurus%'
-- ORDER BY fiscal_year, total_price DESC;

-- Raw fallback (2012-15 extract as originally ingested):
SELECT
    "Fiscal Year" AS fiscal_year,
    "Department Name" AS department,
    "Supplier Name" AS supplier,
    "Acquisition Method" AS acquisition_method,
    "Total Price" AS total_price,
    "Item Name" AS item_name
FROM purchase_orders_2012_2015
WHERE "Supplier Name" ILIKE '%amity%'
   OR "Supplier Name" ILIKE '%epidaurus%'
ORDER BY 1, 5 DESC;

-- ---------------------------------------------------------------------------
-- 6) State leases (SPI) — research found zero Amity lessor hits
-- ---------------------------------------------------------------------------
SELECT *
FROM dgs_leases
WHERE Lessor_Name ILIKE '%amity%'
   OR Lessor_Name ILIKE '%epidaurus%'
   OR Agency ILIKE '%amity%'
   OR Structure_Name ILIKE '%amity%';

-- ---------------------------------------------------------------------------
-- 7) Entity graph aliases (if d_entity_names exists)
-- ---------------------------------------------------------------------------
-- SELECT * FROM d_entity_names
-- WHERE raw_name ILIKE '%amity%' OR raw_name ILIKE '%epidaurus%';
