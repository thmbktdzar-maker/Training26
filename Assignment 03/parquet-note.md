# Parquet + lakehouse taste — fct_order_items

Exported with DuckDB after running `mart.sql`:

```sql
COPY fct_order_items TO 'fct_order_items.parquet' (FORMAT parquet);
COPY fct_order_items TO 'fct_order_items.csv' (FORMAT csv, HEADER);
SELECT count(*) AS rows, round(sum(line_revenue), 2) AS revenue
FROM 'fct_order_items.parquet';
```

The direct Parquet query returned **9,204 rows** and **383,454.44** revenue, matching the mart.

| File | Bytes | KiB |
|---|---:|---:|
| `fct_order_items.parquet` | 123,925 | 121.0 |
| `fct_order_items.csv` | 463,559 | 452.7 |

Parquet is about **3.74× smaller** than the equivalent CSV export.

Querying `fct_order_items.parquet` directly lets DuckDB read typed, compressed columns from storage and skip unneeded columns or row groups, with no `CREATE TABLE`/`INSERT` load step and no duplicate copy inside the database. Loading the CSV into a database first would parse text, enforce types and write rows into managed tables and indexes, which costs time and storage but provides persistent constraints, transactions and faster repeated queries once loaded.
