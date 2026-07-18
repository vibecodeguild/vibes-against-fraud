-- Question: crosswalk v2 payoff — do any vendors CURRENTLY receiving state
--           payments (FI$Cal, May 2025-Apr 2026) match businesses on the
--           Medi-Cal Suspended & Ineligible list? Business names only,
--           exact normalized matches only (person names = false-positive soup).
-- Tables:   d_entities, d_entity_names, fiscal_vendor_transactions
-- Date:     2026-07-18 (Claude)
WITH excluded_biz AS (
    SELECT DISTINCT entity_id FROM d_entity_names
    WHERE source_table = 'si_list_dba' AND match_method = 'exact_norm'
),
current_vendors AS (
    SELECT entity_id, raw_name FROM d_entity_names
    WHERE source_table = 'fiscal_vendors' AND match_method = 'exact_norm'
)
SELECT e.canonical_name,
       LIST(DISTINCT v.raw_name) AS fiscal_vendor_names,
       ROUND(SUM(f.monetary_amount) / 1e3, 1) AS thousands_paid,
       COUNT(DISTINCT f.department_name) AS depts,
       MIN(f.accounting_date) AS first_payment,
       MAX(f.accounting_date) AS last_payment
FROM excluded_biz x
JOIN current_vendors v ON v.entity_id = x.entity_id
JOIN d_entities e      ON e.entity_id = x.entity_id
JOIN fiscal_vendor_transactions f ON f.VENDOR_NAME = v.raw_name
GROUP BY e.canonical_name
ORDER BY thousands_paid DESC;
