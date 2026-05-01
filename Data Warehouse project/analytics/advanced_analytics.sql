-- ============================================================================
-- E-Commerce Data Warehouse — Advanced Analytics
-- ============================================================================
-- Window functions, YoY growth, cohort analysis, RFM segmentation,
-- moving averages, and Pareto analysis.
-- Database: PostgreSQL
-- ============================================================================

-- ============================================================================
-- 1. YEAR-OVER-YEAR (YoY) REVENUE GROWTH
-- ============================================================================
WITH monthly AS (
    SELECT
        dd.year,
        dd.month_number,
        SUM(fs.net_revenue) AS revenue
    FROM fact_sales fs
    JOIN dim_date dd ON fs.date_key = dd.date_key
    GROUP BY dd.year, dd.month_number
)
SELECT
    year,
    month_number,
    revenue AS current_revenue,
    LAG(revenue) OVER (PARTITION BY month_number ORDER BY year) AS prev_year_revenue,
    ROUND(
        (revenue - LAG(revenue) OVER (PARTITION BY month_number ORDER BY year))
        / NULLIF(LAG(revenue) OVER (PARTITION BY month_number ORDER BY year), 0) * 100, 2
    ) AS yoy_growth_pct
FROM monthly
ORDER BY year, month_number;


-- ============================================================================
-- 2. MOVING AVERAGES (7-day and 30-day Revenue)
-- ============================================================================
WITH daily_rev AS (
    SELECT
        dd.full_date,
        SUM(fs.net_revenue) AS daily_revenue
    FROM fact_sales fs
    JOIN dim_date dd ON fs.date_key = dd.date_key
    GROUP BY dd.full_date
)
SELECT
    full_date,
    daily_revenue,
    ROUND(AVG(daily_revenue) OVER (ORDER BY full_date ROWS BETWEEN 6 PRECEDING AND CURRENT ROW), 2) AS ma_7day,
    ROUND(AVG(daily_revenue) OVER (ORDER BY full_date ROWS BETWEEN 29 PRECEDING AND CURRENT ROW), 2) AS ma_30day
FROM daily_rev
ORDER BY full_date;


-- ============================================================================
-- 3. CUSTOMER LIFETIME VALUE (CLV) ESTIMATION
-- ============================================================================
SELECT
    dc.customer_id,
    dc.first_name || ' ' || dc.last_name AS customer_name,
    dc.segment,
    COUNT(DISTINCT fs.order_number) AS total_orders,
    SUM(fs.net_revenue)             AS lifetime_revenue,
    SUM(fs.profit)                  AS lifetime_profit,
    MIN(dd.full_date)               AS first_purchase,
    MAX(dd.full_date)               AS last_purchase,
    MAX(dd.full_date) - MIN(dd.full_date) AS customer_tenure_days,
    ROUND(SUM(fs.net_revenue) / NULLIF(COUNT(DISTINCT fs.order_number), 0), 2) AS avg_order_value,
    DENSE_RANK() OVER (ORDER BY SUM(fs.net_revenue) DESC) AS clv_rank
FROM fact_sales fs
JOIN dim_customer dc ON fs.customer_key = dc.customer_key AND dc.is_current = TRUE
JOIN dim_date dd ON fs.date_key = dd.date_key
GROUP BY dc.customer_id, dc.first_name, dc.last_name, dc.segment
ORDER BY lifetime_revenue DESC
LIMIT 50;


-- ============================================================================
-- 4. RFM SEGMENTATION (Recency, Frequency, Monetary)
-- ============================================================================
WITH rfm AS (
    SELECT
        dc.customer_id,
        dc.first_name || ' ' || dc.last_name AS customer_name,
        dc.segment,
        (SELECT MAX(full_date) FROM dim_date WHERE date_key IN (SELECT date_key FROM fact_sales))
            - MAX(dd.full_date) AS recency_days,
        COUNT(DISTINCT fs.order_number) AS frequency,
        SUM(fs.net_revenue) AS monetary
    FROM fact_sales fs
    JOIN dim_customer dc ON fs.customer_key = dc.customer_key AND dc.is_current = TRUE
    JOIN dim_date dd ON fs.date_key = dd.date_key
    GROUP BY dc.customer_id, dc.first_name, dc.last_name, dc.segment
),
rfm_scores AS (
    SELECT *,
        NTILE(5) OVER (ORDER BY recency_days DESC)  AS r_score,
        NTILE(5) OVER (ORDER BY frequency ASC)       AS f_score,
        NTILE(5) OVER (ORDER BY monetary ASC)         AS m_score
    FROM rfm
)
SELECT *,
    r_score + f_score + m_score AS rfm_total,
    CASE
        WHEN r_score >= 4 AND f_score >= 4 AND m_score >= 4 THEN 'Champions'
        WHEN r_score >= 3 AND f_score >= 3 AND m_score >= 3 THEN 'Loyal Customers'
        WHEN r_score >= 4 AND f_score <= 2 THEN 'New Customers'
        WHEN r_score <= 2 AND f_score >= 3 THEN 'At Risk'
        WHEN r_score <= 2 AND f_score <= 2 THEN 'Lost'
        ELSE 'Potential Loyalists'
    END AS rfm_segment
FROM rfm_scores
ORDER BY rfm_total DESC;


-- ============================================================================
-- 5. COHORT ANALYSIS (Retention by Registration Month)
-- ============================================================================
WITH customer_first AS (
    SELECT
        fs.customer_key,
        DATE_TRUNC('month', MIN(dd.full_date))::DATE AS cohort_month
    FROM fact_sales fs
    JOIN dim_date dd ON fs.date_key = dd.date_key
    GROUP BY fs.customer_key
),
cohort_data AS (
    SELECT
        cf.cohort_month,
        DATE_TRUNC('month', dd.full_date)::DATE AS purchase_month,
        COUNT(DISTINCT fs.customer_key) AS customers
    FROM fact_sales fs
    JOIN dim_date dd ON fs.date_key = dd.date_key
    JOIN customer_first cf ON fs.customer_key = cf.customer_key
    GROUP BY cf.cohort_month, DATE_TRUNC('month', dd.full_date)::DATE
)
SELECT
    cohort_month,
    purchase_month,
    EXTRACT(MONTH FROM AGE(purchase_month, cohort_month))::INT +
    EXTRACT(YEAR FROM AGE(purchase_month, cohort_month))::INT * 12 AS months_since_cohort,
    customers,
    ROUND(customers * 100.0 / FIRST_VALUE(customers) OVER (
        PARTITION BY cohort_month ORDER BY purchase_month
    ), 2) AS retention_pct
FROM cohort_data
ORDER BY cohort_month, purchase_month;


-- ============================================================================
-- 6. PRODUCT AFFINITY (Frequently Co-Purchased Items)
-- ============================================================================
WITH order_products AS (
    SELECT DISTINCT order_number, product_key
    FROM fact_sales
)
SELECT
    dp1.product_name AS product_a,
    dp2.product_name AS product_b,
    COUNT(*) AS co_purchase_count
FROM order_products op1
JOIN order_products op2 ON op1.order_number = op2.order_number
                       AND op1.product_key < op2.product_key
JOIN dim_product dp1 ON op1.product_key = dp1.product_key
JOIN dim_product dp2 ON op2.product_key = dp2.product_key
GROUP BY dp1.product_name, dp2.product_name
HAVING COUNT(*) >= 5
ORDER BY co_purchase_count DESC
LIMIT 20;


-- ============================================================================
-- 7. PARETO ANALYSIS (80/20 Rule)
-- ============================================================================
WITH product_revenue AS (
    SELECT
        dp.product_name,
        dp.category,
        SUM(fs.net_revenue) AS revenue
    FROM fact_sales fs
    JOIN dim_product dp ON fs.product_key = dp.product_key
    GROUP BY dp.product_name, dp.category
),
ranked AS (
    SELECT *,
        SUM(revenue) OVER (ORDER BY revenue DESC) AS running_total,
        SUM(revenue) OVER () AS grand_total,
        ROW_NUMBER() OVER (ORDER BY revenue DESC) AS rank_num,
        COUNT(*) OVER () AS total_products
    FROM product_revenue
)
SELECT
    product_name,
    category,
    revenue,
    ROUND(running_total / grand_total * 100, 2) AS cumulative_pct,
    ROUND(rank_num * 100.0 / total_products, 2) AS product_percentile,
    CASE
        WHEN running_total / grand_total <= 0.80 THEN 'Top 80% Revenue'
        ELSE 'Bottom 20% Revenue'
    END AS pareto_class
FROM ranked
ORDER BY revenue DESC;


-- ============================================================================
-- 8. QUARTERLY PERFORMANCE WITH GROWTH
-- ============================================================================
WITH quarterly AS (
    SELECT
        dd.year,
        dd.quarter,
        SUM(fs.net_revenue) AS revenue,
        SUM(fs.profit) AS profit,
        COUNT(DISTINCT fs.order_number) AS orders
    FROM fact_sales fs
    JOIN dim_date dd ON fs.date_key = dd.date_key
    GROUP BY dd.year, dd.quarter
)
SELECT
    year,
    quarter,
    revenue,
    profit,
    orders,
    LAG(revenue) OVER (ORDER BY year, quarter) AS prev_quarter_revenue,
    ROUND(
        (revenue - LAG(revenue) OVER (ORDER BY year, quarter))
        / NULLIF(LAG(revenue) OVER (ORDER BY year, quarter), 0) * 100, 2
    ) AS qoq_growth_pct
FROM quarterly
ORDER BY year, quarter;
