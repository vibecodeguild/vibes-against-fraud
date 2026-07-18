/*
Question: Which non-government recipients have unusually broad, concentrated,
          or rapidly growing state-grant portfolios?
Tables: v_grant_awards, d_entity_names, d_entities
Date: 2026-07-18

Breadth across agencies is a lead-ranking signal, not evidence of duplication.
Large nonprofits, utilities, universities, and statewide intermediaries may
legitimately operate many unrelated programs.
*/

WITH awards AS (
    SELECT
        n.entity_id,
        e.canonical_name,
        g.*
    FROM v_grant_awards g
    JOIN d_entity_names n
      ON n.source_table = 'grant_awards'
     AND n.raw_name = g.RecipientName
    JOIN d_entities e USING (entity_id)
    WHERE g.RecipientType IN ('Nonprofit', 'Business', 'Other Legal Entity', 'Tribal Government')
),
portfolio AS (
    SELECT
        entity_id,
        canonical_name,
        mode(RecipientType) AS recipient_type,
        COUNT(*) AS award_count,
        COUNT(DISTINCT AgencyDept) AS agency_count,
        COUNT(DISTINCT GrantID) AS program_count,
        COUNT(DISTINCT FiscalYear) AS fiscal_year_count,
        ROUND(SUM(award_amount), 2) AS total_award_amount,
        ROUND(MAX(award_amount), 2) AS largest_award,
        ROUND(SUM(award_amount) FILTER (WHERE FiscalYear = '2024-2025'), 2) AS fy2024_25_amount,
        ROUND(SUM(award_amount) FILTER (WHERE FiscalYear = '2022-2023'), 2) AS fy2022_23_amount
    FROM awards
    GROUP BY 1, 2
),
ranked AS (
    SELECT
        *,
        percent_rank() OVER (ORDER BY total_award_amount) AS dollar_rank,
        percent_rank() OVER (ORDER BY agency_count) AS agency_breadth_rank,
        percent_rank() OVER (ORDER BY program_count) AS program_breadth_rank,
        percent_rank() OVER (
            ORDER BY COALESCE(fy2024_25_amount, 0) - COALESCE(fy2022_23_amount, 0)
        ) AS growth_rank
    FROM portfolio
    WHERE award_count >= 3
)
SELECT
    *,
    ROUND(
        40 * dollar_rank
        + 25 * agency_breadth_rank
        + 20 * program_breadth_rank
        + 15 * growth_rank,
        1
    ) AS portfolio_review_score
FROM ranked
ORDER BY portfolio_review_score DESC, total_award_amount DESC
LIMIT 200;
