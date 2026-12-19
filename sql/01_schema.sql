-- 01_schema.sql
-- Schema for the OWID / ITU "Share of the population using the Internet" dataset.
-- Target engine: SQLite 3.25+ (window functions). Portable to PostgreSQL with
-- minor type changes (INTEGER PRIMARY KEY -> SERIAL/IDENTITY).

PRAGMA foreign_keys = ON;

DROP TABLE IF EXISTS internet_usage;
DROP TABLE IF EXISTS entities;
DROP TABLE IF EXISTS entity_types;
DROP TABLE IF EXISTS stg_internet_usage;

-- Lookup: what kind of entity a row describes. The source CSV mixes countries
-- with continents, World Bank regions, income groups and the World aggregate,
-- so analyses must be able to filter to countries only.
CREATE TABLE entity_types (
    type_code   TEXT PRIMARY KEY,
    description TEXT NOT NULL
);

-- Dimension: one row per country / aggregate.
CREATE TABLE entities (
    entity_id   INTEGER PRIMARY KEY,               -- surrogate key
    entity_code TEXT    NOT NULL UNIQUE,           -- ISO alpha-3 or OWID_/WB_ code
    entity_name TEXT    NOT NULL UNIQUE,
    type_code   TEXT    NOT NULL REFERENCES entity_types (type_code)
);

-- Fact: one observation per entity per year.
CREATE TABLE internet_usage (
    entity_id INTEGER NOT NULL REFERENCES entities (entity_id) ON DELETE CASCADE,
    year      INTEGER NOT NULL CHECK (year BETWEEN 1960 AND 2100),
    share_pct REAL    NOT NULL CHECK (share_pct BETWEEN 0 AND 100),
    PRIMARY KEY (entity_id, year)
);

CREATE INDEX idx_usage_year ON internet_usage (year);

-- Staging table: raw CSV lands here untyped, then gets cleaned into the model.
CREATE TABLE stg_internet_usage (
    entity     TEXT,
    code       TEXT,
    year       TEXT,
    share_pct  TEXT
);

INSERT INTO entity_types (type_code, description) VALUES
    ('country',      'Sovereign country or territory (ISO alpha-3, plus Kosovo)'),
    ('continent',    'OWID continent aggregate (population-weighted)'),
    ('wb_region',    'World Bank regional aggregate'),
    ('income_group', 'World Bank income group aggregate'),
    ('world',        'Global aggregate');
