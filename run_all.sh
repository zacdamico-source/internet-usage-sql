#!/usr/bin/env bash
# Build the database from scratch and run every analysis query.
# Usage: ./run_all.sh   (requires sqlite3 >= 3.25)
set -euo pipefail
cd "$(dirname "$0")"
DB=internet_usage.db
rm -f "$DB"
sqlite3 "$DB" < sql/01_schema.sql
sqlite3 -header -column "$DB" < sql/02_load.sql
mkdir -p results
for q in queries/*.sql; do
  out="results/$(basename "${q%.sql}").txt"
  sqlite3 -header -column "$DB" < "$q" > "$out"
  echo "ran $q -> $out ($(wc -l < "$out") lines)"
done
