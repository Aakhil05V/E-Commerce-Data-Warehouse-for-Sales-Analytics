-- ============================================================================
-- E-Commerce Data Warehouse — ETL: Transform Facts
-- ============================================================================
-- Populates fact tables by joining staging with dimension tables
-- to resolve surrogate keys and calculate derived measures.
-- Database: PostgreSQL
-- ============================================================================

-- ============================================================================
-- 1. Populate fact_sales
-- ============================================================================
-- Only load completed orders (exclude Cancelled/Pending)
INSERT INTO fact_sales (
    date_key, customer_key, product_key, promotion_key,
    geography_key, payment_key, order_number, order_line_number,
    quantity, unit_price, unit_cost, discount_amount,
    tax_amount, shipping_cost, gross_revenue, net_revenue,
    cost_of_goods, profit
)
SELECT
    dd.date_key,
    dc.customer_key,
    dp.product_key,
    COALESCE(dpr.promotion_key, (SELECT promotion_key FROM dim_promotion WHERE promotion_id = 'NO_PROMO' LIMIT 1)),
    dg.geography_key,
    dpm.payment_key,
    so.order_id                                           AS order_number,
    soi.line_number                                       AS order_line_number,
    soi.quantity,
    soi.unit_price,
    dp.unit_cost,
    soi.discount_amount,
    soi.tax_amount,
    soi.shipping_cost,
    (soi.quantity * soi.unit_price)                        AS gross_revenue,
    (soi.quantity * soi.unit_price) - soi.discount_amount AS net_revenue,
    (soi.quantity * dp.unit_cost)                          AS cost_of_goods,
    ((soi.quantity * soi.unit_price) - soi.discount_amount)
        - (soi.quantity * dp.unit_cost)
        - soi.tax_amount
        - soi.shipping_cost                               AS profit
FROM stg_order_items soi
JOIN stg_orders so        ON soi.order_id = so.order_id
JOIN dim_date dd          ON so.order_date = dd.full_date
JOIN dim_customer dc      ON so.customer_id = dc.customer_id AND dc.is_current = TRUE
JOIN dim_product dp       ON soi.product_id = dp.product_id
LEFT JOIN dim_promotion dpr ON so.promotion_id = dpr.promotion_id
JOIN dim_geography dg     ON COALESCE(so.shipping_address_city, 'Unknown') = dg.city
                          AND so.shipping_address_country = dg.country
JOIN dim_payment dpm      ON so.payment_method = dpm.payment_method
                          AND COALESCE(so.payment_provider,'') = COALESCE(dpm.payment_provider,'')
WHERE so.order_status = 'Completed'
  AND NOT EXISTS (
    SELECT 1 FROM fact_sales fs
    WHERE fs.order_number = so.order_id
      AND fs.order_line_number = soi.line_number
);

-- ============================================================================
-- 2. Populate fact_daily_sales_snapshot
-- ============================================================================
-- Aggregate fact_sales into daily snapshots per product
INSERT INTO fact_daily_sales_snapshot (
    date_key, product_key, total_quantity, total_revenue,
    total_cost, total_profit, total_orders, avg_order_value, total_customers
)
SELECT
    fs.date_key,
    fs.product_key,
    SUM(fs.quantity)                                 AS total_quantity,
    SUM(fs.net_revenue)                              AS total_revenue,
    SUM(fs.cost_of_goods)                            AS total_cost,
    SUM(fs.profit)                                   AS total_profit,
    COUNT(DISTINCT fs.order_number)                  AS total_orders,
    CASE
        WHEN COUNT(DISTINCT fs.order_number) > 0
        THEN SUM(fs.net_revenue) / COUNT(DISTINCT fs.order_number)
        ELSE 0
    END                                              AS avg_order_value,
    COUNT(DISTINCT fs.customer_key)                  AS total_customers
FROM fact_sales fs
GROUP BY fs.date_key, fs.product_key
ON CONFLICT (date_key, product_key) DO UPDATE SET
    total_quantity  = EXCLUDED.total_quantity,
    total_revenue   = EXCLUDED.total_revenue,
    total_cost      = EXCLUDED.total_cost,
    total_profit    = EXCLUDED.total_profit,
    total_orders    = EXCLUDED.total_orders,
    avg_order_value = EXCLUDED.avg_order_value,
    total_customers = EXCLUDED.total_customers;

-- ============================================================================
-- Verification
-- ============================================================================
SELECT 'fact_sales'               AS table_name, COUNT(*) AS rows FROM fact_sales
UNION ALL
SELECT 'fact_daily_sales_snapshot', COUNT(*) FROM fact_daily_sales_snapshot
ORDER BY table_name;
