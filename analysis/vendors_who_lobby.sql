-- Question: which entities BOTH receive current state payments (FI$Cal,
--           May 2025-Apr 2026) AND employ lobbying firms? Ranked by dollars
--           received. The standing "money in, influence out" join enabled by
--           crosswalk v3's lobby_clients source.
-- Tables:   d_entities, d_entity_names, fiscal_vendor_transactions
-- Date:     2026-07-18 (Claude)
-- Note:     lobbying while contracting is legal and common (esp. local govs &
--           universities); this ranks the overlap for review, it accuses no one.
WITH lobbying AS (
    SELECT DISTINCT entity_id FROM d_entity_names
    WHERE source_table = 'lobby_clients' AND match_method = 'exact_norm'
),
paid AS (
    SELECT n.entity_id, SUM(f.monetary_amount) AS dollars
    FROM d_entity_names n
    JOIN fiscal_vendor_transactions f ON f.VENDOR_NAME = n.raw_name
    WHERE n.source_table = 'fiscal_vendors' AND n.match_method = 'exact_norm'
    GROUP BY n.entity_id
)
SELECT e.canonical_name,
       ROUND(p.dollars / 1e6, 1) AS fiscal_millions_12mo,
       -- is this a government/public body? (heuristic; they lobby routinely)
       regexp_matches(lower(e.canonical_name),
         '(county|city of|university|college|district|authority|agency|association of|league of)') AS looks_public
FROM lobbying l
JOIN paid p       USING (entity_id)
JOIN d_entities e USING (entity_id)
ORDER BY p.dollars DESC
LIMIT 25;
