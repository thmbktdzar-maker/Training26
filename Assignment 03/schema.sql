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

CREATE TABLE reviews (
  review_id INTEGER PRIMARY KEY,
  order_id INTEGER NOT NULL,
  review_date DATE NOT NULL,
  rating INTEGER NOT NULL,
  comment TEXT NOT NULL,
  CONSTRAINT fk_review_order FOREIGN KEY (order_id) REFERENCES orders(order_id),
  CONSTRAINT uq_review_order UNIQUE (order_id),
  CONSTRAINT rating_range CHECK (rating BETWEEN 1 AND 5)
);
