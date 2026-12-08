SELECT zone,
       COUNT(*) AS completed_delivery_orders
FROM read_csv_auto('../Assignment 04/orders.csv')
WHERE status = 'completed'
  AND fulfilment = 'delivery'
GROUP BY zone
HAVING COUNT(*) > 1100
ORDER BY completed_delivery_orders DESC;

SELECT p.product_id,
       p.product_name,
       COUNT(*) AS order_lines
FROM read_csv_auto('../Assignment 04/order_items.csv') oi
JOIN read_csv_auto('../Assignment 04/orders.csv') o USING (order_id)
JOIN read_csv_auto('../Assignment 02/products.csv') p USING (product_id)
WHERE o.status = 'completed'
GROUP BY p.product_id, p.product_name
HAVING COUNT(*) >= 500
ORDER BY order_lines DESC;

SELECT strftime('%w', order_ts) AS weekday_num,
       strftime('%A', order_ts) AS weekday,
       COUNT(*) AS orders
FROM read_csv_auto('../Assignment 04/orders.csv')
GROUP BY weekday_num, weekday
ORDER BY orders DESC;
