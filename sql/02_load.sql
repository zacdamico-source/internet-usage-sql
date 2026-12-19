-- 02_load.sql
-- Loads the raw CSV into staging, then populates entities and internet_usage.
-- Run from the project root with the sqlite3 CLI:
--   sqlite3 internet_usage.db < sql/01_schema.sql
--   sqlite3 internet_usage.db < sql/02_load.sql

PRAGMA foreign_keys = ON;

-- 1. Bulk-load the CSV (skip the header row).
.import --csv --skip 1 data/raw/share-of-individuals-using-the-internet.csv stg_internet_usage

BEGIN;

-- 2. Dimension: classify each entity by its code.
INSERT INTO entities (entity_code, entity_name, type_code)
SELECT DISTINCT
    TRIM(code),
    TRIM(entity),
    CASE
        WHEN code = 'OWID_WRL'                                   THEN 'world'
        WHEN code IN ('OWID_HIC', 'OWID_UMC', 'OWID_LMC', 'OWID_LIC') THEN 'income_group'
        WHEN code LIKE 'WB\_%' ESCAPE '\'                        THEN 'wb_region'
        WHEN code IN ('OWID_AFR', 'OWID_ASI', 'OWID_EUR',
                      'OWID_NAM', 'OWID_OCE', 'OWID_SAM')        THEN 'continent'
        ELSE 'country'                                           -- ISO-3 codes and OWID_KOS
    END
FROM stg_internet_usage
WHERE TRIM(code) <> '';

-- 3. Fact: typed observations joined to the surrogate key.
INSERT INTO internet_usage (entity_id, year, share_pct)
SELECT e.entity_id,
       CAST(s.year AS INTEGER),
       ROUND(CAST(s.share_pct AS REAL), 4)
FROM stg_internet_usage AS s
JOIN entities AS e ON e.entity_code = TRIM(s.code)
WHERE TRIM(s.share_pct) <> '';

COMMIT;

-- 4. Load report: staging rows vs loaded rows (should match: 6659).
SELECT 'staging_rows' AS check_name, COUNT(*) AS n FROM stg_internet_usage
UNION ALL SELECT 'loaded_rows',  COUNT(*) FROM internet_usage
UNION ALL SELECT 'entities',     COUNT(*) FROM entities
UNION ALL SELECT 'countries',    COUNT(*) FROM entities WHERE type_code = 'country';

DROP TABLE stg_internet_usage;
