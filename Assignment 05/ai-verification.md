# AI prompt-to-SQL verification

## Prompt sent to the AI

Schema:

```sql
CREATE TABLE customers (
  customer_id INTEGER PRIMARY KEY,
  first_name TEXT NOT NULL,
  last_name TEXT NOT NULL,
  email TEXT NOT NULL UNIQUE,
  phone TEXT NOT NULL,
  zone TEXT NOT NULL,
  signup_date DATE NOT NULL,
  acquisition_channel TEXT NOT NULL
);

CREATE TABLE products (
  product_id INTEGER PRIMARY KEY,
  product_name TEXT NOT NULL,
  category TEXT NOT NULL,
  list_price DECIMAL(10,2) NOT NULL,
  unit_cost DECIMAL(10,2) NOT NULL,
  CONSTRAINT products_list_price_nonnegative CHECK (list_price >= 0),
  CONSTRAINT products_unit_cost_nonnegative CHECK (unit_cost >= 0)
);

CREATE TABLE orders (
  order_id INTEGER PRIMARY KEY,
  customer_id INTEGER NOT NULL,
  order_ts TIMESTAMP NOT NULL,
  channel TEXT NOT NULL,
  fulfilment TEXT NOT NULL,
  zone TEXT NOT NULL,
  promo_code TEXT,
  discount_amount DECIMAL(10,2) NOT NULL DEFAULT 0,
  delivery_fee DECIMAL(10,2) NOT NULL DEFAULT 0,
  status TEXT NOT NULL,
  promised_at TIMESTAMP NOT NULL,
  delivered_at TIMESTAMP,
  CONSTRAINT fk_orders_customer FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
  CONSTRAINT orders_channel_valid CHECK (channel IN ('web', 'phone', 'app')),
  CONSTRAINT orders_fulfilment_valid CHECK (fulfilment IN ('delivery', 'pickup')),
  CONSTRAINT orders_status_valid CHECK (status IN ('completed', 'cancelled', 'refunded')),
  CONSTRAINT orders_discount_nonnegative CHECK (discount_amount >= 0),
  CONSTRAINT orders_delivery_fee_nonnegative CHECK (delivery_fee >= 0)
);

CREATE TABLE order_items (
  order_item_id INTEGER PRIMARY KEY,
  order_id INTEGER NOT NULL,
  product_id INTEGER NOT NULL,
  qty INTEGER NOT NULL,
  unit_price DECIMAL(10,2) NOT NULL,
  CONSTRAINT fk_item_order FOREIGN KEY (order_id) REFERENCES orders(order_id),
  CONSTRAINT fk_item_product FOREIGN KEY (product_id) REFERENCES products(product_id),
  CONSTRAINT uq_item_order_product UNIQUE (order_id, product_id),
  CONSTRAINT qty_positive CHECK (qty > 0),
  CONSTRAINT item_unit_price_nonnegative CHECK (unit_price >= 0)
);
```

Questions:

1. What is gross margin % by category?
2. What is the late-delivery rate by zone by month?
3. What is the top product per category by revenue?

The prompt contained no metric definitions. The generated queries were checked against the brief's rules.

## Verification definitions

- Revenue and margin use **completed orders only**.
- Order-level `discount_amount` is allocated **pro-rata across item lines**; it must not be repeated per line.
- Late means `delivered_at > promised_at + INTERVAL 30 MINUTE`.
- Historical revenue uses **`order_items.unit_price`**, never `products.list_price`.
- Month means the **order month** (`date_trunc('month', order_ts)`), not the delivery month.

Runnable queries: `Assignment 06/ai-verification.sql`.

## 1. Gross margin % by category - ACCEPTED

AI output:

```sql
WITH line AS (
    SELECT oi.order_id, oi.product_id, oi.qty, oi.unit_price,
           p.category, p.unit_cost,
           oi.qty * oi.unit_price AS line_revenue,
           SUM(oi.qty * oi.unit_price) OVER (PARTITION BY oi.order_id) AS order_subtotal,
           o.discount_amount
    FROM order_items oi
    JOIN orders o ON o.order_id = oi.order_id
    JOIN products p ON p.product_id = oi.product_id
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
```

Result:

| category | net_revenue | cost | gross_margin_pct |
|---|---:|---:|---:|
| Add-ons | 19,305.17 | 5,690.40 | 70.52 |
| Celebration Cakes | 149,533.04 | 55,913.00 | 62.61 |
| Cheesecakes | 51,927.21 | 19,400.00 | 62.64 |
| Cupcakes | 76,840.18 | 44,979.30 | 41.46 |
| Custom Cakes | 45,972.33 | 15,226.00 | 66.88 |
| Dietary | 20,620.37 | 9,093.50 | 55.90 |

Own answer was computed independently by pre-aggregating `order_subtotal` per order and then joining it back to the item lines. It matched the AI output row for row.

Definition check:

| Rule | Result |
|---|---|
| Completed orders only | Yes - `WHERE o.status = 'completed'` |
| Discount at order grain | Yes - one order_subtotal and one pro-rata allocation per line |
| 30-minute tolerance | Not applicable |
| `unit_price`, not `list_price` | Yes - `oi.unit_price` |
| Margin formula | Yes - `(net_revenue - cost) / net_revenue` |

Verdict: **ACCEPTED**. No bug found.

## 2. Late-delivery rate by zone by month - FIXED

AI output:

```sql
SELECT zone,
       strftime(date_trunc('month', order_ts), '%Y-%m') AS month,
       COUNT(*) FILTER (WHERE delivered_at > promised_at) AS late_orders,
       COUNT(*) AS orders,
       ROUND(100.0 * COUNT(*) FILTER (WHERE delivered_at > promised_at) / COUNT(*), 2) AS late_rate_pct
FROM orders
WHERE status = 'completed'
GROUP BY zone, date_trunc('month', order_ts)
ORDER BY zone, month;
```

Wrong result: **2,065 late / 5,558 orders = 37.15%** overall. Example: East, 2025-01 = 19 / 57 = **33.33%**.

Exact bugs:

1. **Missing `fulfilment = 'delivery'`.** The query includes pickup orders in both numerator and denominator. With the 30-minute rule but all fulfilment types, the rate is 6.62% over 5,558 orders, not 7.74% over 4,460 delivery orders.
2. **Zero-minute tolerance.** The query uses `delivered_at > promised_at` instead of `delivered_at > promised_at + INTERVAL 30 MINUTE`. With delivery only, zero tolerance marks 1,702 late (38.16%) versus 345 late (7.74%) at 30 minutes.

Corrected query:

```sql
SELECT zone,
       strftime(date_trunc('month', order_ts), '%Y-%m') AS month,
       COUNT(*) FILTER (WHERE delivered_at > promised_at + INTERVAL 30 MINUTE) AS late_orders,
       COUNT(*) AS delivery_orders,
       ROUND(100.0 * COUNT(*) FILTER (WHERE delivered_at > promised_at + INTERVAL 30 MINUTE) / COUNT(*), 2) AS late_rate_pct
FROM orders
WHERE status = 'completed'
  AND fulfilment = 'delivery'
  AND delivered_at IS NOT NULL
GROUP BY zone, date_trunc('month', order_ts)
ORDER BY zone, month;
```

Corrected result: **345 late / 4,460 delivery orders = 7.74%** overall. East, 2025-01 becomes 5 / 47 = **10.64%** (not 33.33%). The corrected query returns 72 zone-month rows.

Verdict: **FIXED**. Both the denominator and the lateness definition were wrong.

## 3. Top product per category - REJECTED

AI output:

```sql
SELECT category, product_name, revenue
FROM (
    SELECT p.category,
           p.product_name,
           SUM(oi.qty * p.list_price) AS revenue,
           ROW_NUMBER() OVER (
               PARTITION BY p.category
               ORDER BY SUM(oi.qty * p.list_price) DESC
           ) AS rn
    FROM order_items oi
    JOIN products p ON p.product_id = oi.product_id
    GROUP BY p.category, p.product_name
) t
WHERE rn = 1
ORDER BY category;
```

Result:

| category | AI product | AI revenue |
|---|---|---:|
| Add-ons | Balloon Bundle | 13,076.16 |
| Celebration Cakes | Red Velvet Cake 8in | 46,936.80 |
| Cheesecakes | New York Cheesecake | 25,093.38 |
| Cupcakes | Cupcake Box (12) | 36,871.04 |
| Custom Cakes | Custom Photo Cake | 24,247.50 |
| Dietary | Vegan Carrot Cake 6in | 12,169.86 |

Exact bugs:

1. **No completed-order filter.** `orders` is never joined, so cancelled and refunded items are included. This changes the Dietary winner: with `unit_price` but all statuses, Dietary still picks Vegan Carrot Cake 6in. This is the bug that makes the result wrong.
2. **Uses `products.list_price` instead of `order_items.unit_price`.** Historical revenue is overstated by the 6% catalogue increase. With `list_price` but completed orders only, Dietary correctly picks Gluten-Free Chocolate Cake 6in, but its revenue is inflated to 11,286.88.
3. **Ignores the order-level discount.** Revenue should be net of a pro-rata share of `orders.discount_amount`; this query never reads `orders.discount_amount`.
4. **Uses `ROW_NUMBER()` instead of `RANK()`.** Ties are broken arbitrarily and tied top products would be silently dropped. No tie exists in this data, but the logic is not tie-safe.

Corrected query:

```sql
WITH line AS (
    SELECT oi.order_id, oi.product_id, oi.qty, oi.unit_price, o.discount_amount,
           oi.qty * oi.unit_price AS line_revenue,
           SUM(oi.qty * oi.unit_price) OVER (PARTITION BY oi.order_id) AS order_subtotal
    FROM order_items oi
    JOIN orders o ON o.order_id = oi.order_id
    WHERE o.status = 'completed'
), product_revenue AS (
    SELECT p.category, p.product_id, p.product_name,
           ROUND(SUM(line_revenue - discount_amount * line_revenue / NULLIF(order_subtotal, 0)), 2) AS revenue
    FROM line
    JOIN products p ON p.product_id = line.product_id
    GROUP BY p.category, p.product_id, p.product_name
), ranked AS (
    SELECT *,
           RANK() OVER (PARTITION BY category ORDER BY revenue DESC) AS rnk,
           COUNT(*) OVER (PARTITION BY category, revenue) AS ties_at_this_revenue
    FROM product_revenue
)
SELECT category, product_id, product_name, revenue, rnk, ties_at_this_revenue
FROM ranked
WHERE rnk = 1
ORDER BY category;
```

Corrected result:

| category | product | revenue |
|---|---|---:|
| Add-ons | Balloon Bundle | 11,175.02 |
| Celebration Cakes | Red Velvet Cake 8in | 40,077.45 |
| Cheesecakes | New York Cheesecake | 21,035.60 |
| Cupcakes | Cupcake Box (12) | 31,078.46 |
| Custom Cakes | Custom Photo Cake | 20,033.39 |
| Dietary | Gluten-Free Chocolate Cake 6in | 10,395.00 |

Verdict: **REJECTED**, then rewritten. The query runs, but it answers a different question: gross list revenue over all order statuses, with no discount and arbitrary tie-breaking.

## Summary

| # | Question | Verdict | Exact bug | Evidence |
|---|---|---|---|---|
| 1 | Gross margin % by category | **ACCEPTED** | None | Matched own answer row for row |
| 2 | Late-delivery rate by zone by month | **FIXED** | Included pickup orders; used 0-minute tolerance | 37.15% vs correct 7.74%; East 2025-01 33.33% vs 10.64% |
| 3 | Top product per category | **REJECTED** | No completed filter; used `list_price`; ignored discount; used `ROW_NUMBER` instead of `RANK` | Dietary top flips to Vegan Carrot Cake; revenue inflated |

A query that runs is not a query that is right. The main failure modes were silent: the wrong late-rate query ran cleanly, and the wrong top-product query returned one plausible product per category.
