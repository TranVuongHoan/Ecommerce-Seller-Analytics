-- =============================================================
-- 07_Ecommerce_Seller_Store — SQL Analysis
-- Table: ecom_stores  (500 rows × 52 cols)
-- Dialect: DuckDB / PostgreSQL compatible
-- NOTE: Net_Margin_% is entirely NULL — recalculate from Net_Revenue/GMV
-- NOTE: Platform (13 raw → 5 clean), Seller_Level (14 raw → 5 clean)
-- =============================================================

WITH norm AS (
  SELECT *,
    -- Platform normalization
    CASE
      WHEN Platform IN ('Sendo Vn') THEN 'Sendo'
      WHEN Platform IN ('Shopee.vn','Shopee Vn') THEN 'Shopee'
      WHEN Platform IN ('Lazada Vn','Lazada.vn') THEN 'Lazada'
      WHEN Platform IN ('Tiki Vn','Tiki.vn') THEN 'Tiki'
      WHEN Platform IN ('TikTok') THEN 'TikTok Shop'
      ELSE Platform
    END AS Platform_clean,
    -- Seller Level normalization
    CASE
      WHEN Seller_Level IN ('Verified Seller','Đã Xác Minh') THEN 'Verified'
      WHEN Seller_Level IN ('Premium Seller','Cao Cấp') THEN 'Premium'
      WHEN Seller_Level IN ('Normal Seller','Regular','Thông Thường') THEN 'Normal'
      WHEN Seller_Level IN ('Star Seller','Người Bán Ngôi Sao') THEN 'Star'
      ELSE Seller_Level
    END AS Seller_Level_clean,
    -- Recalculate Net Margin (original column is 100% NULL)
    CASE WHEN Total_GMV_VND > 0
      THEN ROUND(CAST(Net_Revenue_VND AS FLOAT) / Total_GMV_VND * 100, 1)
      ELSE NULL
    END AS Net_Margin_calc,
    -- Risk flag
    CASE WHEN Store_Status IN ('Suspended','Warning') THEN 1 ELSE 0 END AS is_at_risk
  FROM ecom_stores
  WHERE Total_GMV_VND > 0   -- exclude 5 negative GMV records
)

-- =============================================================
-- QUERY 1: Overall KPIs
-- =============================================================
SELECT
  COUNT(*) AS total_records,
  SUM(CASE WHEN Store_Status = 'Active' THEN 1 ELSE 0 END) AS active_stores,
  SUM(CASE WHEN Store_Status = 'Suspended' THEN 1 ELSE 0 END) AS suspended,
  SUM(CASE WHEN Store_Status = 'Warning' THEN 1 ELSE 0 END) AS warning,
  ROUND(AVG(is_at_risk) * 100, 1) AS risk_pct,
  ROUND(SUM(Total_GMV_VND) / 1e9, 1) AS total_gmv_B,
  SUM(Total_Orders) AS total_orders,
  ROUND(AVG(Store_Rating), 2) AS avg_rating,
  ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY "CTR_%"), 2) AS median_ctr,
  ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY Conversion_Rate_pct), 2) AS median_conv,
  ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY Ad_ROAS), 2) AS median_roas,
  ROUND(AVG(Net_Margin_calc), 1) AS avg_net_margin_calc,
  SUM(CASE WHEN Is_Top_Seller = 'Yes' THEN 1 ELSE 0 END) AS top_sellers
FROM norm;

-- =============================================================
-- QUERY 2: Platform Performance (normalized — 5 platforms)
-- =============================================================
SELECT
  Platform_clean,
  COUNT(*) AS records,
  COUNT(DISTINCT Store_ID) AS unique_stores,
  ROUND(SUM(Total_GMV_VND) / 1e9, 1) AS total_gmv_B,
  SUM(Total_Orders) AS total_orders,
  ROUND(AVG(Store_Rating), 2) AS avg_rating,
  ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY "CTR_%"), 2) AS median_ctr_pct,
  ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY Conversion_Rate_pct), 2) AS median_conv_pct,
  ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY Ad_ROAS), 2) AS median_roas,
  ROUND(AVG(Return_Refund_Rate_pct), 2) AS avg_return_rate,
  ROUND(AVG(Cancellation_Rate_pct), 2) AS avg_cancel_rate,
  ROUND(AVG(On_Time_Fulfillment_Rate_pct), 1) AS avg_ontime_pct,
  ROUND(AVG(is_at_risk) * 100, 1) AS risk_pct,
  ROUND(AVG(CASE WHEN Is_Top_Seller = 'Yes' THEN 1.0 ELSE 0 END) * 100, 1) AS top_seller_pct
FROM norm
GROUP BY Platform_clean
ORDER BY total_gmv_B DESC;

-- =============================================================
-- QUERY 3: Platform Name Audit — Raw Variants
-- =============================================================
SELECT
  Platform_clean,
  COUNT(DISTINCT Platform) AS raw_variants,
  COUNT(*) AS records,
  STRING_AGG(DISTINCT Platform, ' | ' ORDER BY Platform) AS raw_names
FROM norm
GROUP BY Platform_clean
ORDER BY raw_variants DESC;

-- =============================================================
-- QUERY 4: Category Performance
-- =============================================================
SELECT
  Category,
  COUNT(*) AS records,
  ROUND(SUM(Total_GMV_VND) / 1e9, 1) AS total_gmv_B,
  SUM(Total_Orders) AS total_orders,
  ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY Avg_Order_Value_VND) / 1e3, 0) AS median_aov_k,
  ROUND(AVG(Store_Rating), 2) AS avg_rating,
  ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY "CTR_%"), 2) AS median_ctr,
  ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY Conversion_Rate_pct), 2) AS median_conv,
  ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY Ad_ROAS), 2) AS median_roas,
  ROUND(AVG(Return_Refund_Rate_pct), 2) AS avg_return_rate,
  ROUND(AVG(is_at_risk) * 100, 1) AS risk_pct
FROM norm
GROUP BY Category
ORDER BY total_gmv_B DESC;

-- =============================================================
-- QUERY 5: Store Status Distribution & Risk by Platform
-- =============================================================
SELECT
  Platform_clean,
  Store_Status,
  COUNT(*) AS count,
  ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(PARTITION BY Platform_clean), 1) AS pct_within_platform,
  ROUND(AVG(Penalty_Points), 1) AS avg_penalty_points,
  ROUND(AVG(Store_Rating), 2) AS avg_rating
FROM norm
GROUP BY Platform_clean, Store_Status
ORDER BY Platform_clean, count DESC;

-- =============================================================
-- QUERY 6: Quarterly GMV Trend
-- =============================================================
SELECT
  Record_Year,
  Quarter,
  COUNT(*) AS records,
  ROUND(SUM(Total_GMV_VND) / 1e9, 1) AS gmv_B,
  SUM(Total_Orders) AS orders,
  ROUND(AVG(Store_Rating), 2) AS avg_rating,
  ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY Conversion_Rate_pct), 2) AS median_conv,
  ROUND(AVG(is_at_risk) * 100, 1) AS risk_pct,
  ROUND(SUM(Ad_Spend_VND) / 1e9, 2) AS total_ad_spend_B,
  ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY Ad_ROAS), 2) AS median_roas
FROM norm
GROUP BY Record_Year, Quarter
ORDER BY Record_Year, Quarter;

-- =============================================================
-- QUERY 7: Seller Level Performance (14 raw → 5 clean)
-- Note: Star Seller = 71.4% Top Sellers
-- =============================================================
SELECT
  Seller_Level_clean,
  COUNT(DISTINCT Seller_Level) AS raw_variants,
  COUNT(*) AS records,
  ROUND(SUM(Total_GMV_VND) / 1e9, 1) AS gmv_B,
  ROUND(AVG(Store_Rating), 2) AS avg_rating,
  ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY Ad_ROAS), 2) AS median_roas,
  ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY Conversion_Rate_pct), 2) AS median_conv,
  ROUND(AVG(is_at_risk) * 100, 1) AS risk_pct,
  ROUND(AVG(CASE WHEN Is_Top_Seller = 'Yes' THEN 1.0 ELSE 0 END) * 100, 1) AS top_seller_pct
FROM norm
GROUP BY Seller_Level_clean
ORDER BY gmv_B DESC;

-- =============================================================
-- QUERY 8: Store Tier Analysis
-- =============================================================
SELECT
  Store_Tier,
  COUNT(*) AS records,
  ROUND(SUM(Total_GMV_VND) / 1e9, 1) AS gmv_B,
  ROUND(AVG(Store_Rating), 2) AS avg_rating,
  ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY Ad_ROAS), 2) AS median_roas,
  ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY Conversion_Rate_pct), 2) AS median_conv,
  ROUND(AVG(is_at_risk) * 100, 1) AS risk_pct,
  ROUND(AVG(CASE WHEN Is_Top_Seller = 'Yes' THEN 1.0 ELSE 0 END) * 100, 1) AS top_seller_pct
FROM norm
GROUP BY Store_Tier
ORDER BY gmv_B DESC;

-- =============================================================
-- QUERY 9: Funnel Analysis — Views → Clicks → Orders
-- =============================================================
SELECT
  Platform_clean,
  Category,
  SUM(Total_Views) AS total_views,
  SUM(Total_Clicks) AS total_clicks,
  SUM(Total_Orders) AS total_orders,
  ROUND(SUM(Total_Clicks) * 100.0 / NULLIF(SUM(Total_Views), 0), 2) AS click_rate_pct,
  ROUND(SUM(Total_Orders) * 100.0 / NULLIF(SUM(Total_Clicks), 0), 2) AS order_per_click_pct,
  ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY Conversion_Rate_pct), 2) AS median_conv,
  ROUND(SUM(Total_GMV_VND) / NULLIF(SUM(Total_Views), 0), 0) AS revenue_per_view
FROM norm
GROUP BY Platform_clean, Category
HAVING COUNT(*) >= 5
ORDER BY Platform_clean, total_gmv_B DESC;

-- =============================================================
-- QUERY 10: Ad Efficiency Analysis (ROAS × Spend)
-- =============================================================
SELECT
  Platform_clean,
  Category,
  COUNT(*) AS n,
  ROUND(SUM(Ad_Spend_VND) / 1e9, 2) AS total_ad_spend_B,
  ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY Ad_ROAS), 2) AS median_roas,
  ROUND(AVG(Ad_ROAS), 2) AS avg_roas,
  SUM(CASE WHEN Ad_ROAS < 5 THEN 1 ELSE 0 END) AS low_roas_count,
  SUM(CASE WHEN Ad_ROAS >= 20 THEN 1 ELSE 0 END) AS high_roas_count,
  ROUND(SUM(Total_GMV_VND) / NULLIF(SUM(Ad_Spend_VND), 0), 2) AS portfolio_roas
FROM norm
WHERE Ad_ROAS IS NOT NULL
GROUP BY Platform_clean, Category
HAVING COUNT(*) >= 5
ORDER BY portfolio_roas DESC;

-- =============================================================
-- QUERY 11: Review & Rating Health Check
-- =============================================================
SELECT
  Platform_clean,
  ROUND(AVG(Store_Rating), 2) AS avg_rating,
  ROUND(AVG(Positive_Review_pct), 1) AS avg_positive_pct,
  ROUND(AVG(Neutral_Review_pct), 1) AS avg_neutral_pct,
  ROUND(AVG(Negative_Review_pct), 1) AS avg_negative_pct,
  ROUND(AVG(Review_Response_Rate_pct), 1) AS avg_review_resp_rate,
  ROUND(AVG(Chat_Response_Rate_pct), 1) AS avg_chat_resp_rate,
  ROUND(AVG(Complaint_Resolution_Rate_pct), 1) AS avg_complaint_res_rate,
  COUNT(*) AS n
FROM norm
GROUP BY Platform_clean
ORDER BY avg_rating DESC;

-- =============================================================
-- QUERY 12: Penalty Points & Compliance Risk
-- =============================================================
SELECT
  Platform_clean,
  Store_Status,
  COUNT(*) AS stores,
  ROUND(AVG(Penalty_Points), 1) AS avg_penalty,
  MAX(Penalty_Points) AS max_penalty,
  SUM(CASE WHEN Penalty_Points > 5 THEN 1 ELSE 0 END) AS high_penalty_count,
  ROUND(AVG(Return_Refund_Rate_pct), 2) AS avg_return_rate,
  ROUND(AVG(Cancellation_Rate_pct), 2) AS avg_cancel_rate
FROM norm
GROUP BY Platform_clean, Store_Status
ORDER BY avg_penalty DESC;

-- =============================================================
-- QUERY 13: TikTok Shop — Conversion Anomaly Deep Dive
-- TikTok conversion 6.87% vs Sendo 2.42% (2.8x difference)
-- =============================================================
SELECT
  Platform_clean,
  Category,
  COUNT(*) AS n,
  ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY "CTR_%"), 2) AS median_ctr,
  ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY Conversion_Rate_pct), 2) AS median_conv,
  ROUND(AVG(Avg_Order_Value_VND) / 1e3, 0) AS avg_aov_k,
  ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY Ad_ROAS), 2) AS median_roas
FROM norm
WHERE Platform_clean IN ('TikTok Shop','Sendo')
GROUP BY Platform_clean, Category
HAVING COUNT(*) >= 3
ORDER BY Platform_clean, median_conv DESC;

-- =============================================================
-- QUERY 14: Net Margin Recalculation (original column is NULL)
-- =============================================================
SELECT
  Platform_clean,
  Category,
  COUNT(*) AS n,
  ROUND(AVG(Net_Margin_calc), 1) AS avg_net_margin_pct,
  ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY Net_Margin_calc), 1) AS median_net_margin_pct,
  ROUND(MIN(Net_Margin_calc), 1) AS min_margin,
  ROUND(MAX(Net_Margin_calc), 1) AS max_margin,
  SUM(CASE WHEN Net_Margin_calc < 50 THEN 1 ELSE 0 END) AS low_margin_count
FROM norm
GROUP BY Platform_clean, Category
HAVING COUNT(*) >= 5
ORDER BY avg_net_margin_pct DESC;

-- =============================================================
-- QUERY 15: Top 15 Stores by GMV
-- =============================================================
SELECT
  Store_ID, Store_Name,
  Platform_clean, Category, Seller_Level_clean, Store_Tier,
  Total_Orders,
  ROUND(Total_GMV_VND / 1e9, 2) AS gmv_B,
  ROUND(Net_Revenue_VND / 1e9, 2) AS net_rev_B,
  Store_Rating,
  Ad_ROAS,
  Net_Margin_calc AS net_margin_pct,
  Store_Status,
  Is_Top_Seller,
  Penalty_Points
FROM norm
ORDER BY Total_GMV_VND DESC
LIMIT 15;

-- =============================================================
-- QUERY 16: Suspended Stores — Risk Pattern Analysis
-- =============================================================
SELECT
  Platform_clean,
  Category,
  Seller_Level_clean,
  COUNT(*) AS suspended_count,
  ROUND(AVG(Store_Rating), 2) AS avg_rating,
  ROUND(AVG(Penalty_Points), 1) AS avg_penalty,
  ROUND(AVG(Return_Refund_Rate_pct), 2) AS avg_return_rate,
  ROUND(AVG(Cancellation_Rate_pct), 2) AS avg_cancel_rate,
  ROUND(AVG(Total_GMV_VND) / 1e6, 1) AS avg_gmv_M
FROM norm
WHERE Store_Status = 'Suspended'
GROUP BY Platform_clean, Category, Seller_Level_clean
HAVING COUNT(*) >= 2
ORDER BY suspended_count DESC;

-- =============================================================
-- QUERY 17: Data Quality Audit
-- =============================================================
SELECT 'Net_Margin_% (NULL)' AS issue, COUNT(*) - COUNT("Net_Margin_%") AS count FROM ecom_stores
UNION ALL SELECT 'Negative GMV', SUM(CASE WHEN Total_GMV_VND < 0 THEN 1 ELSE 0 END) FROM ecom_stores
UNION ALL SELECT 'CTR > 50% (outliers)', SUM(CASE WHEN "CTR_%" > 50 THEN 1 ELSE 0 END) FROM ecom_stores
UNION ALL SELECT 'Conv > 50% (outliers)', SUM(CASE WHEN Conversion_Rate_pct > 50 THEN 1 ELSE 0 END) FROM ecom_stores
UNION ALL SELECT 'Platform raw variants', COUNT(DISTINCT Platform) FROM ecom_stores
UNION ALL SELECT 'Seller_Level raw variants', COUNT(DISTINCT Seller_Level) FROM ecom_stores
UNION ALL SELECT 'Suspended stores', SUM(CASE WHEN Store_Status = 'Suspended' THEN 1 ELSE 0 END) FROM ecom_stores
UNION ALL SELECT 'Warning stores', SUM(CASE WHEN Store_Status = 'Warning' THEN 1 ELSE 0 END) FROM ecom_stores;

-- =============================================================
-- QUERY 18: City / Province GMV Concentration
-- =============================================================
SELECT
  Province,
  City,
  COUNT(*) AS stores,
  ROUND(SUM(Total_GMV_VND) / 1e9, 1) AS gmv_B,
  ROUND(AVG(Store_Rating), 2) AS avg_rating,
  ROUND(AVG(is_at_risk) * 100, 1) AS risk_pct
FROM norm
GROUP BY Province, City
HAVING COUNT(*) >= 5
ORDER BY gmv_B DESC
LIMIT 20;

-- =============================================================
-- QUERY 19: Top Seller vs Non-Top Seller Benchmarking
-- =============================================================
SELECT
  Is_Top_Seller,
  COUNT(*) AS count,
  ROUND(AVG(Total_GMV_VND) / 1e6, 1) AS avg_gmv_M,
  ROUND(AVG(Total_Orders), 0) AS avg_orders,
  ROUND(AVG(Store_Rating), 2) AS avg_rating,
  ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY Ad_ROAS), 2) AS median_roas,
  ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY Conversion_Rate_pct), 2) AS median_conv,
  ROUND(AVG(Penalty_Points), 1) AS avg_penalty,
  ROUND(AVG(is_at_risk) * 100, 1) AS risk_pct
FROM norm
GROUP BY Is_Top_Seller;

-- =============================================================
-- QUERY 20: Return & Cancellation Rate — Platform × Category
-- Electronics has high cancel rate (4.25%)
-- =============================================================
SELECT
  Platform_clean,
  Category,
  COUNT(*) AS n,
  ROUND(AVG(Return_Refund_Rate_pct), 2) AS avg_return_pct,
  ROUND(AVG(Cancellation_Rate_pct), 2) AS avg_cancel_pct,
  ROUND(AVG(On_Time_Fulfillment_Rate_pct), 1) AS avg_ontime_pct,
  ROUND(AVG(Late_Shipment_Rate_pct), 2) AS avg_late_pct
FROM norm
GROUP BY Platform_clean, Category
HAVING COUNT(*) >= 5
ORDER BY avg_cancel_pct DESC
LIMIT 20;
