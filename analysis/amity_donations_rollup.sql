-- Question: F-009 — clean rollup of campaign donations from people whose
--           EMPLOYER is Amity/Epidaurus (kills the Amity-Okamoto-orthodontist
--           name-collision noise), plus Mosaic partners, by contributor.
-- Tables:   campaign_receipts (+ filer names for recipients)
-- Date:     2026-07-18 (Claude)
WITH latest AS (
    SELECT FILING_ID, MAX(TRY_CAST(AMEND_ID AS INT)) AS m
    FROM campaign_receipts GROUP BY FILING_ID
),
clean AS (
    SELECT TRIM(COALESCE(r.CTRIB_NAMF,'') || ' ' || r.CTRIB_NAML) AS contributor,
           upper(r.CTRIB_EMP) AS employer,
           TRY_CAST(r.AMOUNT AS DOUBLE) AS amount,
           COALESCE(TRY_CAST(r.RCPT_DATE AS DATE),
                    TRY_CAST(strptime(r.RCPT_DATE, '%m/%d/%Y %H:%M:%S %p') AS DATE)) AS d
    FROM campaign_receipts r
    JOIN latest l ON l.FILING_ID = r.FILING_ID AND l.m = TRY_CAST(r.AMEND_ID AS INT)
    WHERE upper(COALESCE(r.CTRIB_EMP,'')) LIKE '%AMITY FOUNDATION%'
       OR upper(COALESCE(r.CTRIB_EMP,'')) = 'EPIDAURUS'
       OR upper(COALESCE(r.CTRIB_EMP,'')) LIKE '%MOSAIC SOLUTIONS%'
)
SELECT contributor, employer,
       COUNT(*) AS donations,
       ROUND(SUM(amount), 0) AS total,
       MIN(d) AS first_dt, MAX(d) AS last_dt
FROM clean
GROUP BY 1, 2
ORDER BY total DESC
LIMIT 20;
