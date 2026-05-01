-- ============================================================================
-- E-Commerce Data Warehouse — ETL: Data Quality Checks
-- ============================================================================
-- Validates data integrity, completeness, and reasonability.
-- Database: PostgreSQL
-- ============================================================================

-- ============================================================================
-- 1. REFERENTIAL INTEGRITY — No orphaned facts
-- ============================================================================
-- Check for fact_sales with missing dimension references
SELECT 'Missing date_key'     AS check_name, COUNT(*) AS violations
FROM fact_sales fs LEFT JOIN dim_date dd ON fs.date_key = dd.date_key
WHERE dd.date_key IS NULL

UNION ALL
SELECT 'Missing customer_key', COUNT(*)
FROM fact_sales fs LEFT JOIN dim_customer dc ON fs.customer_key = dc.customer_key
WHERE dc.customer_key IS NULL

UNION ALL
SELECT 'Missing product_key', COUNT(*)
FROM fact_sales fs LEFT JOIN dim_product dp ON fs.product_key = dp.product_key
WHERE dp.product_key IS NULL

UNION ALL
SELECT 'Missing geography_key', COUNT(*)
FROM fact_sales fs LEFT JOIN dim_geography dg ON fs.geography_key = dg.geography_key
WHERE dg.geography_key IS NULL

UNION ALL
SELECT 'Missing payment_key', COUNT(*)
FROM fact_sales fs LEFT JOIN dim_payment dpm ON fs.payment_key = dpm.payment_key
WHERE dpm.payment_key IS NULL;

-- ============================================================================
-- 2. NULL CHECKS — Required fields must not be NULL
-- ============================================================================
SELECT 'NULL quantity'       AS check_name, COUNT(*) AS violations FROM fact_sales WHERE quantity IS NULL
UNION ALL SELECT 'NULL unit_price',     COUNT(*) FROM fact_sales WHERE unit_price IS NULL
UNION ALL SELECT 'NULL gross_revenue',  COUNT(*) FROM fact_sales WHERE gross_revenue IS NULL
UNION ALL SELECT 'NULL net_revenue',    COUNT(*) FROM fact_sales WHERE net_revenue IS NULL
UNION ALL SELECT 'NULL order_number',   COUNT(*) FROM fact_sales WHERE order_number IS NULL;

-- ============================================================================
-- 3. RANGE/REASONABILITY CHECKS
-- ============================================================================
-- Negative values where they shouldn't exist
SELECT 'Negative quantity'     AS check_name, COUNT(*) AS violations FROM fact_sales WHERE quantity < 0
UNION ALL SELECT 'Negative unit_price',   COUNT(*) FROM fact_sales WHERE unit_price < 0
UNION ALL SELECT 'Negative gross_revenue',COUNT(*) FROM fact_sales WHERE gross_revenue < 0
UNION ALL SELECT 'Zero unit_price',       COUNT(*) FROM fact_sales WHERE unit_price = 0;

-- ============================================================================
-- 4. CALCULATION CONSISTENCY
-- ============================================================================
-- Verify gross_revenue = quantity * unit_price
SELECT 'Gross revenue mismatch' AS check_name, COUNT(*) AS violations
FROM fact_sales
WHERE ABS(gross_revenue - (quantity * unit_price)) > 0.01;

-- Verify net_revenue = gross_revenue - discount_amount
SELECT 'Net revenue mismatch' AS check_name, COUNT(*) AS violations
FROM fact_sales
WHERE ABS(net_revenue - (gross_revenue - discount_amount)) > 0.01;

-- Verify cost_of_goods = quantity * unit_cost
SELECT 'COGS mismatch' AS check_name, COUNT(*) AS violations
FROM fact_sales
WHERE ABS(cost_of_goods - (quantity * unit_cost)) > 0.01;

-- ============================================================================
-- 5. DUPLICATE CHECK
-- ============================================================================
SELECT 'Duplicate order lines' AS check_name, COUNT(*) AS violations
FROM (
    SELECT order_number, order_line_number, COUNT(*) AS cnt
    FROM fact_sales
    GROUP BY order_number, order_line_number
    HAVING COUNT(*) > 1
) dupes;

-- ============================================================================
-- 6. ROW COUNT RECONCILIATION
-- ============================================================================
SELECT
    'Staging order items' AS source,
    COUNT(*) AS rows
FROM stg_order_items soi
JOIN stg_orders so ON soi.order_id = so.order_id
WHERE so.order_status = 'Completed'

UNION ALL
SELECT 'Fact sales loaded', COUNT(*)
FROM fact_sales;

-- ============================================================================
-- 7. DIMENSION COVERAGE
-- ============================================================================
-- Ensure all customer segments are represented
SELECT 'Customer segments' AS check_name, segment, COUNT(*) AS customers
FROM dim_customer WHERE is_current = TRUE
GROUP BY segment ORDER BY segment;

-- Ensure all product categories are represented
SELECT 'Product categories' AS check_name, category, COUNT(*) AS products
FROM dim_product
GROUP BY category ORDER BY category;

-- ============================================================================
-- SUMMARY: All checks should show 0 violations
-- ============================================================================
