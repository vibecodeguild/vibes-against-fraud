/*
Question: Does the California Grants Portal publish the same AHSC Round 8
          award cohort under both SGC and HCD, and what does that do to totals?
Tables: v_grant_awards
Date: 2026-07-18

The 24 PortalID pairs below were matched to the official SGC Round 8 award
summaries and HCD Round 8 award list. These are award listings, not payments.
*/

WITH pair_map(sgc_portal_id, hcd_portal_id) AS (
    VALUES
        (85211, 153843), (85223, 153819), (85226, 153822), (85229, 153825),
        (85232, 153828), (85235, 153876), (85238, 153852), (85241, 153831),
        (85244, 153834), (85247, 153837), (85250, 153855), (85253, 153846),
        (85256, 153879), (85259, 153861), (85262, 153858), (85265, 153867),
        (85268, 153840), (85271, 153873), (85274, 153882), (85277, 153849),
        (85280, 153885), (85283, 153888), (85286, 153864), (85289, 153870)
),
paired AS (
    SELECT
        p.sgc_portal_id,
        p.hcd_portal_id,
        s.GrantID AS sgc_grant_id,
        h.GrantID AS hcd_grant_id,
        s.ProjectTitle AS sgc_project_title,
        h.ProjectTitle AS hcd_project_title,
        s.RecipientName AS sgc_recipient,
        h.RecipientName AS hcd_recipient,
        s.award_amount AS sgc_amount,
        h.award_amount AS hcd_amount,
        h.award_amount - s.award_amount AS hcd_minus_sgc,
        h.award_amount = s.award_amount AS exact_amount_match
    FROM pair_map p
    JOIN v_grant_awards s ON s.PortalID = p.sgc_portal_id
    JOIN v_grant_awards h ON h.PortalID = p.hcd_portal_id
)
SELECT *
FROM paired
ORDER BY sgc_project_title;

WITH cohort AS (
    SELECT GrantID, COUNT(*) AS rows, SUM(award_amount) AS portal_total
    FROM v_grant_awards
    WHERE GrantID IN (49460, 57624)
    GROUP BY GrantID
)
SELECT
    SUM(rows) AS combined_portal_rows,
    SUM(portal_total) AS combined_portal_total,
    MAX(CASE WHEN GrantID = 49460 THEN portal_total END) AS official_cohort_total,
    SUM(portal_total)
      - MAX(CASE WHEN GrantID = 49460 THEN portal_total END) AS naive_excess,
    MAX(CASE WHEN GrantID = 49460 THEN portal_total END)
      - MAX(CASE WHEN GrantID = 57624 THEN portal_total END) AS cohort_total_difference
FROM cohort;
