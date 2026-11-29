-- NTILE 窗口函数打分：RFM-I + 修正购买力打分
CREATE TEMPORARY TABLE customer_rfm_score AS
SELECT
    *,
    -- R反向打分：间隔天数越小分数越高
    CASE WHEN R IS NULL THEN 0 ELSE 6 - NTILE(5) OVER (ORDER BY R ASC) END AS R_score,
    NTILE(5) OVER (ORDER BY F ASC) AS F_score,
    NTILE(5) OVER (ORDER BY adjusted_purchase_power ASC) AS M_score, -- 使用【修正后的购买力】打分，亮点！
    NTILE(5) OVER (ORDER BY total_page_view ASC) AS I_score,
    NTILE(5) OVER (ORDER BY friction_coefficient ASC) AS friction_score
FROM customer_rfm_i;

-- CASE WHEN 客户分层，突出转化卡点
SELECT
    *,
    CONCAT(R_score, F_score, M_score, I_score) AS RFMI_code,
    CASE
        WHEN R_score >= 4 AND F_score >= 4 AND M_score >= 4 AND I_score >= 4 THEN '高价值意向客户'
        WHEN R_score >= 4 AND F_score <= 2 AND M_score >= 3 THEN '沉睡高价值客户'
        WHEN R IS NULL AND total_page_view > 0 THEN '高意向无转化（重点转化卡点）'
        WHEN friction_coefficient > 20 AND F > 0 THEN '意向充足、转化摩擦高，转化卡点人群'
        WHEN R_score <= 2 AND F_score >= 3 AND I_score >= 4 THEN '活跃意向强、消费低'
        ELSE '一般潜力客户'
    END AS customer_segment
FROM customer_rfm_score;

-- CASE WHEN 客户分层，突出转化卡点
SELECT
    *,
    CONCAT(R_score, '-', F_score, '-', M_score, '-', I_score) AS RFMI_code,
    CASE
        -- 1、纠结客（高购买力M高分、高意向I高分、摩擦最高档、下单频次不高）
        WHEN M_score >=4 AND I_score >=4 AND friction_score = 5 AND F_score <=3 THEN '纠结客｜高意向高购买力，转化卡点人群'
        -- 2、潜力客：有消费记录，购买力中等偏低，意向尚可，可培育
        WHEN F > 0 AND M_score <=3 AND I_score >=3 THEN '潜力客｜已有消费，有待挖掘提升'
        -- 3、高价值流失客：M高、历史F高，但最近很久没下单（R低分）
        WHEN M_score >=4 AND F_score >=4 AND R_score <=2 THEN '高价值流失客｜历史优质，需要召回'
        -- 4、原版高价值意向客户（RFM-I全高分）
        WHEN R_score >= 4 AND F_score >= 4 AND M_score >= 4 AND I_score >= 4 THEN '高价值意向客户｜重点维护'
        -- 兜底
        ELSE '普通客户'
    END AS customer_segment
FROM customer_rfm_score;