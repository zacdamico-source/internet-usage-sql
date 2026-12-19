-- 07_having_decade_growth.sql
-- Technique: GROUP BY + HAVING (filtering on aggregates).
-- Question: In the 2010s, which countries with a complete decade of data
-- (all 10 years reported) gained more than 50 percentage points?

SELECT e.entity_name,
       COUNT(*)                                        AS years_reported,
       ROUND(MIN(u.share_pct), 1)                      AS min_pct,
       ROUND(MAX(u.share_pct), 1)                      AS max_pct,
       ROUND(AVG(u.share_pct), 1)                      AS avg_pct,
       ROUND(MAX(CASE WHEN u.year = 2019 THEN u.share_pct END)
           - MAX(CASE WHEN u.year = 2010 THEN u.share_pct END), 1) AS gain_2010_2019
FROM internet_usage u
JOIN entities e USING (entity_id)
WHERE e.type_code = 'country'
  AND u.year BETWEEN 2010 AND 2019
GROUP BY e.entity_id, e.entity_name
HAVING COUNT(*) = 10
   AND MAX(CASE WHEN u.year = 2019 THEN u.share_pct END)
     - MAX(CASE WHEN u.year = 2010 THEN u.share_pct END) > 50
ORDER BY gain_2010_2019 DESC;
