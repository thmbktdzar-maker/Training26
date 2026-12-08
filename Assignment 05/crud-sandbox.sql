CREATE TABLE products AS
SELECT * FROM read_csv_auto('../Assignment 02/products.csv');

CREATE TABLE products_sandbox AS
SELECT * FROM products;

SELECT 'BEFORE INSERT' AS step;
SELECT * FROM products_sandbox ORDER BY product_id;

INSERT INTO products_sandbox (product_id, product_name, category, list_price, unit_cost)
VALUES (999, 'Warm-Up Test Cake', 'Test', 20.00, 8.00);

SELECT 'AFTER INSERT' AS step;
SELECT * FROM products_sandbox ORDER BY product_id;

SELECT 'BEFORE UPDATE' AS step;
SELECT * FROM products_sandbox ORDER BY product_id;

UPDATE products_sandbox
SET list_price = 22.50
WHERE product_id = 999;

SELECT 'AFTER UPDATE' AS step;
SELECT * FROM products_sandbox ORDER BY product_id;

SELECT 'BEFORE DELETE' AS step;
SELECT * FROM products_sandbox ORDER BY product_id;

DELETE FROM products_sandbox
WHERE product_id = 999;

SELECT 'AFTER DELETE' AS step;
SELECT * FROM products_sandbox ORDER BY product_id;

SELECT 'SOURCE UNCHANGED' AS step;
SELECT COUNT(*) AS source_rows, MAX(product_id) AS source_max_id
FROM products;
