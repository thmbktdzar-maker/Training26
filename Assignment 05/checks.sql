-- Sanity checks: every query below should return 0 rows.
-- Run from Assignment 06 with: duckdb -no-agent -f checks.sql

-- 1. Completed delivery orders delivered before they were ordered.
SELECT 'check 1: delivered_at before order_ts' AS check_name,
       order_id,
       order_ts,
       promised_at,
       delivered_at
FROM read_csv_auto('../Assignment 04/orders.csv')
WHERE status = 'completed'
  AND fulfilment = 'delivery'
  AND delivered_at IS NOT NULL
  AND delivered_at < order_ts;

-- 2. Completed delivery orders with no delivery timestamp.
SELECT 'check 2: completed delivery missing delivered_at' AS check_name,
       order_id,
       order_ts,
       promised_at
FROM read_csv_auto('../Assignment 04/orders.csv')
WHERE status = 'completed'
  AND fulfilment = 'delivery'
  AND delivered_at IS NULL;

-- 3. Order items with non-positive quantity.
SELECT 'check 3: qty <= 0' AS check_name,
       order_item_id,
       order_id,
       product_id,
       qty
FROM read_csv_auto('../Assignment 04/order_items.csv')
WHERE qty <= 0;

-- 4. Orders with no order items.
SELECT 'check 4: order has no items' AS check_name,
       o.order_id,
       o.status,
       o.order_ts
FROM read_csv_auto('../Assignment 04/orders.csv') o
WHERE NOT EXISTS (
    SELECT 1
    FROM read_csv_auto('../Assignment 04/order_items.csv') oi
    WHERE oi.order_id = o.order_id
);

-- 5. Order items pointing to a missing order or product.
SELECT 'check 5: orphan order_item' AS check_name,
       oi.order_item_id,
       oi.order_id,
       oi.product_id
FROM read_csv_auto('../Assignment 04/order_items.csv') oi
LEFT JOIN read_csv_auto('../Assignment 04/orders.csv') o
       ON o.order_id = oi.order_id
LEFT JOIN read_csv_auto('../Assignment 02/products.csv') p
       ON p.product_id = oi.product_id
WHERE o.order_id IS NULL
   OR p.product_id IS NULL;

-- 6. Duplicate product lines within an order.
SELECT 'check 6: duplicate order/product line' AS check_name,
       order_id,
       product_id,
       COUNT(*) AS line_count
FROM read_csv_auto('../Assignment 04/order_items.csv')
GROUP BY order_id, product_id
HAVING COUNT(*) > 1;

-- 7. Monthly net sales: order-level CTE vs window-function aggregation.
WITH order_totals AS (
    SELECT o.order_id,
           date_trunc('month', o.order_ts) AS month,
           SUM(oi.qty * oi.unit_price) - o.discount_amount AS net_sales
    FROM read_csv_auto('../Assignment 04/orders.csv') o
    JOIN read_csv_auto('../Assignment 04/order_items.csv') oi USING (order_id)
    WHERE o.status = 'completed'
    GROUP BY o.order_id, date_trunc('month', o.order_ts), o.discount_amount
), cte_monthly AS (
    SELECT month,
           SUM(net_sales) AS net_sales
    FROM order_totals
    GROUP BY month
), window_monthly AS (
    SELECT DISTINCT month,
           SUM(net_sales) OVER (PARTITION BY month) AS net_sales
    FROM order_totals
)
SELECT 'check 7: monthly net sales mismatch' AS check_name,
       COALESCE(c.month, w.month) AS month,
       c.net_sales AS cte_net_sales,
       w.net_sales AS window_net_sales,
       ABS(COALESCE(c.net_sales, 0) - COALESCE(w.net_sales, 0)) AS difference
FROM cte_monthly c
FULL OUTER JOIN window_monthly w ON c.month = w.month
WHERE ABS(COALESCE(c.net_sales, 0) - COALESCE(w.net_sales, 0)) > 0.01
   OR c.month IS NULL
   OR w.month IS NULL;

-- 8. Channel shares per month must sum to 1.
WITH monthly_channel AS (
    SELECT date_trunc('month', order_ts) AS month,
           channel,
           COUNT(*) AS completed_orders
    FROM read_csv_auto('../Assignment 04/orders.csv')
    WHERE status = 'completed'
    GROUP BY date_trunc('month', order_ts), channel
), shares AS (
    SELECT month,
           channel,
           completed_orders * 1.0 / SUM(completed_orders) OVER (PARTITION BY month) AS share
    FROM monthly_channel
)
SELECT 'check 8: channel shares do not sum to 1' AS check_name,
       month,
       SUM(share) AS total_share
FROM shares
GROUP BY month
HAVING ABS(SUM(share) - 1.0) > 1e-9;
