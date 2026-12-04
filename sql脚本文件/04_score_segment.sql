-- NTILE窗口函数对RFMI、转化摩擦系数进行5分制打分
CREATE TEMPORARY TABLE customer_rfm_score AS
SELECT
    *,
    -- R反向打分：间隔天数越小分数越高
    CASE WHEN R IS NULL THEN 0 ELSE 6 - NTILE(5) OVER (ORDER BY R ASC) END AS R_score,
    NTILE(5) OVER (ORDER BY F ASC) AS F_score,
    NTILE(5) OVER (ORDER BY adjusted_purchase_power ASC) AS M_score, -- 使用【修正后的购买力】打分
    NTILE(5) OVER (ORDER BY total_page_view ASC) AS I_score,
    NTILE(5) OVER (ORDER BY friction_coefficient ASC) AS friction_score
FROM customer_rfm_i;


-- 基于打分结果做客户分层，输出永久表，供Excel校验、PowerBI可视化
DROP TABLE IF EXISTS customer_segment_final;
CREATE TABLE customer_segment_final AS
SELECT
    *,
    -- 拼接R、F、M、I分数编码，方便快速定位客户指标组合
    CONCAT(R_score, '-', F_score, '-', M_score, '-', I_score) AS RFMI_code,
    -- ========== 原有：RFM-I 改进模型客户分层 ==========
    -- 高意向高购买力，但转化困难、下单频次低，定义为纠结客
    CASE
        WHEN M_score >=4 AND I_score >=4 AND friction_score = 5 AND F_score <=3 THEN '纠结客｜高意向高购买力，转化卡点人群'
        -- 有消费记录、购买力一般、浏览意向尚可，属于潜力提升客户
        WHEN F_score > 0 AND M_score <=3 AND I_score >=3 THEN '潜力客｜已有消费，有待挖掘提升'
        -- 购买力高、历史下单多，但最近消费间隔久，属于流失高价值客户
        WHEN M_score >=4 AND F_score >=4 AND R_score <=2 THEN '高价值流失客｜历史优质，需要召回'
        -- 复购、消费、近期活跃度、浏览意向全部高分，核心高价值意向客户
        WHEN R_score >= 4 AND F_score >= 4 AND M_score >= 4 AND I_score >= 4 THEN '高价值意向客户｜重点维护'
        -- 不满足以上特征，归类为普通客户
        ELSE '普通客户'
    END AS customer_segment,

    -- ========== 新增：传统RFM分层（仅使用R、F、M，不引入浏览意向I） ==========
    -- 近期活跃、复购多、消费能力强：传统定义高价值客户
    CASE
        WHEN R_score >= 4 AND F_score >= 4 AND M_score >= 4 THEN '传统-高价值客户'
        -- 消费高、复购多、很久没下单：传统定义流失高价值客户
        WHEN M_score >= 4 AND F_score >= 4 AND R_score <= 2 THEN '传统-流失高价值客户'
        -- 近期活跃，但消费能力偏低：传统定义新客户
        WHEN R_score >= 4 AND M_score <= 2 THEN '传统-新客户'
        -- 其余样本归为传统模型下普通客户
        ELSE '传统-普通客户'
    END AS segment_rfm
FROM customer_rfm_score;

-- 预校验：统计RFM-I改进模型各分层客户数量，校验分布合理性
SELECT customer_segment, COUNT(*) AS user_count
FROM customer_segment_final
GROUP BY customer_segment;

-- 预校验：统计传统RFM模型各分层客户数量，后续用于两个模型对比
SELECT segment_rfm, COUNT(*) AS user_count
FROM customer_segment_final
GROUP BY segment_rfm;
