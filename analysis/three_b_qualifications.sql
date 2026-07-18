-- Question: F-004 follow-up — under what supplier qualifications (SB/DVBE?)
--           and acquisition methods did 3B INDUSTRIES receive $225M?
-- Tables:   purchase_orders_2012_2015
-- Date:     2026-07-18 (Claude)
SELECT
    "Supplier Qualifications" AS qualifications,
    "Acquisition Method"      AS method,
    COUNT(*)                  AS pos,
    ROUND(SUM(TRY_CAST(REPLACE(REPLACE("Total Price", '$', ''), ',', '') AS DOUBLE)) / 1e6, 1) AS millions
FROM purchase_orders_2012_2015
WHERE upper("Supplier Name") LIKE '3B INDUSTRIES%'
GROUP BY 1, 2
ORDER BY millions DESC
LIMIT 12;
