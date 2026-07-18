-- Question: F-009 action #2 COMPLETE — Amity/Epidaurus payments to lobbying
--           firms, by firm and year, using only the LATEST amendment of each
--           F625 filing (amendments would otherwise double-count).
-- Tables:   lobby_payments, lobby_disclosure_covers
-- Date:     2026-07-18 (Claude)
WITH latest AS (
    SELECT FILING_ID, MAX(AMEND_ID) AS max_amend
    FROM lobby_payments
    WHERE upper(EMPLR_NAML) LIKE '%AMITY%' OR upper(EMPLR_NAML) LIKE '%EPIDAURUS%'
    GROUP BY FILING_ID
),
pay AS (
    SELECT p.FILING_ID, p.AMEND_ID,
           TRY_CAST(p.PER_TOTAL AS DOUBLE) AS period_total
    FROM lobby_payments p
    JOIN latest l ON l.FILING_ID = p.FILING_ID AND l.max_amend = p.AMEND_ID
    WHERE upper(p.EMPLR_NAML) LIKE '%AMITY%' OR upper(p.EMPLR_NAML) LIKE '%EPIDAURUS%'
),
covers AS (
    SELECT FILING_ID, AMEND_ID,
           FILER_NAML AS firm_name,
           TRY_CAST(FROM_DATE AS DATE) AS period_from
    FROM lobby_disclosure_covers
)
SELECT c.firm_name,
       year(c.period_from) AS yr,
       COUNT(*) AS quarters_paid,
       SUM(p.period_total) AS paid
FROM pay p
JOIN covers c ON c.FILING_ID = p.FILING_ID AND c.AMEND_ID = p.AMEND_ID
GROUP BY 1, 2
ORDER BY 2, 1;
