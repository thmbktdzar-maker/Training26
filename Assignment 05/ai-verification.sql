
-- AI prompt-to-SQL verification queries.
-- Run from Assignment 06 with: duckdb -no-agent -f ai-verification.sql
--
-- Definitions used for verification:
--   1. Revenue and margin use completed orders only.
--   2. Order-level discount is allocated pro-rata across item lines.
--   3. Late means delivered_at > promised_at + 30 minutes.
--   4. Historical revenue uses order_items.unit_price, never products.list_price.

-- =====================================================================
-- Q1 AI output: gross margin % by category
-- Verdict: ACCEPTED
-- =====================================================================
WITH line AS (
    SELECT oi.order_id,
           oi.product_id,
           oi.qty,
           oi.unit_price,
           p.category,
           p.unit_cost,
           oi.qty * oi.unit_price AS line_revenue,
           SUM(oi.qty * oi.unit_price) OVER (PARTITION BY oi.order_id) AS order_subtotal,
           o.discount_amount
    FROM read_csv_auto('../Assignment 04/order_items.csv') oi
    JOIN read_csv_auto('../Assignment 04/orders.csv') o ON o.order_id = oi.order_id
    JOIN read_csv_auto('../Assignment 02/products.csv') p ON p.product_id = oi.product_id
    WHERE o.status = 'completed'
), cat AS (
    SELECT category,
           SUM(line_revenue - discount_amount * line_revenue / NULLIF(order_subtotal, 0)) AS net_revenue,
           SUM(qty * unit_cost) AS cost
    FROM line
    GROUP BY category
)
SELECT category,
       ROUND(net_revenue, 2) AS net_revenue,
       ROUND(cost, 2) AS cost,
       ROUND(100.0 * (net_revenue - cost) / net_revenue, 2) AS gross_margin_pct
FROM cat
ORDER BY category;

-- =====================================================================
-- Q1 own answer: pre-aggregate order subtotal, then allocate discount
-- Used only to compare with the AI output above.
-- =====================================================================
WITH order_totals AS (
    SELECT order_id,
           SUM(qty * unit_price) AS order_subtotal
    FROM read_csv_auto('../Assignment 04/order_items.csv')
    GROUP BY order_id
), line AS (
    SELECT oi.product_id,
           oi.qty,
           oi.unit_price,
           p.category,
           p.unit_cost,
           o.discount_amount,
           ot.order_subtotal,
           oi.qty * oi.unit_price AS line_revenue
    FROM read_csv_auto('../Assignment 04/order_items.csv') oi
    JOIN read_csv_auto('../Assignment 04/orders.csv') o ON o.order_id = oi.order_id
    JOIN read_csv_auto('../Assignment 02/products.csv') p ON p.product_id = oi.product_id
    JOIN order_totals ot ON ot.order_id = oi.order_id
    WHERE o.status = 'completed'
), cat AS (
    SELECT category,
           SUM(line_revenue - discount_amount * line_revenue / NULLIF(order_subtotal, 0)) AS net_revenue,
           SUM(qty * unit_cost) AS cost
    FROM line
    GROUP BY category
)
SELECT category,
       ROUND(net_revenue, 2) AS net_revenue,
       ROUND(cost, 2) AS cost,
       ROUND(100.0 * (net_revenue - cost) / net_revenue, 2) AS gross_margin_pct
FROM cat
ORDER BY category;

-- =====================================================================
-- Q2 AI output: late-delivery rate by zone by month
-- Verdict: FIXED
-- Bugs: no fulfilment = 'delivery' filter; 0-minute tolerance instead of 30.
-- =====================================================================
SELECT zone,
       strftime(date_trunc('month', order_ts), '%Y-%m') AS month,
       COUNT(*) FILTER (WHERE delivered_at > promised_at) AS late_orders,
       COUNT(*) AS orders,
       ROUND(100.0 * COUNT(*) FILTER (WHERE delivered_at > promised_at) / COUNT(*), 2) AS late_rate_pct
FROM read_csv_auto('../Assignment 04/orders.csv')
WHERE status = 'completed'
GROUP BY zone, date_trunc('month', order_ts)
ORDER BY zone, month;

-- =====================================================================
-- Q2 bug isolation A: 0-minute tolerance but delivery only
-- =====================================================================
SELECT '0-min + delivery only' AS variant,
       COUNT(*) FILTER (WHERE delivered_at > promised_at) AS late_orders,
       COUNT(*) AS orders,
       ROUND(100.0 * COUNT(*) FILTER (WHERE delivered_at > promised_at) / COUNT(*), 2) AS late_rate_pct
FROM read_csv_auto('../Assignment 04/orders.csv')
WHERE status = 'completed'
  AND fulfilment = 'delivery'
  AND delivered_at IS NOT NULL;

-- =====================================================================
-- Q2 bug isolation B: 30-minute tolerance but all fulfilment types
-- =====================================================================
SELECT '30-min + all fulfilment' AS variant,
       COUNT(*) FILTER (WHERE delivered_at > promised_at + INTERVAL 30 MINUTE) AS late_orders,
       COUNT(*) AS orders,
       ROUND(100.0 * COUNT(*) FILTER (WHERE delivered_at > promised_at + INTERVAL 30 MINUTE) / COUNT(*), 2) AS late_rate_pct
FROM read_csv_auto('../Assignment 04/orders.csv')
WHERE status = 'completed';

-- =====================================================================
-- Q2 corrected: completed delivery only, 30-minute tolerance
-- =====================================================================
SELECT zone,
       strftime(date_trunc('month', order_ts), '%Y-%m') AS month,
       COUNT(*) FILTER (WHERE delivered_at > promised_at + INTERVAL 30 MINUTE) AS late_orders,
       COUNT(*) AS delivery_orders,
       ROUND(100.0 * COUNT(*) FILTER (WHERE delivered_at > promised_at + INTERVAL 30 MINUTE) / COUNT(*), 2) AS late_rate_pct
FROM read_csv_auto('../Assignment 04/orders.csv')
WHERE status = 'completed'
  AND fulfilment = 'delivery'
  AND delivered_at IS NOT NULL
GROUP BY zone, date_trunc('month', order_ts)
ORDER BY zone, month;

-- =====================================================================
-- Q3 AI output: top product per category
-- Verdict: REJECTED
-- Bugs: no completed filter; uses list_price; ignores order discount;
--       uses ROW_NUMBER instead of RANK.
-- =====================================================================
SELECT category,
       product_name,
       revenue
FROM (
    SELECT p.category,
           p.product_name,
           SUM(oi.qty * p.list_price) AS revenue,
           ROW_NUMBER() OVER (
               PARTITION BY p.category
               ORDER BY SUM(oi.qty * p.list_price) DESC
           ) AS rn
    FROM read_csv_auto('../Assignment 04/order_items.csv') oi
    JOIN read_csv_auto('../Assignment 02/products.csv') p ON p.product_id = oi.product_id
    GROUP BY p.category, p.product_name
) t
WHERE rn = 1
ORDER BY category;

-- =====================================================================
-- Q3 bug isolation A: completed filter but list_price and no discount
-- =====================================================================
SELECT 'list_price + completed' AS variant,
       category,
       product_name,
       ROUND(revenue, 2) AS revenue
FROM (
    SELECT p.category,
           p.product_name,
           SUM(oi.qty * p.list_price) AS revenue,
           ROW_NUMBER() OVER (
               PARTITION BY p.category
               ORDER BY SUM(oi.qty * p.list_price) DESC
           ) AS rn
    FROM read_csv_auto('../Assignment 04/order_items.csv') oi
    JOIN read_csv_auto('../Assignment 04/orders.csv') o ON o.order_id = oi.order_id
    JOIN read_csv_auto('../Assignment 02/products.csv') p ON p.product_id = oi.product_id
    WHERE o.status = 'completed'
    GROUP BY p.category, p.product_name
) t
WHERE rn = 1
ORDER BY category;

-- =====================================================================
-- Q3 bug isolation B: unit_price but no completed filter
-- =====================================================================
SELECT 'unit_price + all statuses' AS variant,
       category,
       product_name,
       ROUND(revenue, 2) AS revenue
FROM (
    SELECT p.category,
           p.product_name,
           SUM(oi.qty * oi.unit_price) AS revenue,
           ROW_NUMBER() OVER (
               PARTITION BY p.category
               ORDER BY SUM(oi.qty * oi.unit_price) DESC
           ) AS rn
    FROM read_csv_auto('../Assignment 04/order_items.csv') oi
    JOIN read_csv_auto('../Assignment 02/products.csv') p ON p.product_id = oi.product_id
    GROUP BY p.category, p.product_name
) t
WHERE rn = 1
ORDER BY category;

-- =====================================================================
-- Q3 corrected: completed, unit_price, pro-rata discount, RANK
-- =====================================================================
WITH line AS (
    SELECT oi.order_id,
           oi.product_id,
           oi.qty,
           oi.unit_price,
           o.discount_amount,
           oi.qty * oi.unit_price AS line_revenue,
           SUM(oi.qty * oi.unit_price) OVER (PARTITION BY oi.order_id) AS order_subtotal
    FROM read_csv_auto('../Assignment 04/order_items.csv') oi
    JOIN read_csv_auto('../Assignment 04/orders.csv') o ON o.order_id = oi.order_id
    WHERE o.status = 'completed'
), product_revenue AS (
    SELECT p.category,
           p.product_id,
           p.product_name,
           ROUND(
               SUM(line_revenue - discount_amount * line_revenue / NULLIF(order_subtotal, 0)),
               2
           ) AS revenue
    FROM line
    JOIN read_csv_auto('../Assignment 02/products.csv') p ON p.product_id = line.product_id
    GROUP BY p.category, p.product_id, p.product_name
), ranked AS (
    SELECT *,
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
