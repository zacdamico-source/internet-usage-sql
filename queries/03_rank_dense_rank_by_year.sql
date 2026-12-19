-- 03_rank_dense_rank_by_year.sql
-- Technique: RANK() and DENSE_RANK() partitioned by year.
-- Question: Who led the world at each milestone year, and how do ties look?
-- Many countries hit 99-100%, so RANK leaves gaps after ties; DENSE_RANK does not.

WITH ranked AS (
    SELECT u.year, e.entity_name, ROUND(u.share_pct, 1) AS share_pct,
           RANK()       OVER (PARTITION BY u.year ORDER BY ROUND(u.share_pct, 1) DESC) AS rnk,
           DENSE_RANK() OVER (PARTITION BY u.year ORDER BY ROUND(u.share_pct, 1) DESC) AS dense_rnk
    FROM internet_usage u
    JOIN entities e USING (entity_id)
    WHERE e.type_code = 'country'
      AND u.year IN (1995, 2000, 2010, 2020, 2024)
)
SELECT year, rnk, dense_rnk, entity_name, share_pct
FROM ranked
WHERE dense_rnk <= 3
ORDER BY year, rnk, entity_name;
