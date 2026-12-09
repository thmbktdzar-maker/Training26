-- Price trap: transaction price (order_items.unit_price) vs current catalogue price (products.list_price)
-- Rule: use order_items.unit_price for historical revenue; list_price is current/reference pricing only.

WITH base AS (
    SELECT oi.order_id,
           oi.product_id,
           oi.qty,
           oi.unit_price,
           p.list_price,
           o.status,
           o.order_ts
    FROM read_csv_auto('../Assignment 04/order_items.csv') oi
    JOIN read_csv_auto('../Assignment 04/orders.csv') o USING (order_id)
    JOIN read_csv_auto('../Assignment 02/products.csv') p USING (product_id)
    WHERE year(o.order_ts) = 2025
)
SELECT 'completed 2025' AS scope,
       ROUND(SUM(qty * unit_price), 2) AS revenue_at_unit_price,
       ROUND(SUM(qty * list_price), 2) AS revenue_at_list_price,
       ROUND(SUM(qty * list_price) - SUM(qty * unit_price), 2) AS gap,
       ROUND(100.0 * (SUM(qty * list_price) - SUM(qty * unit_price))
             / SUM(qty * unit_price), 2) AS gap_pct
FROM base
WHERE status = 'completed'
UNION ALL
SELECT 'all orders 2025',
       ROUND(SUM(qty * unit_price), 2),
       ROUND(SUM(qty * list_price), 2),
       ROUND(SUM(qty * list_price) - SUM(qty * unit_price), 2),
       ROUND(100.0 * (SUM(qty * list_price) - SUM(qty * unit_price))
             / SUM(qty * unit_price), 2)
FROM base;

WITH base AS (
    SELECT oi.qty,
           oi.unit_price,
           p.list_price,
           o.status,
           year(o.order_ts) AS year
    FROM read_csv_auto('../Assignment 04/order_items.csv') oi
    JOIN read_csv_auto('../Assignment 04/orders.csv') o USING (order_id)
    JOIN read_csv_auto('../Assignment 02/products.csv') p USING (product_id)
)
SELECT year,
       ROUND(SUM(qty * unit_price), 2) AS revenue_at_unit_price,
       ROUND(SUM(qty * list_price), 2) AS revenue_at_list_price,
       ROUND(SUM(qty * list_price) - SUM(qty * unit_price), 2) AS gap,
       ROUND(100.0 * (SUM(qty * list_price) - SUM(qty * unit_price))
             / SUM(qty * unit_price), 2) AS gap_pct
FROM base
WHERE status = 'completed'
GROUP BY year
ORDER BY year;

WITH prices AS (
    SELECT oi.product_id,
           oi.unit_price
    FROM read_csv_auto('../Assignment 04/order_items.csv') oi
    JOIN read_csv_auto('../Assignment 04/orders.csv') o USING (order_id)
    WHERE year(o.order_ts) = 2025
)
SELECT p.product_id,
       p.product_name,
       MIN(pr.unit_price) AS unit_price_2025,
       p.list_price,
       ROUND(p.list_price / MIN(pr.unit_price) - 1, 4) AS list_vs_2025_rise
FROM prices pr
JOIN read_csv_auto('../Assignment 02/products.csv') p USING (product_id)
GROUP BY p.product_id, p.product_name, p.list_price
ORDER BY p.product_id;
