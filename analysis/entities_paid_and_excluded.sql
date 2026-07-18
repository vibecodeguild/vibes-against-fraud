-- Question: which entities appear BOTH on the Medi-Cal Suspended & Ineligible
--           list AND in a money-receiving dataset (grants, POs, contracts)?
-- Tables:   d_entities, d_entity_names (crosswalk), v_grant_awards, v_purchase_orders, contracts_ncb
-- Date:     2026-07-18 (Claude)
-- Caution:  name matches are LEADS, not proof of identity — common person names
--           collide; verify with addresses/license numbers before treating as real.
WITH excluded AS (
    SELECT DISTINCT entity_id
    FROM d_entity_names
    WHERE source_table IN ('si_list_dba', 'si_list_person')
),
paid AS (
    SELECT entity_id, source_table, raw_name
    FROM d_entity_names
    WHERE source_table IN ('grant_awards', 'purchase_orders', 'contracts_ncb', 'contracts_etp')
)
SELECT
    e.canonical_name,
    LIST(DISTINCT p.source_table)  AS paid_via,
    LIST(DISTINCT p.raw_name)      AS names_in_pay_data,
    MAX(n.match_method)            AS weakest_match,
    ROUND(MIN(n.confidence), 3)    AS min_confidence
FROM excluded x
JOIN paid p        ON p.entity_id = x.entity_id
JOIN d_entities e  ON e.entity_id = x.entity_id
JOIN d_entity_names n ON n.entity_id = x.entity_id
GROUP BY e.canonical_name
ORDER BY min_confidence DESC, e.canonical_name;
