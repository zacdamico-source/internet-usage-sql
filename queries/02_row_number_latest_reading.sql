-- 02_row_number_latest_reading.sql
-- Technique: ROW_NUMBER() to pick one row per group.
-- Question: What is each country's most recent reading? (Latest year differs
-- by country, so a plain WHERE year = 2024 would silently drop countries.)
-- Output: the 10 least-connected countries on their latest reading (2015 or later).

WITH latest AS (
    SELECT e.entity_name, u.year, u.share_pct,
           ROW_NUMBER() OVER (PARTITION BY u.entity_id ORDER BY u.year DESC) AS rn
    FROM internet_usage u
    JOIN entities e USING (entity_id)
    WHERE e.type_code = 'country'
)
SELECT entity_name, year AS latest_year, ROUND(share_pct, 1) AS share_pct
FROM latest
WHERE rn = 1
  AND year >= 2015          -- exclude stale readings (e.g. territories whose only row is 1990)
ORDER BY share_pct ASC
LIMIT 10;
