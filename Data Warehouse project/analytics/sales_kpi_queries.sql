-- ============================================================================
-- E-Commerce Data Warehouse — Sales KPI Queries
-- ============================================================================
-- Core analytical queries for key performance indicators.
-- Database: PostgreSQL
-- ============================================================================

-- ============================================================================
-- 1. EXECUTIVE SUMMARY KPIs
-- ============================================================================
-- Total Revenue, Orders, AOV, Customers, Profit Margin
SELECT
    SUM(net_revenue)                                        AS total_revenue,
    SUM(profit)                                             AS total_profit,
    COUNT(DISTINCT order_number)                            AS total_orders,
    COUNT(*)                                                AS total_line_items,
    SUM(quantity)                                           AS total_units_sold,
    COUNT(DISTINCT customer_key)                            AS unique_customers,
    ROUND(SUM(net_revenue) / NULLIF(COUNT(DISTINCT order_number), 0), 2) AS avg_order_value,
    ROUND(SUM(profit) / NULLIF(SUM(net_revenue), 0) * 100, 2) AS profit_margin_pct,
    ROUND(SUM(discount_amount), 2)                          AS total_discounts,
    ROUND(SUM(discount_amount) / NULLIF(SUM(gross_revenue), 0) * 100, 2) AS discount_rate_pct
FROM fact_sales;


-- ============================================================================
-- 2. MONTHLY REVENUE TREND
-- ============================================================================
SELECT
    dd.year,
    dd.month_number,
    dd.month_name,
    SUM(fs.net_revenue)                    AS monthly_revenue,
    SUM(fs.profit)                         AS monthly_profit,
    COUNT(DISTINCT fs.order_number)        AS monthly_orders,
    COUNT(DISTINCT fs.customer_key)        AS monthly_customers,
    ROUND(SUM(fs.net_revenue) / NULLIF(COUNT(DISTINCT fs.order_number), 0), 2) AS aov
FROM fact_sales fs
JOIN dim_date dd ON fs.date_key = dd.date_key
GROUP BY dd.year, dd.month_number, dd.month_name
ORDER BY dd.year, dd.month_number;


-- ============================================================================
-- 3. REVENUE BY CATEGORY
-- ============================================================================
SELECT
    dp.category,
    SUM(fs.net_revenue)                    AS category_revenue,
    SUM(fs.profit)                         AS category_profit,
    SUM(fs.quantity)                        AS units_sold,
    COUNT(DISTINCT fs.order_number)        AS order_count,
    ROUND(SUM(fs.profit) / NULLIF(SUM(fs.net_revenue), 0) * 100, 2) AS margin_pct,
    ROUND(SUM(fs.net_revenue) * 100.0 / NULLIF((SELECT SUM(net_revenue) FROM fact_sales), 0), 2) AS revenue_share_pct
FROM fact_sales fs
JOIN dim_product dp ON fs.product_key = dp.product_key
GROUP BY dp.category
ORDER BY category_revenue DESC;


-- ============================================================================
-- 4. TOP 10 PRODUCTS BY REVENUE
-- ============================================================================
SELECT
    dp.product_name,
    dp.category,
    dp.brand,
    SUM(fs.net_revenue)              AS product_revenue,
    SUM(fs.quantity)                  AS units_sold,
    SUM(fs.profit)                   AS product_profit,
    COUNT(DISTINCT fs.order_number)  AS order_count
FROM fact_sales fs
JOIN dim_product dp ON fs.product_key = dp.product_key
GROUP BY dp.product_name, dp.category, dp.brand
ORDER BY product_revenue DESC
LIMIT 10;


-- ============================================================================
-- 5. REVENUE BY REGION / COUNTRY
-- ============================================================================
SELECT
    dg.region,
    dg.country,
    SUM(fs.net_revenue)              AS country_revenue,
    SUM(fs.profit)                   AS country_profit,
    COUNT(DISTINCT fs.order_number)  AS order_count,
    COUNT(DISTINCT fs.customer_key)  AS customer_count
FROM fact_sales fs
JOIN dim_geography dg ON fs.geography_key = dg.geography_key
GROUP BY dg.region, dg.country
ORDER BY country_revenue DESC;


-- ============================================================================
-- 6. CUSTOMER SEGMENT PERFORMANCE
-- ============================================================================
SELECT
    dc.segment,
    COUNT(DISTINCT dc.customer_key)                        AS customer_count,
    SUM(fs.net_revenue)                                    AS segment_revenue,
    SUM(fs.profit)                                         AS segment_profit,
    COUNT(DISTINCT fs.order_number)                        AS total_orders,
    ROUND(SUM(fs.net_revenue) / NULLIF(COUNT(DISTINCT dc.customer_key), 0), 2) AS revenue_per_customer,
    ROUND(SUM(fs.net_revenue) / NULLIF(COUNT(DISTINCT fs.order_number), 0), 2) AS aov
FROM fact_sales fs
JOIN dim_customer dc ON fs.customer_key = dc.customer_key
GROUP BY dc.segment
ORDER BY segment_revenue DESC;


-- ============================================================================
-- 7. PAYMENT METHOD DISTRIBUTION
-- ============================================================================
SELECT
    dpm.payment_method,
    dpm.payment_provider,
    COUNT(DISTINCT fs.order_number)        AS order_count,
    SUM(fs.net_revenue)                    AS total_revenue,
    ROUND(COUNT(DISTINCT fs.order_number) * 100.0 /
        NULLIF((SELECT COUNT(DISTINCT order_number) FROM fact_sales), 0), 2) AS pct_of_orders
FROM fact_sales fs
JOIN dim_payment dpm ON fs.payment_key = dpm.payment_key
GROUP BY dpm.payment_method, dpm.payment_provider
ORDER BY order_count DESC;


-- ============================================================================
-- 8. TOP 10 BRANDS BY REVENUE
-- ============================================================================
SELECT
    dp.brand,
    dp.category,
    SUM(fs.net_revenue)     AS brand_revenue,
    SUM(fs.quantity)         AS units_sold,
    COUNT(DISTINCT dp.product_key) AS product_count
FROM fact_sales fs
JOIN dim_product dp ON fs.product_key = dp.product_key
GROUP BY dp.brand, dp.category
ORDER BY brand_revenue DESC
LIMIT 10;


-- ============================================================================
-- 9. DAILY ORDER VOLUME (Last 30 days pattern)
-- ============================================================================
SELECT
    dd.full_date,
    dd.day_name,
    dd.is_weekend,
    COUNT(DISTINCT fs.order_number) AS daily_orders,
    SUM(fs.net_revenue)             AS daily_revenue
FROM fact_sales fs
JOIN dim_date dd ON fs.date_key = dd.date_key
GROUP BY dd.full_date, dd.day_name, dd.is_weekend
ORDER BY dd.full_date DESC
LIMIT 30;


-- ============================================================================
-- 10. PROMOTION EFFECTIVENESS
-- ============================================================================
SELECT
    dpr.promotion_name,
    dpr.promotion_type,
    dpr.discount_percent,
    COUNT(DISTINCT fs.order_number) AS promo_orders,
    SUM(fs.net_revenue)             AS promo_revenue,
    SUM(fs.discount_amount)         AS total_discount_given,
    ROUND(SUM(fs.net_revenue) / NULLIF(SUM(fs.discount_amount), 0), 2) AS revenue_per_discount_dollar
FROM fact_sales fs
JOIN dim_promotion dpr ON fs.promotion_key = dpr.promotion_key
WHERE dpr.promotion_id != 'NO_PROMO'
GROUP BY dpr.promotion_name, dpr.promotion_type, dpr.discount_percent
ORDER BY promo_revenue DESC;
