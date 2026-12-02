# AI for the modern Data Analyst - schema-driven review

Prompt sent to the AI assistant:

> Using only these CREATE TABLE statements, (a) draw the ERD in Mermaid and (b) write `fct_orders` with an `is_late` flag. Do not assume extra tables exist.

Input: `Assignment 03/schema.sql` (customers, orders, order_items, products, reviews).

## AI answer as returned

### (a) Mermaid ERD

```mermaid
erDiagram
    customers ||--o{ orders : places
    orders ||--|{ order_items : contains
    products ||--o{ order_items : appears_on
    orders ||--o{ reviews : receives

    customers {
        int customer_id PK
        string first_name
        string last_name
        string email
        string phone
        string zone
        date signup_date
        string acquisition_channel
    }
    orders {
        int order_id PK
        int customer_id FK
        datetime order_ts
        string channel
        string fulfilment
        string zone
        string promo_code
        decimal discount_amount
        decimal delivery_fee
        string status
        datetime promised_at
        datetime delivered_at
    }
    order_items {
        int order_item_id PK
        int order_id FK
        int product_id FK
        int qty
        decimal unit_price
    }
    products {
        int product_id PK
        string product_name
        string category
        decimal list_price
        decimal unit_cost
    }
    reviews {
        int review_id PK
        int order_id FK
        date review_date
        int rating
        string comment
    }
```

### (b) `fct_orders` as returned

```sql
CREATE OR REPLACE TABLE fct_orders AS
SELECT
  order_id,
  order_ts::DATE AS order_date,
  customer_id,
  discount_amount,
  delivery_fee,
  status,
  zone,
  channel,
  promo_code,
  CASE WHEN delivered_at > promised_at THEN TRUE ELSE FALSE END AS is_late
FROM read_csv_auto('../Assignment 02/orders.csv');
```

The AI used sensible column names and the right source file, but it produced a simplified CTAS with no explicit PK, NOT NULL, CHECK or FK declarations. That matters because `fct_order_items` is supposed to reference `fct_orders(order_id)`; recreating that FK after the AI CTAS fails with `there is no primary key or unique constraint for referenced table "fct_orders"`.

## Cardinality check against Step 2 queries

Step 2 queries: `Assignment 03/erd-cardinality-checks.sql`. Results were reproduced in DuckDB from the five cleaned CSVs.

| Relationship | Step 2 evidence | AI ERD | Verdict | Fix |
|---|---|---|---|---|
| `customers` to `orders` | 0 orphan/null customer FKs; 1-9 orders per customer; 0 customers with zero orders in this export | `customers ||--o{ orders` | PASS | None. Zero orders must still be allowed for a newly signed-up customer, so `o{` is correct. |
| `orders` to `order_items` | 0 orphan/null order FKs; 1-4 items per order; 0 orders with zero items | `orders ||--|{ order_items` | PASS | None. |
| `products` to `order_items` | 0 orphan/null product FKs; 104-1303 item rows per product; 0 products with zero items | `products ||--o{ order_items` | PASS | None. Zero items must be allowed for a new unsold product, so `o{` is correct. |
| `orders` to `reviews` | 0 orphan/null order FKs; min/max 1 review per reviewed order; 0 orders with more than one review; 4514 orders with zero reviews | `orders ||--o{ reviews` | FAIL | Changed to `orders ||--o| reviews`. `schema.sql` enforces `UNIQUE(order_id)` on `reviews`, and Step 2 confirms at most one review per order. |

Summary: 3 of 4 cardinalities passed; the review cardinality failed and was fixed.

## Late-rule check

Expected rule, from `Assignment 03/mart.sql` and `Assignment 03/reconcile.sql`:

```sql
CASE WHEN delivered_at IS NOT NULL
      AND delivered_at > promised_at + INTERVAL 30 MINUTE
     THEN TRUE ELSE FALSE END AS is_late
```

| Check | Expected | AI draft | Verdict | Fix |
|---|---|---|---|---|
| 30-minute tolerance | Late only after `promised_at + 30 minutes` | `delivered_at > promised_at` | FAIL | Added `+ INTERVAL 30 MINUTE`. The AI counted every delivery after the promised time, including deliveries inside the grace period. |
| NULL `delivered_at` | NULL should not be late | No explicit `IS NOT NULL`, but `CASE WHEN NULL THEN TRUE ELSE FALSE END` evaluates to `FALSE` | PASS on result, weak implementation | Added explicit `delivered_at IS NOT NULL` for clarity and robustness. |

Data facts from `Assignment 02/orders.csv`:

| Measure | Value |
|---|---:|
| Orders | 6075 |
| NULL `delivered_at` | 300, all cancelled |
| Late with correct rule | 457: 368 completed + 89 refunded + 0 cancelled |
| Late with AI draft rule | 2192 |

The AI draft did not accidentally mark cancelled orders with NULL delivery times as late, but it did overcount lateness because it ignored the 30-minute tolerance.

## `reconcile.sql` run

`Assignment 03/reconcile.sql` was run in DuckDB from `Assignment 03`.

### AI draft SQL

| check_name | expected | actual | result |
|---|---:|---:|---|
| row_count_completed_items | 9204 | 9204 | PASS |
| line_revenue_sum | 383454.44 | 383454.44 | PASS |
| no_null_keys_and_product_fk | 0 | 0 | PASS |
| is_late_count | 457 | 2192 | FAIL |

### After fixes

| check_name | expected | actual | result |
|---|---:|---:|---|
| row_count_completed_items | 9204 | 9204 | PASS |
| line_revenue_sum | 383454.44 | 383454.44 | PASS |
| no_null_keys_and_product_fk | 0 | 0 | PASS |
| is_late_count | 457 | 457 | PASS |

## What was fixed

1. ERD: changed `orders ||--o{ reviews` to `orders ||--o| reviews` to match `UNIQUE(reviews.order_id)` and the Step 2 result of 0 orders with multiple reviews.
2. Late rule: changed `delivered_at > promised_at` to `delivered_at > promised_at + INTERVAL 30 MINUTE`.
3. NULL handling: made `delivered_at IS NOT NULL` explicit instead of relying on `CASE` returning `FALSE` for a NULL comparison.
4. Mart structure: restored the explicit `fct_orders` PK, NOT NULL columns and FK declarations used in `Assignment 03/mart.sql`, so `fct_order_items` can reference `fct_orders(order_id)`.

No Step 2 query or source CSV was changed. The corrected `fct_orders` logic is already present in `Assignment 03/mart.sql`, and every `reconcile.sql` check passes after the fixes.
