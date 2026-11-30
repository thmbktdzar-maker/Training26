# RDBMS concepts with Sweet Layers examples

The DDL used here is `Assignment 03/schema.sql`. It is built from the ERD and the business rules we agreed (one review per order maximum, at least one item per order, no duplicate product within an order).

## Primary key

A primary key is the column (or columns) that uniquely and permanently identifies one row in a table. It cannot be null and cannot repeat. In Sweet Layers, `customers.customer_id` identifies a customer, `orders.order_id` identifies an order, `products.product_id` identifies a product, `order_items.order_item_id` identifies one line item, and `reviews.review_id` identifies one review. For example, `order_id = 50003` occurs once in `orders`; its four items are separate rows with `order_item_id` 5, 6, 7 and 8. The DDL declares these at `schema.sql:2`, `schema.sql:13`, `schema.sql:23`, `schema.sql:44` and `schema.sql:57`.

## Foreign key

A foreign key is a column in a child table whose values must refer to a primary key in a parent table. `orders.customer_id` references `customers.customer_id` (`schema.sql:35`), so `customer_id = 1003` in an order points to Yusuf Shah's customer row. `order_items.order_id` references `orders.order_id` and `order_items.product_id` references `products.product_id` (`schema.sql:49`–`50`), so line item 5 points to order 50003 and product 101. `reviews.order_id` references `orders.order_id` (`schema.sql:62`).

## Referential integrity

Referential integrity is the rule that every foreign-key value must match an existing parent key (or be null where nulls are allowed). Our FKs are `NOT NULL`, so an `INSERT` into `orders` with `customer_id = 9999` would be rejected if no such customer exists. Likewise, deleting customer 1003 while orders still reference it would be rejected under the DDL's default `NO ACTION` behaviour; you would first delete or reassign those orders. This stops orphan orders, orphan items and reviews attached to nonexistent orders.

## Normalisation

Normalisation organises columns so that each fact is stored once and depends on the key. `products.category` is repeated text because every product row carries its own label: products 202 and 203 both store `Cupcakes`. That repetition is **not by itself a 3NF violation**: category depends on the whole key `product_id`, not on part of a composite key or on another non-key column. If the label is just a controlled word used for grouping, keeping it as text is simple and correct.

It should become its own table if the category has its own facts — for example a category description, display order, marketing owner, or a name that must be changed centrally. Then use `categories(category_id PRIMARY KEY, category_name, …)` and replace `products.category` with `products.category_id` as a foreign key. That removes the update anomaly where renaming “Cupcakes” requires editing many product rows. A small fixed label set could alternatively be protected with `CHECK (category IN (...))`.

## CHECK constraints in the DDL

CHECK constraints reject values that break a domain rule. The named constraints in `schema.sql` are:

| Location | Constraint | Meaning |
|---|---|---|
| `schema.sql:18`–`19` | `list_price >= 0`, `unit_cost >= 0` | Prices and costs cannot be negative. |
| `schema.sql:36` | `channel IN ('web', 'phone', 'app')` | Only the three observed sales channels are valid. |
| `schema.sql:37` | `fulfilment IN ('delivery', 'pickup')` | Only the two fulfilment types are valid. |
| `schema.sql:38` | `status IN ('completed', 'cancelled', 'refunded')` | Only the three observed statuses are valid. |
| `schema.sql:39`–`40` | `discount_amount >= 0`, `delivery_fee >= 0` | Money amounts cannot be negative. |
| `schema.sql:52` | `qty > 0` | A line item must order at least one unit. |
| `schema.sql:53` | `unit_price >= 0` | A line item's charged price cannot be negative. |
| `schema.sql:64` | `rating BETWEEN 1 AND 5` | Reviews stay on the 1–5 star scale. |

`NOT NULL`, `UNIQUE` and `FOREIGN KEY` are also constraints, but they are not CHECK constraints.

## Testing `qty = 0`

I created the tables from `schema.sql`, inserted a valid customer (9001), product (9001) and order (9001), then ran:

```sql
INSERT INTO order_items VALUES (9001, 9001, 9001, 0, 10.00);
```

DuckDB 2.0.1 rejected it:

```text
Constraint Error: CHECK constraint failed on table "order_items" with expression CHECK((qty > 0))
```

A follow-up `SELECT count(*) FROM order_items` returned **0**, confirming the row was not inserted. This is the database enforcing the business rule that a line item with zero quantity is not meaningful; to order more, increase `qty` rather than add a zero-quantity row.
