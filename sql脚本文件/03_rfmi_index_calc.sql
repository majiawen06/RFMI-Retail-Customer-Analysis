-- RFM-I 指标计算 改进模型
USE ecommerce_rfmi;

-- 获取订单最晚日期，过滤无效日期
SET @max_order_date = (
    SELECT MAX(transaction_date)
    FROM transactions
    WHERE transaction_date > '2000-01-01'
);

CREATE TEMPORARY TABLE customer_rfm_i AS
SELECT
    c.customer_id,
    -- R：最近消费间隔，无订单则为NULL
    CASE WHEN o.last_order_dt IS NULL THEN NULL ELSE DATEDIFF(@max_order_date, o.last_order_dt) END AS R,
    IFNULL(o.F, 0) AS F, 
    IFNULL(o.M, 0) AS M,
    IFNULL(o.avg_order_price,0) AS avg_order_price, -- 平均客单，用于购买力修正
    IFNULL(s.total_page_view,0) AS total_page_view,
    IFNULL(s.session_cnt,0) AS session_cnt, -- 会话数：用来算活跃连接度
    -- 1. 活跃连接度：会话数量，代表持续到访活跃度
    IFNULL(s.session_cnt,0) AS active_connect_degree,
    -- 2. 转化摩擦系数：有浏览、无订单时摩擦很高；有订单：浏览量 / 下单次数，越大越难转化
    CASE
        WHEN IFNULL(o.F,0) = 0 AND IFNULL(s.total_page_view,0) > 0 THEN 999   -- 999代表摩擦拉满、最难转化
        WHEN IFNULL(o.F,0) = 0 THEN 0   -- 不逛也不买，无意向，给到0
        ELSE IFNULL(s.total_page_view,0) / o.F
    END AS friction_coefficient,
    -- 3. 购买力分层修正：总消费金额 + 平均客单价，区分区分低购买力客户和高购买力客户
    IFNULL(o.M,0) + IFNULL(o.avg_order_price,0) AS adjusted_purchase_power
FROM customers c
LEFT JOIN (
    SELECT
        customer_id,
        MAX(transaction_date) AS last_order_dt,
        COUNT(DISTINCT transaction_id) AS F,
        SUM(total_amount) AS M,
        AVG(total_amount) AS avg_order_price
    FROM transactions
    WHERE transaction_date > '2000-01-01'
    GROUP BY customer_id
) o ON c.customer_id = o.customer_id
LEFT JOIN (
    SELECT
        customer_id,
        SUM(pages_viewed) AS total_page_view,
        COUNT(DISTINCT session_id) AS session_cnt
    FROM sessions
    GROUP BY customer_id
) s ON c.customer_id = s.customer_id;
DROP TEMPORARY TABLE IF EXISTS customer_rfm_score;