-- Question: does the modern FI$Cal vendor data (April 2026) still contain
--           placeholder/redacted vendor names like the $313.5M "Unknown"
--           found in 2012-15 PO data (F-007)?
-- Tables:   fiscal_vendor_txn_fy25p10
-- Date:     2026-07-18 (Claude)
SELECT VENDOR_NAME,
       COUNT(*) AS txns,
       COUNT(DISTINCT department_name) AS depts,
       ROUND(SUM(monetary_amount)/1e6, 1) AS millions
FROM fiscal_vendor_txn_fy25p10
WHERE regexp_matches(lower(VENDOR_NAME),
      '^(unknown|confidential|redacted|various|misc|n/a|na$|none$|test$|xxx+|zz+|do not use|placeholder|vendor$|supplier$|one[- ]?time)')
   OR length(trim(VENDOR_NAME)) <= 2
GROUP BY VENDOR_NAME
HAVING ABS(SUM(monetary_amount)) > 100000
ORDER BY ABS(SUM(monetary_amount)) DESC
LIMIT 20;
