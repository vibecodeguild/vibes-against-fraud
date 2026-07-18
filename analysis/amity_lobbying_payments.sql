-- Question: F-009 action #2 — Amity/Epidaurus lobbying: full payment history
--           to lobbying firms (LPAY = payments reported on firm F625 filings),
--           plus their registrations. CalMatters had only a 2021-22 snapshot.
-- Tables:   lobby_payments (LPAY_CD), lobby_registrations (CVR_REGISTRATION_CD)
-- Date:     2026-07-18 (Claude)

-- payments where the paying employer is Amity/Epidaurus
SELECT FORM_TYPE,
       EMPLR_NAML AS employer,
       TRY_CAST(PER_TOTAL AS DOUBLE)  AS period_total,
       TRY_CAST(CUM_TOTAL AS DOUBLE)  AS cumulative_total,
       TRY_CAST(FEES_AMT AS DOUBLE)   AS fees,
       FILING_ID, AMEND_ID
FROM lobby_payments
WHERE upper(EMPLR_NAML) LIKE '%AMITY%' OR upper(EMPLR_NAML) LIKE '%EPIDAURUS%'
ORDER BY FILING_ID, AMEND_ID;
