-- Question: F-002/F-009 chase, open action #4 — how much CASH did the state
--           actually pay Epidaurus/Amity in the last 12 months (Open FI$Cal),
--           vs the ~$305M authorized in the NCB amendment chains?
-- Tables:   fiscal_vendor_transactions (May 2025 - Apr 2026)
-- Date:     2026-07-18 (Claude)
SELECT
    VENDOR_NAME,
    department_name,
    account_category,
    COUNT(*)                              AS txns,
    ROUND(SUM(monetary_amount) / 1e6, 2)  AS millions,
    MIN(accounting_date)                  AS first_txn,
    MAX(accounting_date)                  AS last_txn
FROM fiscal_vendor_transactions
WHERE regexp_matches(lower(VENDOR_NAME), '(epidaurus|epidaraus|amity)')
GROUP BY 1, 2, 3
ORDER BY millions DESC;
