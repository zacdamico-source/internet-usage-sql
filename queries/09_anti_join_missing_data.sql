-- 09_anti_join_missing_data.sql
-- Technique: anti-joins (NOT EXISTS and LEFT JOIN ... IS NULL) + recursive CTE.
-- Question: Data coverage audit.
--   Part A: which countries have NO 2024 observation?
--   Part B: which countries have holes inside their own reporting window?

-- Part A: NOT EXISTS anti-join
SELECT e.entity_code, e.entity_name,
       (SELECT MAX(year) FROM internet_usage u2 WHERE u2.entity_id = e.entity_id) AS last_year
FROM entities e
WHERE e.type_code = 'country'
  AND NOT EXISTS (SELECT 1 FROM internet_usage u
                  WHERE u.entity_id = e.entity_id AND u.year = 2024)
ORDER BY last_year, e.entity_name;

-- Part B: LEFT JOIN anti-join against a generated calendar of expected years.
-- Window = each country's first real reading (1990 rows are placeholder zeros)
-- through its last reading.
WITH RECURSIVE years(year) AS (
    SELECT 1991 UNION ALL SELECT year + 1 FROM years WHERE year < 2025
),
bounds AS (
    SELECT entity_id, MIN(year) AS first_year, MAX(year) AS last_year
    FROM internet_usage WHERE year > 1990 GROUP BY entity_id
),
expected AS (
    SELECT b.entity_id, y.year
    FROM bounds b JOIN years y ON y.year BETWEEN b.first_year AND b.last_year
)
SELECT e.entity_name,
       COUNT(*)              AS missing_years,
       GROUP_CONCAT(x.year, ', ') AS which_years
FROM expected x
JOIN entities e ON e.entity_id = x.entity_id AND e.type_code = 'country'
LEFT JOIN internet_usage u ON u.entity_id = x.entity_id AND u.year = x.year
WHERE u.entity_id IS NULL
GROUP BY e.entity_name
ORDER BY missing_years DESC, e.entity_name
LIMIT 15;
