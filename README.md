# CSE 510 Group 7 PostgreSQL Index Advisor

This artifact reproduces the code paths and experiments reported in **A Budget Aware Workload Index Advisor for PostgreSQL**. It is a Java 21 project that reads weighted SQL workloads, derives B-tree candidates, evaluates them with PostgreSQL and HypoPG, selects candidates under a storage budget, and validates selected configurations with temporary physical indexes.

## What is included

- `src/`: advisor implementation and five DB-independent JUnit tests.
- `workloads/`: the three TPC-H workload profiles used in the report.
- `sql/`: a DataGrip metadata view and a focused Q1 plan demonstration.
- `scripts/`: environment checks and commands for every reported experiment.
- `output/reports/`: stored output from the reported experiments.
- `docs/`: evidence summaries used to prepare the report.

Raw TPC-H data is intentionally not included. The course instructions allow public datasets to be referenced instead of packaged. Obtain the TPC-H tools and specification from the Transaction Processing Performance Council: <https://www.tpc.org/tpch/>.

## Requirements

1. Java 21 and Maven 3.9 or newer.
2. PostgreSQL 17 reachable through JDBC.
3. The PostgreSQL `hypopg` extension installed and enabled in the experiment database.
4. TPC-H data at scale factor 1 loaded in schema `tpch`.
5. A shell with `bash`; `psql` is needed for database setup and physical experiments.
6. `git`, `make`, and a C compiler only when generating the public TPC-H SF1 data locally.

The project uses Maven to download Java dependencies. Its direct dependencies are PostgreSQL JDBC 42.7.13, Jackson Databind 2.20.1, JSqlParser 5.3, and JUnit Jupiter 5.11.4. `scripts/build_project.sh` resolves these dependencies and builds the project.

## Database prerequisites

Create a PostgreSQL database and enable HypoPG:

```sql
CREATE DATABASE index_advisor;
\c index_advisor
CREATE EXTENSION IF NOT EXISTS hypopg;
```

### Generate and load the public dataset

Raw data is intentionally excluded from this artifact. The following script clones the public `dbgen` source and generates the eight TPC-H SF1 `.tbl` files locally. It does not download or include a prebuilt dataset.

```bash
./scripts/download_tpch_sf1.sh data/tpch-sf1
```

After setting the PostgreSQL connection variables below, load those files into a **disposable database**. This deliberately requires `TPCH_RESET_SCHEMA=1` because it drops and recreates the `tpch` schema.

```bash
TPCH_RESET_SCHEMA=1 ./scripts/load_tpch_sf1.sh data/tpch-sf1/tbl
```

The loader creates the schema, primary/foreign keys, and HypoPG extension, loads the generated files, runs `ANALYZE`, and verifies the expected SF1 row counts. The experiment expects the following counts:

| Relation | Expected SF1 rows |
|---|---:|
| `customer` | 150,000 |
| `orders` | 1,500,000 |
| `lineitem` | 6,001,215 |
| `partsupp` | 800,000 |
| `supplier` | 10,000 |

Set the JDBC connection values before running Java applications. The values below match the original local development setup; replace them for your database.

```bash
export ADVISOR_DB_URL='jdbc:postgresql://localhost:5432/index_advisor'
export ADVISOR_DB_USER='advisor'
export ADVISOR_DB_PASSWORD='advisor_dev_password'
```

Then verify the installation and data:

```bash
./scripts/check_environment.sh
PGPASSWORD="$ADVISOR_DB_PASSWORD" psql -h localhost -U "$ADVISOR_DB_USER" -d index_advisor -f scripts/verify_tpch_sf1.sql
```

## Quick start

```bash
unzip CSE510-Group7-IndexAdvisor-Artifact.zip
cd CSE510-index-advisor

./scripts/build_project.sh
./scripts/run_unit_tests.sh
./scripts/run_estimated_comparison.sh
```

The test suite does not need a running database. The strategy-comparison command and all physical-validation commands do.

## Reproduce the reported results

Run every command from the repository root. Each script stops on the first shell error.

| Script | Purpose | Database writes |
|---|---|---|
| `build_project.sh` | Resolves Maven dependencies and builds the Java project | None |
| `download_tpch_sf1.sh` | Clones public TPC-H `dbgen` source and generates SF1 `.tbl` files locally | Files only under the chosen output directory |
| `load_tpch_sf1.sh` | Creates and loads a fresh TPC-H schema from generated `.tbl` files | Replaces the `tpch` schema only with explicit `TPCH_RESET_SCHEMA=1` |
| `run_unit_tests.sh` | Runs SQL parsing, candidate generation, workload loading, and index-definition tests | None |
| `run_estimated_comparison.sh` | Compares independent, static benefit-per-byte, and joint selection with HypoPG | Hypothetical indexes only |
| `run_physical_validation.sh` | Runs three repetitions for all workload profiles at a 500 MB estimated budget | Temporary `idx_physical_validation_*` indexes; removed automatically |
| `run_write_aware_sensitivity.sh` | Compares write-aware selections at penalty weights 1.0 and 5.0 | Hypothetical indexes only |
| `run_q1_plan_demo.sh` | Reproduces the focused Q1 plan comparison | Temporary `idx_demo_q1_orders_date`; removed by the SQL script |

The physical experiment performs three warm-ups and seven timed executions for each query/configuration, then reports the median. It alternates strategy order across repetitions. Reports are written beneath `output/reports/`; preserve those files when comparing against the submitted technical report.

## Reproducibility notes

- The 150 MB and 500 MB budgets apply to HypoPG's index-size estimate. Physical index bytes are measured separately because the two values can differ.
- PostgreSQL cache state, statistics, machine load, and database version can change elapsed time. Reproduction should compare conclusions and trends rather than expect identical milliseconds.
- The workload profiles hold SQL templates and data constant; only query frequency differs.
- The write-aware policy is a configurable selection priority. The report presents a sensitivity result and does not claim a universal reduction in write overhead.
- No LLM prompts or synthetic-data generators are used by the project itself.
- Coding-assistant tools were used only to organize this reproducibility package and typeset the accompanying report; they are not part of the advisor, workload generation, or experimental measurement path.

## Repository layout

```text
src/main/java/                 Advisor and experiment applications
src/test/java/                 DB-independent JUnit tests
src/main/resources/workloads/  Default five-query workload
workloads/                     Three profile JSON files
scripts/                       Reproduction entry points
sql/                           Optional DataGrip helpers
docs/                          Result and experiment evidence summaries
output/reports/                Stored experimental outputs
```

## Cleanup and safety

The physical validation names its indexes with `idx_physical_validation_` and deletes them in a `finally` block. The Q1 demo drops its `idx_demo_q1_orders_date` index at both the beginning and the end of the script. `load_tpch_sf1.sh` recreates the `tpch` schema only after an explicit opt-in variable. Run experiments against a disposable copy of the TPC-H database if you need strict isolation from other work.

## Team and disclosure

Mehmet Aksit implemented workload analysis, SQL parsing, candidate generation, integration, and unit tests. Sueda Sen implemented selection strategies, benchmarking, physical validation, documentation, and visual evidence. Both members contributed to architecture, experiment design, result interpretation, report, and presentation.

Coding-assistant tools were used to help organize this artifact package and typeset the accompanying technical report. The source code and reported experiment outputs are included for inspection and reproduction.
