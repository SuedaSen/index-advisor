#!/usr/bin/env bash
set -euo pipefail

: "${PGHOST:=localhost}"
: "${PGPORT:=5432}"
: "${PGDATABASE:=index_advisor}"
: "${PGUSER:=advisor}"

psql -v ON_ERROR_STOP=1 -f sql/demo-q1-plan.sql
