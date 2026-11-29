# Physical Strategy Validation

- Workload: `workloads/tpch-balanced-mixed.json`
- Budget: 500 MB
- Measurements: 3 warm-ups plus 7 timed runs per query/configuration; median reported
- Safety: all `idx_physical_validation_*` indexes were removed after the run; TPC-H row counts were checked before and after.

| Strategy | Physical index MB | Weighted baseline (ms-equivalent) | Weighted indexed (ms-equivalent) | Speedup |
|---|---:|---:|---:|---:|
| Independent ranking | 113.0 | 91106.55 | 38895.45 | 2.34x |

Selected indexes: `tpch.lineitem(l_shipmode, l_shipdate); tpch.orders(o_orderdate, o_orderpriority); tpch.orders(o_orderdate); tpch.orders(o_orderdate, o_custkey); tpch.partsupp(ps_supplycost); tpch.supplier(s_nationkey); tpch.supplier(s_nationkey, s_suppkey)`

| Query | Frequency | Baseline median (ms) | Indexed median (ms) | Speedup |
|---|---:|---:|---:|---:|
| `Q1-customer-segment-orders` | 200 | 67.49 | 0.58 | 115.96x |
| `Q2-shipping-mode-summary` | 220 | 156.90 | 21.01 | 7.47x |
| `Q3-discounted-revenue` | 250 | 131.01 | 130.92 | 1.00x |
| `Q4-priority-orders` | 150 | 38.35 | 7.38 | 5.20x |
| `Q5-supplier-parts` | 180 | 25.47 | 1.77 | 14.36x |

| Joint re-evaluation (ours) | 104.9 | 91106.55 | 39180.01 | 2.33x |

Selected indexes: `tpch.orders(o_orderdate); tpch.partsupp(ps_supplycost); tpch.lineitem(l_shipmode, l_shipdate); tpch.supplier(s_nationkey, s_suppkey); tpch.orders(o_orderdate, o_orderpriority); tpch.partsupp(ps_supplycost, ps_suppkey)`

| Query | Frequency | Baseline median (ms) | Indexed median (ms) | Speedup |
|---|---:|---:|---:|---:|
| `Q1-customer-segment-orders` | 200 | 67.49 | 0.58 | 116.16x |
| `Q2-shipping-mode-summary` | 220 | 156.90 | 20.77 | 7.55x |
| `Q3-discounted-revenue` | 250 | 131.01 | 132.55 | 0.99x |
| `Q4-priority-orders` | 150 | 38.35 | 7.38 | 5.20x |
| `Q5-supplier-parts` | 180 | 25.47 | 1.38 | 18.44x |

