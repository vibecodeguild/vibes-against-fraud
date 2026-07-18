-- Question: F-008 — what fund/program/account do CalRecycle's CONFIDENTIAL
--           payments ($3.31B/yr) actually sit in? The accounting dimensions
--           may identify the program without any external source.
-- Tables:   fiscal_vendor_transactions (May 2025 - Apr 2026)
-- Date:     2026-07-18 (Claude)
SELECT
    fund_description,
    program_description,
    account_description,
    COUNT(*) AS txns,
    ROUND(SUM(monetary_amount) / 1e6, 1) AS millions
FROM fiscal_vendor_transactions
WHERE VENDOR_NAME = 'CONFIDENTIAL'
  AND department_name = 'Resources Recycling & Recovery'
GROUP BY 1, 2, 3
ORDER BY millions DESC
LIMIT 15;
