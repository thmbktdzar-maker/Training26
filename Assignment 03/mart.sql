CREATE OR REPLACE TABLE dim_customer (
  customer_id INTEGER PRIMARY KEY,
  zone VARCHAR NOT NULL,
  signup_date DATE NOT NULL,
  acquisition_channel VARCHAR NOT NULL
);

INSERT INTO dim_customer
SELECT customer_id, zone, signup_date, acquisition_channel
FROM read_csv_auto('../Assignment 02/customers.csv');

CREATE OR REPLACE TABLE dim_product (
  product_id INTEGER PRIMARY KEY,
  product_name VARCHAR NOT NULL,
  category VARCHAR NOT NULL,
  list_price DECIMAL(10,2) NOT NULL,
  unit_cost DECIMAL(10,2) NOT NULL
);

INSERT INTO dim_product
SELECT product_id, product_name, category, list_price, unit_cost
FROM read_csv_auto('../Assignment 02/products.csv');

CREATE OR REPLACE TABLE dim_date (
  date DATE PRIMARY KEY,
  month VARCHAR NOT NULL,
  iso_week VARCHAR NOT NULL,
  weekday VARCHAR NOT NULL,
  is_weekend BOOLEAN NOT NULL
);

WITH bounds AS (
  SELECT min(order_ts)::DATE AS min_d, max(order_ts)::DATE AS max_d
  FROM read_csv_auto('../Assignment 02/orders.csv')
)
INSERT INTO dim_date
SELECT g.d::DATE AS date,
       strftime(g.d, '%Y-%m') AS month,
       strftime(g.d, '%G-W%V') AS iso_week,
       strftime(g.d, '%A') AS weekday,
       strftime(g.d, '%u')::INTEGER IN (6, 7) AS is_weekend
FROM bounds b, generate_series(b.min_d, b.max_d, INTERVAL 1 DAY) AS g(d);

CREATE OR REPLACE TABLE fct_orders (
  order_id INTEGER PRIMARY KEY,
  order_date DATE NOT NULL,
  customer_id INTEGER NOT NULL,
  discount_amount DECIMAL(10,2) NOT NULL,
  delivery_fee DECIMAL(10,2) NOT NULL,
  status VARCHAR NOT NULL,
  zone VARCHAR NOT NULL,
  channel VARCHAR NOT NULL,
  promo_code VARCHAR,
  is_late BOOLEAN NOT NULL,
  FOREIGN KEY (order_date) REFERENCES dim_date(date),
  FOREIGN KEY (customer_id) REFERENCES dim_customer(customer_id)
);

INSERT INTO fct_orders
SELECT order_id,
       order_ts::DATE AS order_date,
       customer_id,
       discount_amount,
       delivery_fee,
       status,
       zone,
       channel,
       promo_code,
       CASE WHEN delivered_at IS NOT NULL AND delivered_at > promised_at + INTERVAL 30 MINUTE
            THEN TRUE ELSE FALSE END AS is_late
FROM read_csv_auto('../Assignment 02/orders.csv');

CREATE OR REPLACE TABLE fct_order_items (
  order_item_id INTEGER PRIMARY KEY,
  order_id INTEGER NOT NULL,
  order_date DATE NOT NULL,
  customer_id INTEGER NOT NULL,
  product_id INTEGER NOT NULL,
  qty INTEGER NOT NULL,
  unit_price DECIMAL(10,2) NOT NULL,
  line_revenue DECIMAL(12,2) NOT NULL,
  line_cost DECIMAL(12,2) NOT NULL,
  FOREIGN KEY (order_id) REFERENCES fct_orders(order_id),
  FOREIGN KEY (order_date) REFERENCES dim_date(date),
  FOREIGN KEY (customer_id) REFERENCES dim_customer(customer_id),
  FOREIGN KEY (product_id) REFERENCES dim_product(product_id)
);

INSERT INTO fct_order_items
SELECT i.order_item_id,
       o.order_id,
       o.order_ts::DATE AS order_date,
       o.customer_id,
       i.product_id,
       i.qty,
       i.unit_price,
       ROUND(i.qty * i.unit_price, 2) AS line_revenue,
       ROUND(i.qty * p.unit_cost, 2) AS line_cost
FROM read_csv_auto('../Assignment 02/order_items.csv') i
JOIN read_csv_auto('../Assignment 02/orders.csv') o USING (order_id)
JOIN read_csv_auto('../Assignment 02/products.csv') p USING (product_id)
WHERE o.status = 'completed';
