-- Question: F-004 follow-up — what is 3B INDUSTRIES INC actually selling the
--           state, and do its same-day PO clusters look like one order entered
--           as line items (benign) or like split purchases (structuring)?
-- Tables:   v_purchase_orders
-- Date:     2026-07-18 (Claude)

-- 1) overall footprint
SELECT department, COUNT(*) AS pos, ROUND(SUM(total_price),0) AS total,
       MIN(purchase_date) AS first_po, MAX(purchase_date) AS last_po,
       LIST(DISTINCT acquisition_method) AS methods
FROM v_purchase_orders
WHERE upper(supplier_name) LIKE '3B INDUSTRIES%'
GROUP BY department ORDER BY total DESC;

-- 2) price distribution: how close to $10k do the POs sit?
SELECT CAST(floor(total_price / 1000) AS INTEGER) AS thousand_band,
       COUNT(*) AS pos, ROUND(SUM(total_price),0) AS dollars
FROM v_purchase_orders
WHERE upper(supplier_name) LIKE '3B INDUSTRIES%' AND total_price BETWEEN 0 AND 10000
GROUP BY 1 ORDER BY 1;

-- 3) the biggest same-day cluster, line by line: same item repeated = split signal
SELECT purchase_date, item_name, COUNT(*) AS pos, ROUND(SUM(total_price),0) AS combined,
       ROUND(MAX(total_price),0) AS max_po
FROM v_purchase_orders
WHERE upper(supplier_name) LIKE '3B INDUSTRIES%'
GROUP BY purchase_date, item_name
HAVING COUNT(*) >= 5 AND SUM(total_price) > 50000
ORDER BY combined DESC
LIMIT 15;
