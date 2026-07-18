-- Question: which BUSINESS names (DBA/AKA on the Medi-Cal S&I exclusion list)
--           also appear in money-receiving datasets? Businesses only + exact
--           normalized matches only, to kill the common-person-name noise that
--           swamped entities_paid_and_excluded.sql.
-- Tables:   d_entities, d_entity_names
-- Date:     2026-07-18 (Claude)
WITH excluded_biz AS (
    SELECT DISTINCT entity_id
    FROM d_entity_names
    WHERE source_table = 'si_list_dba' AND match_method = 'exact_norm'
),
paid AS (
    SELECT entity_id, source_table, raw_name
    FROM d_entity_names
    WHERE source_table IN ('grant_awards', 'purchase_orders', 'contracts_ncb', 'contracts_etp')
      AND match_method = 'exact_norm'
)
SELECT
    e.canonical_name,
    LIST(DISTINCT p.source_table) AS paid_via,
    LIST(DISTINCT p.raw_name)     AS names_in_pay_data
FROM excluded_biz x
JOIN paid p       ON p.entity_id = x.entity_id
JOIN d_entities e ON e.entity_id = x.entity_id
GROUP BY e.canonical_name
ORDER BY e.canonical_name;
