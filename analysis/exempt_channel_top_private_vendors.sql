-- Question: F-003 follow-up part 2 — top PRIVATE vendors paid through the
--           "specifically exempt by statute/policy" channels (no competition).
-- Tables:   v_purchase_orders
-- Date:     2026-07-18 (Claude)
WITH exempt AS (
    SELECT supplier_name, department, total_price
    FROM v_purchase_orders
    WHERE acquisition_method LIKE 'Services are specifically exempt%'
      AND total_price > 0 AND supplier_name IS NOT NULL
      AND NOT regexp_matches(lower(supplier_name),
          '(department of|dept of|state of|county of|city of|university|regents|state univ|college|community coll|court|judicial|office of|board of|commission|authority|agency|bureau|prison industr|\bpia\b|state print|united states|federal|govern|school district|water district|unified school|calif highway|caltrans|dgs\b)')
)
SELECT supplier_name,
       COUNT(*) AS pos,
       COUNT(DISTINCT department) AS depts,
       ROUND(SUM(total_price)/1e6, 1) AS millions
FROM exempt
GROUP BY supplier_name
ORDER BY millions DESC
LIMIT 20;
