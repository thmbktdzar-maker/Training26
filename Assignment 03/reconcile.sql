WITH expected AS (
  SELECT count(*) AS value
  FROM read_csv_auto('../Assignment 02/order_items.csv') i
  JOIN read_csv_auto('../Assignment 02/orders.csv') o USING (order_id)
  WHERE o.status = 'completed'
), actual AS (
  SELECT count(*) AS value FROM fct_order_items
)
SELECT 'row_count_completed_items' AS check_name,
       expected.value AS expected,
       actual.value AS actual,
       CASE WHEN expected.value = actual.value THEN 'PASS' ELSE 'FAIL' END AS result
FROM expected, actual;

WITH expected AS (
  SELECT round(sum(i.qty * i.unit_price), 2) AS value
  FROM read_csv_auto('../Assignment 02/order_items.csv') i
  JOIN read_csv_auto('../Assignment 02/orders.csv') o USING (order_id)
  WHERE o.status = 'completed'
), actual AS (
  SELECT round(sum(line_revenue), 2) AS value FROM fct_order_items
)
SELECT 'line_revenue_sum' AS check_name,
       expected.value AS expected,
       actual.value AS actual,
       CASE WHEN expected.value = actual.value THEN 'PASS' ELSE 'FAIL' END AS result
FROM expected, actual;

WITH violations AS (
  SELECT count(*) AS value
  FROM fct_order_items f
  WHERE f.order_item_id IS NULL
     OR f.order_id IS NULL
     OR f.order_date IS NULL
     OR f.customer_id IS NULL
     OR f.product_id IS NULL
     OR NOT EXISTS (SELECT 1 FROM dim_product p WHERE p.product_id = f.product_id)
)
SELECT 'no_null_keys_and_product_fk' AS check_name,
       0 AS expected,
       violations.value AS actual,
       CASE WHEN violations.value = 0 THEN 'PASS' ELSE 'FAIL' END AS result
FROM violations;

WITH expected AS (
  SELECT count(*) AS value
  FROM read_csv_auto('../Assignment 02/orders.csv')
  WHERE delivered_at IS NOT NULL
    AND delivered_at > promised_at + INTERVAL 30 MINUTE
), actual AS (
  SELECT count(*) AS value FROM fct_orders WHERE is_late
)
SELECT 'is_late_count' AS check_name,
       expected.value AS expected,
       actual.value AS actual,
       CASE WHEN expected.value = actual.value THEN 'PASS' ELSE 'FAIL' END AS result
FROM expected, actual;
