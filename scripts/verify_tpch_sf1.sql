CREATE EXTENSION IF NOT EXISTS hypopg;

WITH expected(table_name, expected_rows) AS (
    VALUES
        ('customer', 150000::bigint),
        ('orders', 1500000::bigint),
        ('lineitem', 6001215::bigint),
        ('partsupp', 800000::bigint),
        ('supplier', 10000::bigint)
), observed AS (
    SELECT 'customer'::text AS table_name, count(*)::bigint AS actual_rows FROM tpch.customer
    UNION ALL SELECT 'orders', count(*) FROM tpch.orders
    UNION ALL SELECT 'lineitem', count(*) FROM tpch.lineitem
    UNION ALL SELECT 'partsupp', count(*) FROM tpch.partsupp
    UNION ALL SELECT 'supplier', count(*) FROM tpch.supplier
)
SELECT e.table_name, e.expected_rows, o.actual_rows,
       CASE WHEN e.expected_rows = o.actual_rows THEN 'OK' ELSE 'MISMATCH' END AS status
FROM expected e JOIN observed o USING (table_name)
ORDER BY e.table_name;
