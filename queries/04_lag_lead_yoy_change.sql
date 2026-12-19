-- 04_lag_lead_yoy_change.sql
-- Technique: LAG / LEAD for period-over-period change.
-- Question: What were the biggest single-year jumps in internet use?
-- Gaps exist in the series, so only consecutive-year pairs count (prev_year = year - 1).
-- LEAD shows whether the jump held up the following year.

WITH changes AS (
    SELECT e.entity_name, u.year, u.share_pct,
           LAG(u.year)       OVER w AS prev_year,
           LAG(u.share_pct)  OVER w AS prev_share,
           LEAD(u.share_pct) OVER w AS next_share
    FROM internet_usage u
    JOIN entities e USING (entity_id)
    WHERE e.type_code = 'country'
    WINDOW w AS (PARTITION BY u.entity_id ORDER BY u.year)
)
SELECT entity_name,
       prev_year || '->' || year                AS period,
       ROUND(prev_share, 1)                     AS prev_pct,
       ROUND(share_pct, 1)                      AS curr_pct,
       ROUND(share_pct - prev_share, 1)         AS yoy_pp_change,
       ROUND(next_share - share_pct, 1)         AS following_year_change
FROM changes
WHERE prev_year = year - 1
ORDER BY yoy_pp_change DESC
LIMIT 15;
