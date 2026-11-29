CREATE DATABASE ecommerce_rfmi;
USE ecommerce_rfmi;
CREATE TABLE customers (
  customer_id VARCHAR(30) PRIMARY KEY,
  signup_date DATE NULL,
  age INT NULL,
  gender VARCHAR(50) NULL,
  country VARCHAR(50) NULL,
  segment VARCHAR(50) NULL,
  is_churned TINYINT NULL,
  lifetime_value DECIMAL(12,2) NULL,
  email_opt_in TINYINT NULL,
  has_app TINYINT NULL
);
SELECT COUNT(*) FROM customers;
SELECT * FROM customers LIMIT 5;
-- products
CREATE TABLE products (
  product_id VARCHAR(30) PRIMARY KEY,
  product_name VARCHAR(200) NULL,
  category VARCHAR(50) NULL,
  brand VARCHAR(50) NULL,
  price DECIMAL(10,2) NULL,
  avg_rating DECIMAL(3,1) NULL,
  num_ratings INT NULL,
  stock_quantity INT NULL,
  discount_pct DECIMAL(5,2) NULL,
  is_featured TINYINT NULL,
  weight_kg DECIMAL(6,3) NULL
);

-- sessions
CREATE TABLE sessions (
  session_id VARCHAR(30) PRIMARY KEY,
  customer_id VARCHAR(30) NULL,
  session_date DATETIME NULL,
  device VARCHAR(30) NULL,
  channel VARCHAR(30) NULL,
  duration_seconds INT NULL,
  pages_viewed INT NULL,
  converted TINYINT NULL,
  bounced TINYINT NULL,
  cart_additions INT NULL
);

-- transactions
CREATE TABLE transactions (
  transaction_id VARCHAR(30) PRIMARY KEY,
  customer_id VARCHAR(30) NULL,
  product_id VARCHAR(30) NULL,
  transaction_date DATETIME NULL,
  quantity INT NULL,
  unit_price DECIMAL(10,2) NULL,
  total_amount DECIMAL(12,2) NULL,
  discount_applied DECIMAL(5,2) NULL,
  status VARCHAR(20) NULL,
  payment_method VARCHAR(30) NULL,
  shipping_cost DECIMAL(10,2) NULL
);

-- reviews
CREATE TABLE reviews (
  review_id VARCHAR(30) PRIMARY KEY,
  customer_id VARCHAR(30) NULL,
  product_id VARCHAR(30) NULL,
  review_date DATE NULL,
  rating INT NULL,
  review_text TEXT NULL,
  helpful_votes INT NULL,
  verified_purchase TINYINT NULL
);

-- 校验各表行数
SELECT 'products' AS table_name, COUNT(*) AS cnt FROM products UNION ALL
SELECT 'sessions', COUNT(*) FROM sessions UNION ALL
SELECT 'transactions', COUNT(*) FROM transactions UNION ALL
SELECT 'reviews', COUNT(*) FROM reviews UNION ALL
SELECT 'customers', COUNT(*) FROM customers;
