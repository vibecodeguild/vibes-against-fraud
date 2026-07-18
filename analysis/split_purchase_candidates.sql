-- Question: split-purchasing candidates — same department, same supplier, same
--           purchase date, 2+ POs each under $10,000 that TOGETHER exceed
--           $10,000. Structuring purchases to stay under competitive-bid /
--           approval thresholds is a classic procurement abuse pattern.
-- Tables:   v_purchase_orders
-- Date:     2026-07-18 (Claude)
-- Note:     legitimate explanations exist (multiple line-item orders, blanket
--           POs); this ranks HAYSTACKS to inspect, it does not prove intent.
WITH clusters AS (
    SELECT
        department,
        supplier_name,
        purchase_date,
        COUNT(*)                          AS pos_same_day,
        SUM(total_price)                  AS combined,
        MAX(total_price)                  AS biggest_single,
        LIST(DISTINCT acquisition_method) AS methods
    FROM v_purchase_orders
    WHERE total_price > 0 AND total_price < 10000
      AND supplier_name IS NOT NULL
      AND acquisition_method NOT IN ('Statewide Contract', 'WSCA/Coop', 'Master Service Agreement',
                                     'Master Purchase/Price Agreement', 'Software License Program',
                                     'State Price Schedule')  -- pre-negotiated vehicles: splitting not applicable
    GROUP BY department, supplier_name, purchase_date
    HAVING COUNT(*) >= 3 AND SUM(total_price) >= 10000
)
SELECT department, supplier_name, purchase_date, pos_same_day,
       ROUND(combined, 2) AS combined, ROUND(biggest_single, 2) AS biggest_single, methods
FROM clusters
ORDER BY combined DESC
LIMIT 25;
