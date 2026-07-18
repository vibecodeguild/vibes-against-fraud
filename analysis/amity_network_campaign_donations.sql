-- Question: F-009 remaining action — campaign contributions from the Amity
--           network: the org itself, executives (Bond, Mullen), and the
--           lobbying firms on its payroll (Mosaic, Lang Hansen, Cate, Ballard,
--           Kidane, New Momentum). Who received the money?
-- Tables:   campaign_receipts (RCPT_CD, all_varchar), lobby_disclosure_covers,
--           calaccess_filer_filings, calaccess_filer_names
-- Date:     2026-07-18 (Claude)
-- Caution:  contributor names are self-reported free text; person-name matches
--           (BOND, CATE) collide with unrelated people — require employer field
--           corroboration before treating any person-row as the right person.
WITH latest AS (
    SELECT FILING_ID, MAX(TRY_CAST(AMEND_ID AS INT)) AS m
    FROM campaign_receipts GROUP BY FILING_ID
),
hits AS (
    SELECT r.FILING_ID,
           TRIM(COALESCE(r.CTRIB_NAMF, '') || ' ' || r.CTRIB_NAML) AS contributor,
           r.CTRIB_EMP  AS contributor_employer,
           r.CTRIB_OCC  AS contributor_occupation,
           TRY_CAST(r.AMOUNT AS DOUBLE) AS amount,
           TRY_CAST(r.RCPT_DATE AS DATE) AS rcpt_date
    FROM campaign_receipts r
    JOIN latest l ON l.FILING_ID = r.FILING_ID AND l.m = TRY_CAST(r.AMEND_ID AS INT)
    WHERE upper(COALESCE(r.CTRIB_EMP, '')) LIKE '%AMITY%'
       OR upper(COALESCE(r.CTRIB_EMP, '')) LIKE '%EPIDAURUS%'
       OR upper(COALESCE(r.CTRIB_NAML, '')) LIKE '%AMITY%'
       OR upper(COALESCE(r.CTRIB_NAML, '')) LIKE '%EPIDAURUS%'
       OR upper(COALESCE(r.CTRIB_NAML, '')) LIKE '%MOSAIC SOLUTIONS%'
       OR (upper(COALESCE(r.CTRIB_EMP, '')) LIKE '%MOSAIC SOLUTIONS%')
)
SELECT h.contributor, h.contributor_employer, h.contributor_occupation,
       h.amount, h.rcpt_date,
       n.NAML AS recipient_committee
FROM hits h
LEFT JOIN calaccess_filer_filings ff ON ff.FILING_ID = h.FILING_ID
LEFT JOIN calaccess_filer_names n
       ON n.FILER_ID = ff.FILER_ID
      AND n.NAML IS NOT NULL
QUALIFY ROW_NUMBER() OVER (PARTITION BY h.FILING_ID, h.contributor, h.amount, h.rcpt_date ORDER BY n.EFFECT_DT DESC) = 1
ORDER BY h.rcpt_date DESC NULLS LAST
LIMIT 60;
