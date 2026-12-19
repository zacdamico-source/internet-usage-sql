-- 05_running_total_countries_crossing_50.sql
-- Technique: running total with SUM() OVER (ORDER BY ... ROWS UNBOUNDED PRECEDING).
-- Question: How many countries had crossed the 50% mark by each year?

WITH first_cross AS (            -- first year each country reached 50%
    SELECT u.entity_id, MIN(u.year) AS cross_year
    FROM internet_usage u
    JOIN entities e USING (entity_id)
    WHERE e.type_code = 'country' AND u.share_pct >= 50
    GROUP BY u.entity_id
),
per_year AS (
    SELECT cross_year AS year, COUNT(*) AS new_countries
    FROM first_cross
    GROUP BY cross_year
)
SELECT year,
       new_countries,
       SUM(new_countries) OVER (ORDER BY year ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)
           AS cumulative_countries,
       ROUND(100.0 * SUM(new_countries) OVER (ORDER BY year)
             / (SELECT COUNT(*) FROM entities WHERE type_code = 'country'), 1)
           AS cumulative_pct_of_countries
FROM per_year
ORDER BY year;
