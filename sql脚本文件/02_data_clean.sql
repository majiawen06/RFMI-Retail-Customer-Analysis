USE ecommerce_rfmi;


-- 1.主键重复校验
SELECT customer_id, COUNT(*) AS cnt
FROM customers
GROUP BY customer_id
HAVING COUNT(*) > 1;

SELECT product_id, COUNT(*) AS cnt
FROM products
GROUP BY product_id
HAVING COUNT(*) > 1;

SELECT session_id, COUNT(*) AS cnt
FROM sessions
GROUP BY session_id
HAVING COUNT(*) > 1;

SELECT transaction_id, COUNT(*) AS cnt
FROM transactions
GROUP BY transaction_id
HAVING COUNT(*) > 1;

SELECT review_id, COUNT(*) AS cnt
FROM reviews
GROUP BY review_id
HAVING COUNT(*) > 1;

-- 2. 关键字段空值检查
SELECT COUNT(*) AS null_signup_date FROM customers WHERE signup_date IS NULL;
SELECT COUNT(*) AS null_price FROM products WHERE price IS NULL;
SELECT COUNT(*) AS null_trans_date FROM transactions WHERE transaction_date IS NULL;
SELECT COUNT(*) AS null_session_date FROM sessions WHERE session_date IS NULL;


-- 3. 业务异常值检查 & 处理

-- 商品价格不能小于等于0
SELECT * FROM products WHERE price <= 0;
UPDATE products SET price = NULL WHERE price <= 0;

-- 订单总额、数量异常
SELECT * FROM transactions WHERE total_amount <= 0 OR quantity <= 0;
DELETE FROM transactions WHERE total_amount <= 0 OR quantity <= 0;


-- 保留正常成交：completed，其他 cancelled、refunded、pending 删掉
DELETE FROM transactions WHERE status NOT IN ('completed');

-- 浏览时长、页面数异常
SELECT * FROM sessions WHERE duration_seconds < 0 OR pages_viewed < 0;
UPDATE sessions SET duration_seconds = NULL WHERE duration_seconds < 0;
UPDATE sessions SET pages_viewed = NULL WHERE pages_viewed < 0;

-- 4. 清洗后，简单统计各表有效行数（校验）
SELECT 'customers' AS table_name, COUNT(*) AS valid_cnt FROM customers UNION ALL
SELECT 'products', COUNT(*) FROM products UNION ALL
SELECT 'sessions', COUNT(*) FROM sessions UNION ALL
SELECT 'transactions', COUNT(*) FROM transactions UNION ALL
SELECT 'reviews', COUNT(*) FROM reviews;
