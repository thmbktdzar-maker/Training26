CREATE OR REPLACE TEMP VIEW order_totals AS
SELECT o.order_id,
       date_trunc('month', o.order_ts) AS month,
       SUM(oi.qty * oi.unit_price) - o.discount_amount AS net_sales
FROM read_csv_auto('../Assignment 04/orders.csv') o
JOIN read_csv_auto('../Assignment 04/order_items.csv') oi USING (order_id)
WHERE o.status = 'completed'
GROUP BY o.order_id, date_trunc('month', o.order_ts), o.discount_amount;

CREATE OR REPLACE TEMP VIEW monthly_net_sales AS
SELECT month,
       SUM(net_sales) AS net_sales
FROM order_totals
GROUP BY month;

WITH growth AS (
    SELECT month,
           net_sales,
           LAG(net_sales) OVER (ORDER BY month) AS prev_net_sales,
           ROUND(
               100.0 * (net_sales - LAG(net_sales) OVER (ORDER BY month))
               / LAG(net_sales) OVER (ORDER BY month),
               2
           ) AS mom_pct
    FROM monthly_net_sales
)
SELECT strftime(month, '%Y-%m') AS month,
       ROUND(net_sales, 2) AS net_sales,
       ROUND(prev_net_sales, 2) AS prev_net_sales,
       mom_pct
FROM growth
ORDER BY month;

WITH growth AS (
    SELECT month,
           net_sales,
           LAG(net_sales) OVER (ORDER BY month) AS prev_net_sales,
           ROUND(
               100.0 * (net_sales - LAG(net_sales) OVER (ORDER BY month))
               / LAG(net_sales) OVER (ORDER BY month),
               2
           ) AS mom_pct
    FROM monthly_net_sales
)
SELECT strftime(month, '%Y-%m') AS month,
       ROUND(net_sales, 2) AS net_sales,
       ROUND(prev_net_sales, 2) AS prev_net_sales,
       mom_pct
FROM growth
ORDER BY mom_pct DESC NULLS LAST
LIMIT 3;

SELECT year(month) AS year,
       strftime(month, '%Y-%m') AS month,
       ROUND(net_sales, 2) AS net_sales,
       ROUND(SUM(net_sales) OVER (PARTITION BY year(month) ORDER BY month), 2) AS cumulative_net_sales
FROM monthly_net_sales
ORDER BY month;

CREATE OR REPLACE TEMP VIEW product_revenue AS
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
       p.product_id,
       p.product_name,
       ROUND(
           SUM(line_revenue - discount_amount * line_revenue / NULLIF(order_subtotal, 0)),
           2
       ) AS revenue
FROM line
JOIN read_csv_auto('../Assignment 02/products.csv') p USING (product_id)
GROUP BY p.category, p.product_id, p.product_name;

WITH ranked AS (
    SELECT category,
           product_id,
           product_name,
           revenue,
           RANK() OVER (PARTITION BY category ORDER BY revenue DESC) AS rnk,
           COUNT(*) OVER (PARTITION BY category, revenue) AS ties_at_this_revenue
    FROM product_revenue
)
SELECT category,
       product_id,
       product_name,
       revenue,
       rnk,
       ties_at_this_revenue
FROM ranked
WHERE rnk = 1
ORDER BY category;

WITH ranked AS (
    SELECT category,
           product_id,
           product_name,
           revenue,
           RANK() OVER (PARTITION BY category ORDER BY revenue DESC) AS rnk,
           COUNT(*) OVER (PARTITION BY category, revenue) AS ties_at_this_revenue
    FROM product_revenue
)
SELECT category,
       rnk,
       product_id,
       product_name,
       revenue,
       ties_at_this_revenue
FROM ranked
WHERE rnk <= 3
ORDER BY category, rnk, revenue DESC, product_id;

WITH monthly_channel AS (
    SELECT date_trunc('month', order_ts) AS month,
           channel,
           COUNT(*) AS completed_orders,
           ROUND(
               COUNT(*) * 1.0 / SUM(COUNT(*)) OVER (PARTITION BY date_trunc('month', order_ts)),
               4
           ) AS share_of_month
    FROM read_csv_auto('../Assignment 04/orders.csv')
    WHERE status = 'completed'
    GROUP BY date_trunc('month', order_ts), channel
)
SELECT strftime(month, '%Y-%m') AS month,
       channel,
       completed_orders,
       share_of_month
FROM monthly_channel
ORDER BY month, channel;

WITH monthly_channel AS (
    SELECT date_trunc('month', order_ts) AS month,
           channel,
           COUNT(*) AS completed_orders
    FROM read_csv_auto('../Assignment 04/orders.csv')
    WHERE status = 'completed'
    GROUP BY date_trunc('month', order_ts), channel
), pivoted AS (
    SELECT month,
           SUM(completed_orders) FILTER (WHERE channel = 'app') AS app_orders,
           SUM(completed_orders) FILTER (WHERE channel = 'web') AS web_orders,
           SUM(completed_orders) FILTER (WHERE channel = 'phone') AS phone_orders,
           SUM(completed_orders) AS total_orders
    FROM monthly_channel
    GROUP BY month
)
SELECT strftime(month, '%Y-%m') AS month,
       app_orders,
       web_orders,
       phone_orders,
       total_orders
FROM pivoted
WHERE app_orders > web_orders
ORDER BY month
LIMIT 1;
