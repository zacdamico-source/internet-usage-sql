# Global Internet Adoption — SQL Analysis

A SQL project on the share of each country's population using the internet, 1990–2025. It builds a normalized SQLite schema, loads the raw CSV through a staging table, and answers ten analysis questions using CTEs, window functions, aggregation with `HAVING`, self-joins and anti-joins.

## Dataset

| | |
|---|---|
| Source | [Our World in Data: Share of the population using the Internet](https://ourworldindata.org/grapher/share-of-individuals-using-the-internet), from ITU World Telecommunication/ICT Indicators via World Bank (2026) |
| File | `data/raw/share-of-individuals-using-the-internet.csv` (6,659 rows, 231 entities, 1990–2025) |
| Measure | % of population that used the internet in the last 3 months (any device) |

Entities include 213 countries/territories plus aggregates: 6 continents, 7 World Bank regions, 4 income groups and World.

## Schema

```
entity_types (type_code PK, description)
      │1
      │∞
entities (entity_id PK, entity_code UNIQUE, entity_name UNIQUE, type_code FK)
      │1
      │∞
internet_usage (entity_id FK, year, share_pct)   PK (entity_id, year)
```

- `entity_types` separates countries from aggregates, so country-level queries don't double-count regions.
- `CHECK` constraints enforce `share_pct BETWEEN 0 AND 100` and a sane year range.
- `sql/02_load.sql` imports the CSV into `stg_internet_usage`, classifies each entity by its code (`OWID_WRL`, `WB_*`, `OWID_HIC`…), casts types, inserts the data, prints a row-count reconciliation (6,659 in, 6,659 loaded) and drops the staging table.

## Queries

| # | File | Technique | Question |
|---|---|---|---|
| 01 | `01_cte_adoption_speed.sql` | 5-step CTE pipeline, `RANK` | Fastest countries from 10% to 50% |
| 02 | `02_row_number_latest_reading.sql` | `ROW_NUMBER` | Each country's latest reading; least connected |
| 03 | `03_rank_dense_rank_by_year.sql` | `RANK` vs `DENSE_RANK` | Leaders at milestone years, with ties |
| 04 | `04_lag_lead_yoy_change.sql` | `LAG` / `LEAD`, named `WINDOW` | Biggest single-year jumps, and whether they held |
| 05 | `05_running_total_countries_crossing_50.sql` | Running total `SUM() OVER` | Countries past 50% by year (cumulative) |
| 06 | `06_running_total_regional_gains.sql` | `LAG` + partitioned running total | Cumulative pp gains by World Bank region |
| 07 | `07_having_decade_growth.sql` | `GROUP BY … HAVING` | Countries with full 2010s data that gained >50 pp |
| 08 | `08_self_join_vs_world.sql` | Self-join | Countries below the world average in 2005, above it in 2024 |
| 09 | `09_anti_join_missing_data.sql` | `NOT EXISTS`, `LEFT JOIN … IS NULL`, recursive CTE | Coverage audit: missing 2024 data, gaps in each series |
| 10 | `10_digital_divide_income_groups.sql` | CTE pivot + `LAG` | Is the high- vs low-income gap closing? |

Each query's output is saved in `results/`.

## Key findings

- **Adoption speed:** South Korea and San Marino went from 10% to 50% in 2 years (1999→2001). Kazakhstan (2008→2011) and Slovakia did it in 3.
- **Tipping point:** 2 countries had passed 50% by 2000; 59 by 2010; 160 (75% of countries) by 2024.
- **Least connected (latest reading, 2015+):** South Sudan 6.7% (2019), Burundi 8.6%, Uganda 8.9% (2024).
- **Leapfroggers:** Saudi Arabia went from 12.7% (below the world's 15.6%) in 2005 to 100% in 2024. Jordan, Oman, Kazakhstan and China made similar moves.
- **Regional:** South Asia gained 12.8 pp in 2020 alone and 65.7 pp since 2004. Sub-Saharan Africa is still at 35.7% in 2025.
- **Digital divide:** the high-to-low-income *ratio* fell from 52.9× (2005) to 4.0× (2025). The *absolute* gap stayed at about 71 pp from 2015 to 2025: the ratio narrowed while the absolute gap did not.

## Data caveats handled in the queries

- **1990 placeholder zeros:** 191 of 214 rows for 1990 are 0, followed by gaps until the mid-1990s. Coverage logic (Q09) starts each series at its first post-1990 reading.
- **Gaps in series:** year-over-year changes (Q04) count only consecutive-year pairs. Adoption speed (Q01) keeps only crossings bracketed by consecutive readings. Without this, Nauru, Curaçao and Kosovo showed fake "0-year" adoption.
- **Uneven latest year:** 31 countries have no 2024 value, so "latest" uses `ROW_NUMBER` rather than `WHERE year = 2024` (Q02).
- **Window-after-filter:** when output is limited to milestone years, the filter runs in an outer query so `LAG` and running sums still see the full series (Q06).

## How to run

Requires `sqlite3` ≥ 3.25 (for window functions).

```bash
./run_all.sh                 # builds internet_usage.db, runs every query into results/
# or step by step:
sqlite3 internet_usage.db < sql/01_schema.sql
sqlite3 internet_usage.db < sql/02_load.sql
sqlite3 -header -column internet_usage.db < queries/04_lag_lead_yoy_change.sql
```

## Structure

```
data/raw/        source CSV + OWID metadata
sql/             01_schema.sql, 02_load.sql
queries/         10 analysis queries
results/         saved output of each query
run_all.sh       rebuild + run everything
```
