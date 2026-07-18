-- Question: F-003 follow-up — of the ~$60B in statute/policy-exempt POs, how
--           much went to other GOVERNMENT bodies (interagency, expected) vs
--           PRIVATE suppliers (the interesting part)? Who are the top private
--           exempt-channel vendors?
-- Tables:   v_purchase_orders
-- Date:     2026-07-18 (Claude)
-- Method:   name-heuristic classification; imperfect but good for ranking.
WITH exempt AS (
    SELECT supplier_name, department, total_price,
        CASE WHEN regexp_matches(lower(supplier_name),
             '(department of|dept of|state of|county of|city of|university|regents|state univ|college|community coll|court|judicial|office of|board of|commission|authority|agency|bureau|prison industr|\bpia\b|state print|united states|federal|govern|school district|water district|unified school|calif highway|caltrans|dgs\b)')
             THEN 'government/public' ELSE 'private (heuristic)' END AS supplier_kind
    FROM v_purchase_orders
    WHERE acquisition_method LIKE 'Services are specifically exempt%'
      AND total_price > 0 AND supplier_name IS NOT NULL
)
SELECT supplier_kind, COUNT(*) AS pos, ROUND(SUM(total_price)/1e9, 2) AS billions
FROM exempt GROUP BY 1 ORDER BY billions DESC;
