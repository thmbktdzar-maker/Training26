WITH order_totals AS (
    SELECT o.order_id,
           date_trunc('month', o.order_ts) AS month,
           SUM(oi.qty * oi.unit_price) - o.discount_amount AS net_sales
    FROM read_csv_auto('../Assignment 04/orders.csv') o
    JOIN read_csv_auto('../Assignment 04/order_items.csv') oi USING (order_id)
    WHERE o.status = 'completed'
    GROUP BY o.order_id, date_trunc('month', o.order_ts), o.discount_amount
), correct_monthly AS (
    SELECT month,
           SUM(net_sales) AS net_sales
    FROM order_totals
    GROUP BY month
)
SELECT strftime(month, '%Y-%m') AS month,
       ROUND(net_sales, 2) AS net_sales
FROM correct_monthly
ORDER BY month;

WITH wrong_monthly AS (
    SELECT date_trunc('month', o.order_ts) AS month,
           SUM(oi.qty * oi.unit_price) - SUM(o.discount_amount) AS net_sales
    FROM read_csv_auto('../Assignment 04/orders.csv') o
    JOIN read_csv_auto('../Assignment 04/order_items.csv') oi USING (order_id)
    WHERE o.status = 'completed'
    GROUP BY date_trunc('month', o.order_ts)
)
SELECT strftime(month, '%Y-%m') AS month,
       ROUND(net_sales, 2) AS net_sales
FROM wrong_monthly
ORDER BY month;

WITH order_totals AS (
    SELECT o.order_id,
           date_trunc('month', o.order_ts) AS month,
           SUM(oi.qty * oi.unit_price) - o.discount_amount AS net_sales
    FROM read_csv_auto('../Assignment 04/orders.csv') o
    JOIN read_csv_auto('../Assignment 04/order_items.csv') oi USING (order_id)
    WHERE o.status = 'completed'
    GROUP BY o.order_id, date_trunc('month', o.order_ts), o.discount_amount
), correct_monthly AS (
    SELECT month, SUM(net_sales) AS net_sales
    FROM order_totals
    GROUP BY month
), wrong_monthly AS (
    SELECT date_trunc('month', o.order_ts) AS month,
           SUM(oi.qty * oi.unit_price) - SUM(o.discount_amount) AS net_sales
    FROM read_csv_auto('../Assignment 04/orders.csv') o
    JOIN read_csv_auto('../Assignment 04/order_items.csv') oi USING (order_id)
    WHERE o.status = 'completed'
    GROUP BY date_trunc('month', o.order_ts)
)
SELECT strftime(c.month, '%Y-%m') AS month,
       ROUND(c.net_sales, 2) AS correct_net_sales,
       ROUND(w.net_sales, 2) AS wrong_net_sales,
       ROUND(c.net_sales - w.net_sales, 2) AS difference
FROM correct_monthly c
JOIN wrong_monthly w USING (month)
ORDER BY c.month;

WITH order_totals AS (
    SELECT o.order_id,
           SUM(oi.qty * oi.unit_price) - o.discount_amount AS net_sales
    FROM read_csv_auto('../Assignment 04/orders.csv') o
    JOIN read_csv_auto('../Assignment 04/order_items.csv') oi USING (order_id)
    WHERE o.status = 'completed'
    GROUP BY o.order_id, o.discount_amount
), wrong_total AS (
    SELECT SUM(oi.qty * oi.unit_price) - SUM(o.discount_amount) AS net_sales
    FROM read_csv_auto('../Assignment 04/orders.csv') o
    JOIN read_csv_auto('../Assignment 04/order_items.csv') oi USING (order_id)
    WHERE o.status = 'completed'
)
SELECT 'TOTAL' AS month,
       ROUND((SELECT SUM(net_sales) FROM order_totals), 2) AS correct_net_sales,
       ROUND((SELECT net_sales FROM wrong_total), 2) AS wrong_net_sales,
       ROUND((SELECT SUM(net_sales) FROM order_totals) - (SELECT net_sales FROM wrong_total), 2) AS difference;

WITH line_counts AS (
    SELECT o.order_id,
           o.promo_code,
           o.discount_amount,
           COUNT(*) AS line_count,
           SUM(oi.qty * oi.unit_price) AS item_revenue
    FROM read_csv_auto('../Assignment 04/orders.csv') o
    JOIN read_csv_auto('../Assignment 04/order_items.csv') oi USING (order_id)
    WHERE o.status = 'completed'
      AND o.discount_amount > 0
    GROUP BY o.order_id, o.promo_code, o.discount_amount
)
SELECT order_id,
       promo_code,
       discount_amount,
       line_count,
       ROUND(item_revenue, 2) AS item_revenue,
       ROUND(item_revenue - discount_amount, 2) AS correct_net,
       ROUND(item_revenue - line_count * discount_amount, 2) AS wrong_net,
       ROUND((line_count - 1) * discount_amount, 2) AS over_subtracted
FROM line_counts
WHERE line_count > 1
ORDER BY over_subtracted DESC
LIMIT 5;
