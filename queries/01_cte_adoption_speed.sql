-- 01_cte_adoption_speed.sql
-- Technique: multi-step CTE pipeline.
-- Question: Which countries went from 10% to 50% internet use the fastest?
-- Steps: (1) country-only series
--        (2) first year each threshold was reached
--        (3) last year *below* each threshold, to check the crossing was observed
--        (4) keep only crossings bracketed by consecutive-year readings
--            (gaps in the data would otherwise fake "0-year" adoption)
--        (5) rank fastest first.

WITH country_series AS (              -- step 1
    SELECT u.entity_id, e.entity_name, u.year, u.share_pct
    FROM internet_usage u
    JOIN entities e USING (entity_id)
    WHERE e.type_code = 'country'
),
threshold_years AS (                  -- step 2
    SELECT entity_id, entity_name,
           MIN(CASE WHEN share_pct >= 10 THEN year END) AS year_10,
           MIN(CASE WHEN share_pct >= 50 THEN year END) AS year_50
    FROM country_series
    GROUP BY entity_id, entity_name
),
bracketed AS (                        -- step 3
    SELECT t.entity_name, t.year_10, t.year_50,
           MAX(CASE WHEN s.share_pct < 10 AND s.year < t.year_10 THEN s.year END) AS last_below_10,
           MAX(CASE WHEN s.share_pct < 50 AND s.year < t.year_50 THEN s.year END) AS last_below_50
    FROM threshold_years t
    JOIN country_series s ON s.entity_id = t.entity_id
    WHERE t.year_10 IS NOT NULL AND t.year_50 IS NOT NULL
    GROUP BY t.entity_id, t.entity_name, t.year_10, t.year_50
),
adoption_speed AS (                   -- step 4
    SELECT entity_name, year_10, year_50,
           year_50 - year_10 AS years_10_to_50
    FROM bracketed
    WHERE year_10 - last_below_10 = 1
      AND year_50 - last_below_50 = 1
),
ranked AS (                           -- step 5
    SELECT *,
           RANK() OVER (ORDER BY years_10_to_50) AS speed_rank
    FROM adoption_speed
)
SELECT speed_rank, entity_name, year_10, year_50, years_10_to_50
FROM ranked
WHERE speed_rank <= 10
ORDER BY speed_rank, year_50, entity_name;
