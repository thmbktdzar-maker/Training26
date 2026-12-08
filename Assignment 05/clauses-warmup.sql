SELECT *
FROM read_csv_auto('../Assignment 04/orders.csv')
WHERE status = 'completed'
ORDER BY order_ts DESC
LIMIT 10;

WITH order_value AS (
    SELECT order_id, SUM(qty * unit_price) AS order_value
    FROM read_csv_auto('../Assignment 04/order_items.csv')
    GROUP BY order_id
)
SELECT o.order_id,
       o.customer_id,
       o.order_ts,
       o.status,
       o.promo_code,
       ROUND(COALESCE(v.order_value, 0), 2) AS order_value
FROM read_csv_auto('../Assignment 04/orders.csv') o
LEFT JOIN order_value v USING (order_id)
WHERE o.zone = 'East'
  AND o.order_ts >= TIMESTAMP '2025-12-01 00:00:00'
  AND o.order_ts < TIMESTAMP '2026-01-01 00:00:00'
ORDER BY order_value DESC;

SELECT promo_code, COUNT(*) AS uses
FROM read_csv_auto('../Assignment 04/orders.csv')
WHERE promo_code IS NOT NULL
GROUP BY promo_code
ORDER BY uses DESC;

SELECT product_id,
       product_name,
       list_price,
       unit_cost,
       ROUND(unit_cost / list_price, 3) AS cost_to_price_ratio
FROM read_csv_auto('../Assignment 02/products.csv')
WHERE unit_cost > 0.40 * list_price
ORDER BY cost_to_price_ratio DESC;
