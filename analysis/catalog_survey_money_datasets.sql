-- Question: which of the 4,517 datasets on data.ca.gov involve money flows
--           (grants, contracts, procurement, budgets, payments, salaries)?
-- Tables:   catalog_datasets, catalog_resources
-- Date:     2026-07-18
WITH scored AS (
    SELECT
        title,
        org_title,
        num_resources,
        formats,
        metadata_modified,
        landing_url,
        lower(title || ' ' || COALESCE(notes, '') || ' ' || COALESCE(tags, '')) AS haystack
    FROM catalog_datasets
)
SELECT
    title,
    org_title,
    formats,
    CAST(metadata_modified AS DATE) AS last_updated,
    CASE
        WHEN haystack LIKE '%grant%'                                        THEN 'grants'
        WHEN haystack LIKE '%contract%' OR haystack LIKE '%procure%'
             OR haystack LIKE '%purchas%' OR haystack LIKE '%vendor%'
             OR haystack LIKE '%bid%'                                       THEN 'contracts/procurement'
        WHEN haystack LIKE '%medi-cal%' OR haystack LIKE '%medicaid%'       THEN 'medi-cal'
        WHEN haystack LIKE '%budget%' OR haystack LIKE '%expenditure%'
             OR haystack LIKE '%spending%' OR haystack LIKE '%appropriation%' THEN 'budget/spending'
        WHEN haystack LIKE '%salar%' OR haystack LIKE '%payroll%'
             OR haystack LIKE '%compensation%' OR haystack LIKE '%wages%'   THEN 'pay/compensation'
        WHEN haystack LIKE '%payment%' OR haystack LIKE '%disbursement%'
             OR haystack LIKE '%revenue%' OR haystack LIKE '%tax%'          THEN 'payments/revenue'
        WHEN haystack LIKE '%loan%' OR haystack LIKE '%subsid%'
             OR haystack LIKE '%incentive%' OR haystack LIKE '%rebate%'     THEN 'loans/subsidies'
    END AS category
FROM scored
WHERE category IS NOT NULL
ORDER BY category, org_title, title;
