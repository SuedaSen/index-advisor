#!/usr/bin/env bash
set -euo pipefail

for workload in \
  workloads/tpch-dashboard-read-heavy.json \
  workloads/tpch-balanced-mixed.json \
  workloads/tpch-analytical-aggregation.json; do
  mvn --quiet exec:java \
    -Dexec.mainClass=edu.asu.cse510.indexadvisor.PhysicalStrategyValidationApplication \
    -Dexec.args="--workload ${workload} --budget 500 --repetitions 3"
done
