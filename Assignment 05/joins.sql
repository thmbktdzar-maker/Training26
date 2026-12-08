WITH line AS (
    SELECT oi.order_id,
           oi.product_id,
           oi.qty,
           oi.unit_price,
           o.discount_amount,
           oi.qty * oi.unit_price AS line_revenue,
           SUM(oi.qty * oi.unit_price) OVER (PARTITION BY oi.order_id) AS order_subtotal
    FROM read_csv_auto('../Assignment 04/order_items.csv') oi
    JOIN read_csv_auto('../Assignment 04/orders.csv') o USING (order_id)
    WHERE o.status = 'completed'
)
SELECT p.category,
       ROUND(SUM(line_revenue - discount_amount * line_revenue / NULLIF(order_subtotal, 0)), 2) AS net_sales,
       SUM(qty) AS units_sold
FROM line
JOIN read_csv_auto('../Assignment 02/products.csv') p USING (product_id)
GROUP BY p.category
ORDER BY net_sales DESC;

SELECT COUNT(*) AS completed_orders,
       COUNT(r.review_id) AS reviewed_orders,
       COUNT(*) - COUNT(r.review_id) AS unreviewed_orders,
       ROUND(100.0 * COUNT(r.review_id) / COUNT(*), 2) AS reviewed_pct
FROM read_csv_auto('../Assignment 04/orders.csv') o
LEFT JOIN read_csv_auto('../Assignment 02/reviews.csv') r
       ON r.order_id = o.order_id
WHERE o.status = 'completed';

WITH line AS (
    SELECT oi.order_id,
           oi.product_id,
           oi.qty,
           o.discount_amount,
           oi.qty * oi.unit_price AS line_revenue,
           SUM(oi.qty * oi.unit_price) OVER (PARTITION BY oi.order_id) AS order_subtotal
    FROM read_csv_auto('../Assignment 04/order_items.csv') oi
    JOIN read_csv_auto('../Assignment 04/orders.csv') o USING (order_id)
    WHERE o.status = 'completed'
), category_margin AS (
    SELECT p.category,
           SUM(line_revenue - discount_amount * line_revenue / NULLIF(order_subtotal, 0)) AS net_sales,
           SUM(qty * p.unit_cost) AS cogs
    FROM line
    JOIN read_csv_auto('../Assignment 02/products.csv') p USING (product_id)
    GROUP BY p.category
)
SELECT category,
       ROUND(net_sales, 2) AS net_sales,
       ROUND(cogs, 2) AS cogs,
       ROUND(100.0 * (net_sales - cogs) / net_sales, 2) AS gross_margin_pct,
       RANK() OVER (ORDER BY (net_sales - cogs) / net_sales DESC) AS margin_rank
FROM category_margin
ORDER BY gross_margin_pct DESC;
