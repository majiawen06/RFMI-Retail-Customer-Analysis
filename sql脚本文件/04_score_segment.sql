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
    CONCAT(R_score, '-', F_score, '-', M_score, '-', I_score) AS RFMI_code,
    CASE
        WHEN M_score >=4 AND I_score >=4 AND friction_score = 5 AND F_score <=3 THEN '纠结客｜高意向高购买力，转化卡点人群'
        WHEN F_score > 0 AND M_score <=3 AND I_score >=3 THEN '潜力客｜已有消费，有待挖掘提升'
        WHEN M_score >=4 AND F_score >=4 AND R_score <=2 THEN '高价值流失客｜历史优质，需要召回'
        WHEN R_score >= 4 AND F_score >= 4 AND M_score >= 4 AND I_score >= 4 THEN '高价值意向客户｜重点维护'
        ELSE '普通客户'
    END AS customer_segment
FROM customer_rfm_score;

-- 预校验：查看各分层人数分布
SELECT customer_segment, COUNT(*) AS user_count
FROM customer_segment_final
GROUP BY customer_segment;