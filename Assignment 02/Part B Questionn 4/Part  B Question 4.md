# Sweet Layers file-format results

Source: `Assignment 02/orders.csv` (6,075 orders, Jan 2025–Jun 2026), joined with `customers.csv`, `order_items.csv` and `products.csv` for the nested example. DuckDB 2.0.1 (Cyanoptera). The JSON file is newline-delimited JSON: one order object (record) per line.

## Files and sizes

| File | Bytes | KiB | Shape |
|---|---:|---:|---|
| `orders.csv` | 623,048 | 608.6 | Flat, text rows |
| `orders.json` | 1,698,502 | 1,658.9 | One JSON object per line |
| `orders.parquet` | 159,824 | 156.1 | Typed, compressed columnar |

Parquet is about **3.9× smaller than CSV** and **10.6× smaller than JSON** for this data.

## Commands used

Run from the folder containing the three files:

```sql
LOAD json;

COPY (SELECT * FROM 'orders.csv')
  TO 'orders.json' (FORMAT JSON);

COPY (SELECT * FROM 'orders.csv')
  TO 'orders.parquet' (FORMAT parquet);
```

## Monthly order-count timing

The same query was run five times in one warmed DuckDB session with `.timer on` (re-measured 2026-11-29); the median real time is reported.

```sql
SELECT strftime(order_ts, '%Y-%m') AS month, count(*) AS orders
FROM <reader>
GROUP BY month
ORDER BY month;
```

Replace `<reader>` with `read_csv_auto('orders.csv')`, `read_json_auto('orders.json')`, or `read_parquet('orders.parquet')`.

| Format | Run 1 | Run 2 | Run 3 | Run 4 | Run 5 | Median |
|---|---:|---:|---:|---:|---:|---:|
| CSV | 0.087 s | 0.086 s | 0.077 s | 0.072 s | 0.071 s | **0.077 s** |
| JSON records | 0.059 s | 0.068 s | 0.065 s | 0.059 s | 0.063 s | **0.063 s** |
| Parquet | 0.009 s | 0.007 s | 0.006 s | 0.005 s | 0.007 s | **0.007 s** |

Parquet was roughly **11× faster than CSV** and **9× faster than JSON** for this count. Timings vary with machine load and OS cache (a colder earlier run gave 0.13–0.22 s for CSV), but Parquet was consistently fastest because it reads only the `order_ts` column and already stores it with a typed representation.

## One order as a nested document

Opening `orders.json` shows flat records such as order `50003`; its items are not inside the order because they live in `order_items.csv`. In a document store, the order and its items can be kept together as one document. Hand-written from `orders.csv`, `order_items.csv`, `products.csv`, and `customers.csv`:

```json
{
  "order_id": 50003,
  "customer": {
    "customer_id": 1003,
    "first_name": "Yusuf",
    "last_name": "Shah",
    "email": "yusuf.shah33@gmail.com",
    "phone": "555-807-7613",
    "zone": "East",
    "signup_date": "2025-01-02",
    "acquisition_channel": "Instagram"
  },
  "order_ts": "2025-01-02 12:06:00",
  "channel": "web",
  "fulfilment": "pickup",
  "zone": "East",
  "promo_code": null,
  "status": "completed",
  "promised_at": "2025-01-03 16:00:00",
  "delivered_at": "2025-01-03 15:23:00",
  "pricing": {
    "subtotal": 157.00,
    "discount_amount": 0.00,
    "delivery_fee": 0.00,
    "total": 157.00
  },
  "items": [
    {
      "order_item_id": 5,
      "product": {
        "product_id": 101,
        "product_name": "Classic Chocolate Cake 8in",
        "category": "Celebration Cakes"
      },
      "qty": 2,
      "unit_price": 42.00,
      "line_total": 84.00
    },
    {
      "order_item_id": 6,
      "product": {
        "product_id": 203,
        "product_name": "Mini Cupcake Box (24)",
        "category": "Cupcakes"
      },
      "qty": 1,
      "unit_price": 36.00,
      "line_total": 36.00
    },
    {
      "order_item_id": 7,
      "product": {
        "product_id": 202,
        "product_name": "Cupcake Box (12)",
        "category": "Cupcakes"
      },
      "qty": 1,
      "unit_price": 32.00,
      "line_total": 32.00
    },
    {
      "order_item_id": 8,
      "product": {
        "product_id": 502,
        "product_name": "Greeting Card",
        "category": "Add-ons"
      },
      "qty": 1,
      "unit_price": 5.00,
      "line_total": 5.00
    }
  ]
}
```

The `unit_price` values are the prices actually charged on that order (from `order_items.csv`), not today's `list_price` in `products.csv`.

This is the document-store / NoSQL shape: one aggregate (`order_id`) carries its related customer snapshot and item list, so an application can fetch the whole order with one lookup instead of joining three tables. The cost is duplication: customer and product details are repeated across orders, so a name or price change must be handled deliberately, and “all orders in a category” becomes a less natural query.

## When to choose each format

**CSV** is the right choice for a simple, human-readable interchange file: almost every tool can open it, it streams row by row, and it is easy to generate from a database or script. What it loses is structure. CSV has no reliable types, so `2025-01-02` may be parsed as text or a date depending on the reader, and identifiers such as `00123` lose their leading zeros when a spreadsheet opens the file. It has no schema, constraints, null convention, nested objects, or dependable encoding/dialect rules; quoted commas and line breaks are handled differently by different tools.

**JSON** is best for APIs, configuration, and semi-structured records where nested objects and arrays are useful. Key names make it fairly self-describing, and a document database can store an order with its items in one place. It loses compactness and strictness: keys are repeated on every record, making this file 2.7× larger than the CSV. Standard JSON has no date type, no decimal-money guarantee, and no enforced schema unless a separate schema validator is used. Analytical queries must parse every row and often every nested value, and embedding related data introduces duplication and update anomalies.

**Parquet** is the choice for analytics and data lakes. It stores columns together with types, statistics, and compression, so a monthly count only reads `order_ts` and can skip irrelevant row groups. That is why it is the smallest and fastest here. It loses convenience for people: you cannot casually open it in Notepad or edit a single row, row-by-row random access and small updates are awkward, and it needs a Parquet reader. Nested data is supported, but schema evolution and compatibility between writers still need care.

**Excel (`.xlsx`)** is best when people need formulas, charts, pivots, formatting, and multiple sheets for manual analysis and presentation. It loses portability and data integrity as a machine interchange format: dates are stored as serial numbers with ambiguous 1900/1904 systems, leading zeros disappear, numbers beyond about 15 significant digits lose precision, and hidden formulas or merged cells can change meaning silently. It also has row limits, weak version control, proprietary lock-in, and no robust relational constraints.
