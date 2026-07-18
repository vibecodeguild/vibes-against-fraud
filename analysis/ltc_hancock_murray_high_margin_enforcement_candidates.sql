/*
Question: Which Hancock/Murray-linked California SNFs combine materially higher
          margins with higher historical enforcement than local size-matched peers?
Tables: v_ltc_hancock_murray_matched_peers
Date: 2026-07-18

This is a review queue, not a fraud score. The financial reports are 2024
submitted/in-process data; enforcement records span historical periods.
*/

SELECT
    hcai_id,
    facility_name,
    county,
    ROUND(average_beds, 1) AS average_beds,
    peer_count,
    ROUND(net_margin * 100, 1) AS net_margin_pct,
    ROUND(peer_net_margin * 100, 1) AS peer_net_margin_pct,
    ROUND(net_margin_delta * 100, 1) AS margin_delta_points,
    ROUND(revenue_premium * 100, 1) AS revenue_premium_pct,
    ROUND(productive_hours_delta, 2) AS staffing_hours_delta,
    ROUND(actions_delta_per_100_beds, 1) AS actions_delta_per_100_beds,
    ROUND(death_actions_delta_per_100_beds, 1) AS death_actions_delta_per_100_beds,
    ROUND(penalty_delta_per_bed, 0) AS penalty_delta_per_bed,
    ROUND(gross_related_transactions_pct_revenue * 100, 1)
        AS gross_related_transactions_pct_revenue
FROM v_ltc_hancock_murray_matched_peers
WHERE net_margin_delta >= 0.05
  AND actions_delta_per_100_beds > 0
  AND penalty_delta_per_bed > 0
ORDER BY net_margin_delta DESC, actions_delta_per_100_beds DESC;
