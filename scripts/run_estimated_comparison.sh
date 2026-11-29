#!/usr/bin/env bash
set -euo pipefail

mvn --quiet exec:java \
  -Dexec.mainClass=edu.asu.cse510.indexadvisor.StrategyComparisonApplication \
  -Dexec.args='--budgets 150,500'
