-- 06_running_total_regional_gains.sql
-- Technique: LAG + running total partitioned by group.
-- Question: For each World Bank region, how have percentage-point gains
-- accumulated since 2004, and which decade added the most?

WITH regional AS (
    SELECT e.entity_name AS region, u.year, u.share_pct,
           u.share_pct - LAG(u.share_pct) OVER (PARTITION BY u.entity_id ORDER BY u.year) AS pp_gain
    FROM internet_usage u
    JOIN entities e USING (entity_id)
    WHERE e.type_code = 'wb_region' AND u.year >= 2004   -- 2004 is the LAG base
),
running AS (
    -- Window must run on the full series; filter to milestone years afterwards,
    -- otherwise WHERE would drop rows before the running sum sees them.
    SELECT region, year, share_pct, pp_gain,
           SUM(pp_gain) OVER (PARTITION BY region ORDER BY year
                              ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)
               AS cumulative_pp_since_2004
    FROM regional
    WHERE year >= 2005
)
SELECT region, year,
       ROUND(share_pct, 1)                AS share_pct,
       ROUND(pp_gain, 2)                  AS pp_gain_this_year,
       ROUND(cumulative_pp_since_2004, 1) AS cumulative_pp_since_2004
FROM running
WHERE year IN (2010, 2015, 2020, 2025)
ORDER BY region, year;
