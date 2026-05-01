-- ============================================================================
-- E-Commerce Data Warehouse — Dashboard Views
-- ============================================================================
-- Pre-built SQL views optimized for dashboard consumption.
-- Database: PostgreSQL
-- ============================================================================

-- ============================================================================
-- 1. Monthly Revenue Trend
-- ============================================================================
CREATE OR REPLACE VIEW vw_monthly_revenue_trend AS
SELECT
    dd.year,
    dd.month_number,
    TRIM(dd.month_name) AS month_name,
    SUM(fs.net_revenue)              AS revenue,
    SUM(fs.profit)                   AS profit,
    COUNT(DISTINCT fs.order_number)  AS orders,
    COUNT(DISTINCT fs.customer_key)  AS customers,
    SUM(fs.quantity)                  AS units_sold,
    ROUND(SUM(fs.net_revenue) / NULLIF(COUNT(DISTINCT fs.order_number), 0), 2) AS aov
FROM fact_sales fs
JOIN dim_date dd ON fs.date_key = dd.date_key
GROUP BY dd.year, dd.month_number, dd.month_name;

-- ============================================================================
-- 2. Category Performance
-- ============================================================================
CREATE OR REPLACE VIEW vw_category_performance AS
SELECT
    dp.category,
    SUM(fs.net_revenue)              AS revenue,
    SUM(fs.profit)                   AS profit,
    SUM(fs.quantity)                  AS units_sold,
    COUNT(DISTINCT fs.order_number)  AS orders,
    ROUND(SUM(fs.profit) / NULLIF(SUM(fs.net_revenue), 0) * 100, 2) AS margin_pct
FROM fact_sales fs
JOIN dim_product dp ON fs.product_key = dp.product_key
GROUP BY dp.category;

-- ============================================================================
-- 3. Geographic Sales
-- ============================================================================
CREATE OR REPLACE VIEW vw_geographic_sales AS
SELECT
    dg.region,
    dg.country,
    SUM(fs.net_revenue)              AS revenue,
    SUM(fs.profit)                   AS profit,
    COUNT(DISTINCT fs.order_number)  AS orders,
    COUNT(DISTINCT fs.customer_key)  AS customers
FROM fact_sales fs
JOIN dim_geography dg ON fs.geography_key = dg.geography_key
GROUP BY dg.region, dg.country;

-- ============================================================================
-- 4. Customer Segments
-- ============================================================================
CREATE OR REPLACE VIEW vw_customer_segments AS
SELECT
    dc.segment,
    COUNT(DISTINCT dc.customer_key)  AS customer_count,
    SUM(fs.net_revenue)              AS revenue,
    SUM(fs.profit)                   AS profit,
    COUNT(DISTINCT fs.order_number)  AS orders,
    ROUND(SUM(fs.net_revenue) / NULLIF(COUNT(DISTINCT dc.customer_key), 0), 2) AS revenue_per_customer
FROM fact_sales fs
JOIN dim_customer dc ON fs.customer_key = dc.customer_key
GROUP BY dc.segment;

-- ============================================================================
-- 5. Top Products
-- ============================================================================
CREATE OR REPLACE VIEW vw_top_products AS
SELECT
    dp.product_name,
    dp.category,
    dp.brand,
    SUM(fs.net_revenue)              AS revenue,
    SUM(fs.quantity)                  AS units_sold,
    SUM(fs.profit)                   AS profit,
    COUNT(DISTINCT fs.order_number)  AS orders
FROM fact_sales fs
JOIN dim_product dp ON fs.product_key = dp.product_key
GROUP BY dp.product_name, dp.category, dp.brand;

-- ============================================================================
-- 6. Daily KPI Summary
-- ============================================================================
CREATE OR REPLACE VIEW vw_daily_kpi_summary AS
SELECT
    dd.full_date,
    dd.day_name,
    dd.is_weekend,
    SUM(fs.net_revenue)              AS revenue,
    SUM(fs.profit)                   AS profit,
    COUNT(DISTINCT fs.order_number)  AS orders,
    COUNT(DISTINCT fs.customer_key)  AS customers,
    SUM(fs.quantity)                  AS units_sold
FROM fact_sales fs
JOIN dim_date dd ON fs.date_key = dd.date_key
GROUP BY dd.full_date, dd.day_name, dd.is_weekend;

-- ============================================================================
-- 7. Payment Method Distribution
-- ============================================================================
CREATE OR REPLACE VIEW vw_payment_distribution AS
SELECT
    dpm.payment_method,
    dpm.payment_provider,
    COUNT(DISTINCT fs.order_number)  AS orders,
    SUM(fs.net_revenue)              AS revenue
FROM fact_sales fs
JOIN dim_payment dpm ON fs.payment_key = dpm.payment_key
GROUP BY dpm.payment_method, dpm.payment_provider;
