-- 10_digital_divide_income_groups.sql
-- Technique: CTE pivot (conditional aggregation) + LAG on a derived metric.
-- Question: Is the gap between high- and low-income countries narrowing?
-- The absolute gap (pp) and the ratio tell different stories.

WITH pivoted AS (
    SELECT u.year,
           MAX(CASE WHEN e.entity_code = 'OWID_HIC' THEN u.share_pct END) AS high_income,
           MAX(CASE WHEN e.entity_code = 'OWID_LIC' THEN u.share_pct END) AS low_income
    FROM internet_usage u
    JOIN entities e USING (entity_id)
    WHERE e.type_code = 'income_group'
    GROUP BY u.year
),
gap AS (
    SELECT year, high_income, low_income,
           high_income - low_income AS gap_pp,
           high_income / NULLIF(low_income, 0) AS ratio
    FROM pivoted
    WHERE high_income IS NOT NULL AND low_income IS NOT NULL
),
milestones AS (   -- filter first, so LAG compares one milestone to the previous one
    SELECT * FROM gap
    WHERE year % 5 = 0 OR year = (SELECT MAX(year) FROM gap)
)
SELECT year,
       ROUND(high_income, 1)                                AS high_income_pct,
       ROUND(low_income, 1)                                 AS low_income_pct,
       ROUND(gap_pp, 1)                                     AS gap_pp,
       ROUND(gap_pp - LAG(gap_pp) OVER (ORDER BY year), 1)  AS gap_change_vs_prev_milestone,
       ROUND(ratio, 1)                                      AS high_to_low_ratio
FROM milestones
ORDER BY year;
