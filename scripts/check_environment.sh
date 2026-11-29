#!/usr/bin/env bash
set -euo pipefail

command -v java >/dev/null
command -v mvn >/dev/null

java_version="$(java -version 2>&1 | head -n 1)"
echo "Java: ${java_version}"
echo "Maven: $(mvn -version | head -n 1)"

for value in ADVISOR_DB_URL ADVISOR_DB_USER ADVISOR_DB_PASSWORD; do
  if [[ -z "${!value:-}" ]]; then
    echo "Missing required environment variable: ${value}" >&2
    exit 1
  fi
done

echo "JDBC target: ${ADVISOR_DB_URL}"
echo "Environment check passed."
