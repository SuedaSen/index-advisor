# Physical Strategy Validation

- Workload: `workloads/tpch-dashboard-read-heavy.json`
- Budget: 500 MB
- Measurements: 3 warm-ups plus 7 timed runs per query/configuration; median reported
- Safety: all `idx_physical_validation_*` indexes were removed after the run; TPC-H row counts were checked before and after.

- The selection budget applies to HypoPG's estimated size. The physical size is reported separately because it can differ.

| Strategy | Estimated index MB | Physical index MB | Weighted baseline (ms-equivalent) | Weighted indexed (ms-equivalent) | Speedup |
|---|---:|---:|---:|---:|---:|
| Independent ranking | 493.5 | 113.0 | 129181.20 | 19447.90 | 6.64x |

Selected indexes: `tpch.lineitem(l_shipmode, l_shipdate); tpch.orders(o_orderdate, o_orderpriority); tpch.orders(o_orderdate); tpch.orders(o_orderdate, o_custkey); tpch.partsupp(ps_supplycost); tpch.supplier(s_nationkey); tpch.supplier(s_nationkey, s_suppkey)`

| Query | Frequency | Baseline median (ms) | Indexed median (ms) | Speedup |
|---|---:|---:|---:|---:|
| `Q1-customer-segment-orders` | 500 | 67.73 | 0.58 | 117.17x |
| `Q2-shipping-mode-summary` | 450 | 156.75 | 21.52 | 7.28x |
| `Q3-discounted-revenue` | 50 | 130.95 | 135.62 | 0.97x |
| `Q4-priority-orders` | 300 | 38.54 | 7.49 | 5.15x |
| `Q5-supplier-parts` | 250 | 26.69 | 1.79 | 14.90x |

| Joint re-evaluation (ours) | 474.7 | 109.4 | 129181.20 | 19378.00 | 6.67x |

Selected indexes: `tpch.orders(o_orderdate); tpch.partsupp(ps_supplycost); tpch.lineitem(l_shipmode, l_shipdate); tpch.supplier(s_nationkey, s_suppkey); tpch.orders(o_orderdate, o_orderpriority); tpch.partsupp(ps_supplycost, ps_suppkey); tpch.customer(c_mktsegment, c_custkey)`

| Query | Frequency | Baseline median (ms) | Indexed median (ms) | Speedup |
|---|---:|---:|---:|---:|
| `Q1-customer-segment-orders` | 500 | 67.73 | 0.66 | 102.62x |
| `Q2-shipping-mode-summary` | 450 | 156.75 | 21.35 | 7.34x |
| `Q3-discounted-revenue` | 50 | 130.95 | 136.76 | 0.96x |
| `Q4-priority-orders` | 300 | 38.54 | 7.52 | 5.13x |
| `Q5-supplier-parts` | 250 | 26.69 | 1.40 | 19.11x |

