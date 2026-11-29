#!/usr/bin/env bash
set -euo pipefail

for penalty in 1.0 5.0; do
  mvn --quiet exec:java \
    -Dexec.mainClass=edu.asu.cse510.indexadvisor.WriteAwareSelectionApplication \
    -Dexec.args="--workload workloads/tpch-balanced-mixed.json --budget 150 --write-penalty ${penalty}"
done
