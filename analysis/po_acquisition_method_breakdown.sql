-- Question: how do FY2012-2015 purchase orders break down by acquisition method
--           (competitive vs non-competitive vs exempt), in counts and dollars?
-- Tables:   purchase_orders_2012_2015
-- Date:     2026-07-18
SELECT
    "Acquisition Method",
    COUNT(*) AS pos,
    SUM(TRY_CAST(REPLACE(REPLACE("Total Price", '$', ''), ',', '') AS DOUBLE)) AS total_dollars
FROM purchase_orders_2012_2015
GROUP BY 1
ORDER BY total_dollars DESC;
