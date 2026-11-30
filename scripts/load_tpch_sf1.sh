#!/usr/bin/env bash
set -euo pipefail

# Loads dbgen-produced SF1 .tbl files into a fresh tpch schema.
# This script is intentionally destructive only when TPCH_RESET_SCHEMA=1 is set.
DATA_DIR="${1:?Usage: TPCH_RESET_SCHEMA=1 ./scripts/load_tpch_sf1.sh /path/to/tbl}"

: "${PGHOST:=localhost}"
: "${PGPORT:=5432}"
: "${PGDATABASE:=index_advisor}"
: "${PGUSER:=advisor}"
export PGHOST PGPORT PGDATABASE PGUSER

if [[ "${TPCH_RESET_SCHEMA:-}" != "1" ]]; then
  echo "Refusing to replace tpch data. Re-run with TPCH_RESET_SCHEMA=1 after confirming the database target." >&2
  exit 1
fi

command -v psql >/dev/null
for table in region nation supplier customer part partsupp orders lineitem; do
  [[ -f "${DATA_DIR}/${table}.tbl" ]] || { echo "Missing ${DATA_DIR}/${table}.tbl" >&2; exit 1; }
done

psql -v ON_ERROR_STOP=1 -f sql/tpch-sf1-schema.sql

for table in region nation supplier customer part partsupp orders lineitem; do
  echo "Loading ${table}..."
  sed 's/|$//' "${DATA_DIR}/${table}.tbl" | \
    psql -v ON_ERROR_STOP=1 -c "COPY tpch.${table} FROM STDIN WITH (FORMAT csv, DELIMITER '|', NULL '');"
done

psql -v ON_ERROR_STOP=1 -c 'ANALYZE;'
psql -v ON_ERROR_STOP=1 -f scripts/verify_tpch_sf1.sql
echo "TPC-H SF1 load and verification completed."
