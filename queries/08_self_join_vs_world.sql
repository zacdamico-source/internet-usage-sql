-- 08_self_join_vs_world.sql
-- Technique: self-join (internet_usage joined to itself on year).
-- Question: Which countries were below the world average in 2005 but above it
-- by 2024, i.e. leapfrogged the global benchmark?

WITH c AS (       -- country rows
    SELECT u.entity_id, e.entity_name, u.year, u.share_pct
    FROM internet_usage u JOIN entities e USING (entity_id)
    WHERE e.type_code = 'country'
),
w AS (            -- World rows
    SELECT u.year, u.share_pct
    FROM internet_usage u JOIN entities e USING (entity_id)
    WHERE e.entity_code = 'OWID_WRL'
)
SELECT c05.entity_name,
       ROUND(c05.share_pct, 1)                AS pct_2005,
       ROUND(w05.share_pct, 1)                AS world_2005,
       ROUND(c24.share_pct, 1)                AS pct_2024,
       ROUND(w24.share_pct, 1)                AS world_2024,
       ROUND(c24.share_pct - w24.share_pct, 1) AS lead_over_world_2024
FROM c AS c05
JOIN c AS c24 ON c24.entity_id = c05.entity_id AND c24.year = 2024   -- self-join
JOIN w AS w05 ON w05.year = c05.year
JOIN w AS w24 ON w24.year = c24.year
WHERE c05.year = 2005
  AND c05.share_pct < w05.share_pct
  AND c24.share_pct > w24.share_pct
ORDER BY lead_over_world_2024 DESC
LIMIT 15;
