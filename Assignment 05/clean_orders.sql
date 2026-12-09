CREATE OR REPLACE TEMP VIEW raw_orders AS
SELECT *
FROM read_csv('../Assignment 04/orders_raw.csv', all_varchar = true);

SELECT COUNT(*) AS raw_rows,
       (SELECT COUNT(*) FROM (SELECT DISTINCT * FROM raw_orders)) AS distinct_rows,
       COUNT(*) - (SELECT COUNT(*) FROM (SELECT DISTINCT * FROM raw_orders)) AS duplicate_rows_removed
FROM raw_orders;

SELECT customer_id,
       promo_code,
       COUNT(*) AS orders,
       MIN(order_ts) AS first_order_ts,
       MAX(order_ts) AS last_order_ts
FROM raw_orders
WHERE customer_id = '9999' OR promo_code = 'TEST100'
GROUP BY customer_id, promo_code
ORDER BY orders DESC;

SELECT order_id, customer_id, order_ts, channel, fulfilment, zone, promo_code, status
FROM raw_orders
WHERE customer_id = '9999' AND promo_code = 'TEST100'
ORDER BY order_id;

CREATE OR REPLACE TEMP VIEW raw_clean AS
SELECT *
FROM (SELECT DISTINCT * FROM raw_orders)
WHERE NOT (TRIM(customer_id) = '9999' AND TRIM(promo_code) = 'TEST100');

SELECT status,
       LENGTH(status) AS raw_length,
       COUNT(*) AS raw_count
FROM raw_clean
GROUP BY status, LENGTH(status)
ORDER BY status, raw_length;

SELECT CASE
           WHEN LOWER(TRIM(status)) IN ('complete', 'completed') THEN 'completed'
           WHEN LOWER(TRIM(status)) = 'cancelled' THEN 'cancelled'
           WHEN LOWER(TRIM(status)) = 'refunded' THEN 'refunded'
       END AS status,
       COUNT(*) AS normalized_count
FROM raw_clean
GROUP BY 1
ORDER BY 1;

SELECT delivery_fee AS raw_delivery_fee,
       CAST(REPLACE(delivery_fee, '$', '') AS DECIMAL(10, 2)) AS parsed_delivery_fee,
       COUNT(*) AS n
FROM raw_clean
GROUP BY delivery_fee
ORDER BY raw_delivery_fee;

SELECT CASE
           WHEN order_ts LIKE '%/%' THEN 'm/d/Y'
           WHEN regexp_matches(order_ts, '^[0-9]{2} [A-Z][a-z]{2} [0-9]{4}') THEN 'd Mon Y'
           ELSE 'Y-m-d'
       END AS raw_format,
       COUNT(*) AS n
FROM raw_clean
GROUP BY 1
ORDER BY n DESC;

SELECT COUNT(*) AS rows_after_dedup_and_test_exclusion,
       COUNT(*) FILTER (
           WHERE try_strptime(order_ts, ['%Y-%m-%d %H:%M', '%m/%d/%Y %H:%M', '%d %b %Y %H:%M']) IS NULL
       ) AS null_order_ts
FROM raw_clean;

CREATE OR REPLACE TABLE clean_orders AS
SELECT CAST(TRIM(order_id) AS INTEGER) AS order_id,
       CAST(TRIM(customer_id) AS INTEGER) AS customer_id,
       try_strptime(order_ts, ['%Y-%m-%d %H:%M', '%m/%d/%Y %H:%M', '%d %b %Y %H:%M']) AS order_ts,
       TRIM(channel) AS channel,
       TRIM(fulfilment) AS fulfilment,
       TRIM(zone) AS zone,
       CASE
           WHEN UPPER(TRIM(promo_code)) IN ('', 'NULL') THEN NULL
           ELSE TRIM(promo_code)
       END AS promo_code,
       CAST(discount_amount AS DECIMAL(10, 2)) AS discount_amount,
       CAST(REPLACE(delivery_fee, '$', '') AS DECIMAL(10, 2)) AS delivery_fee,
       CASE
           WHEN LOWER(TRIM(status)) IN ('complete', 'completed') THEN 'completed'
           WHEN LOWER(TRIM(status)) = 'cancelled' THEN 'cancelled'
           WHEN LOWER(TRIM(status)) = 'refunded' THEN 'refunded'
       END AS status,
       try_strptime(promised_at, ['%Y-%m-%d %H:%M', '%m/%d/%Y %H:%M', '%d %b %Y %H:%M']) AS promised_at,
       try_strptime(delivered_at, ['%Y-%m-%d %H:%M', '%m/%d/%Y %H:%M', '%d %b %Y %H:%M']) AS delivered_at
FROM raw_clean;

SELECT COUNT(*) AS clean_orders_rows,
       COUNT(*) FILTER (WHERE order_ts IS NULL) AS null_order_ts
FROM clean_orders;

WITH expected AS (
    SELECT status,
           COUNT(*) AS order_count,
           ROUND(SUM(delivery_fee), 2) AS fee_sum
    FROM read_csv_auto('../Assignment 04/orders.csv')
    GROUP BY status
), actual AS (
    SELECT status,
           COUNT(*) AS order_count,
           ROUND(SUM(delivery_fee), 2) AS fee_sum
    FROM clean_orders
    GROUP BY status
)
SELECT COALESCE(e.status, a.status) AS status,
       e.order_count AS expected_count,
       a.order_count AS actual_count,
       e.fee_sum AS expected_fee_sum,
       a.fee_sum AS actual_fee_sum
FROM expected e
FULL OUTER JOIN actual a USING (status)
ORDER BY status;

WITH expected AS (
    SELECT status,
           COUNT(*) AS order_count,
           ROUND(SUM(delivery_fee), 2) AS fee_sum
    FROM read_csv_auto('../Assignment 04/orders.csv')
    GROUP BY status
), actual AS (
    SELECT status,
           COUNT(*) AS order_count,
           ROUND(SUM(delivery_fee), 2) AS fee_sum
    FROM clean_orders
    GROUP BY status
)
SELECT (SELECT COUNT(*) FROM clean_orders)
       = (SELECT COUNT(*) FROM read_csv_auto('../Assignment 04/orders.csv')) AS row_count_matches,
       NOT EXISTS (
           (SELECT * FROM expected EXCEPT SELECT * FROM actual)
           UNION ALL
           (SELECT * FROM actual EXCEPT SELECT * FROM expected)
       ) AS status_and_fee_match;

SELECT COUNT(*) AS completed_with_blank_delivered_at
FROM clean_orders
WHERE status = 'completed'
  AND delivered_at IS NULL;
