#!/usr/bin/env bash
set -euo pipefail

# Generates, but does not package, the public TPC-H SF1 .tbl data files.
# Usage: ./scripts/download_tpch_sf1.sh [output-directory]
OUTPUT_DIR="${1:-data/tpch-sf1}"
DBGEN_DIR="${OUTPUT_DIR}/tpch-dbgen"
TABLE_DIR="${OUTPUT_DIR}/tbl"

command -v git >/dev/null
command -v make >/dev/null
command -v cc >/dev/null

mkdir -p "${OUTPUT_DIR}" "${TABLE_DIR}"

if [[ ! -d "${DBGEN_DIR}/.git" ]]; then
  git clone --depth 1 https://github.com/electrum/tpch-dbgen.git "${DBGEN_DIR}"
fi

(
  cd "${DBGEN_DIR}"
  make
  ./dbgen -s 1 -f
  mv -f *.tbl "${TABLE_DIR}/"
)

echo "Generated public TPC-H SF1 data in ${TABLE_DIR}."
echo "Next: TPCH_RESET_SCHEMA=1 ./scripts/load_tpch_sf1.sh ${TABLE_DIR}"
