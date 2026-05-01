-- ============================================================================
-- E-Commerce Data Warehouse — ETL: Load Staging
-- ============================================================================
-- Loads raw CSV data into staging tables using COPY commands.
-- Adjust file paths to match your environment.
-- Database: PostgreSQL
-- ============================================================================

-- Clear staging tables (truncate-and-reload strategy)
TRUNCATE TABLE stg_order_items CASCADE;
TRUNCATE TABLE stg_orders CASCADE;
TRUNCATE TABLE stg_customers CASCADE;
TRUNCATE TABLE stg_products CASCADE;
TRUNCATE TABLE stg_promotions CASCADE;

-- ============================================================================
-- Load Customers
-- ============================================================================
COPY stg_customers (
    customer_id, first_name, last_name, email, phone,
    segment, city, state, country, registration_date
)
FROM '/path/to/data/raw_customers.csv'
WITH (FORMAT csv, HEADER true, DELIMITER ',', QUOTE '"');

-- ============================================================================
-- Load Products
-- ============================================================================
COPY stg_products (
    product_id, product_name, category, subcategory, brand,
    unit_cost, unit_price, size, color, weight_kg, is_active
)
FROM '/path/to/data/raw_products.csv'
WITH (FORMAT csv, HEADER true, DELIMITER ',', QUOTE '"');

-- ============================================================================
-- Load Promotions
-- ============================================================================
COPY stg_promotions (
    promotion_id, promotion_name, promotion_type,
    discount_percent, discount_amount, start_date, end_date
)
FROM '/path/to/data/raw_promotions.csv'
WITH (FORMAT csv, HEADER true, DELIMITER ',', QUOTE '"');

-- ============================================================================
-- Load Orders (Headers)
-- ============================================================================
COPY stg_orders (
    order_id, customer_id, order_date, order_status,
    payment_method, payment_provider,
    shipping_address_city, shipping_address_state,
    shipping_address_country, shipping_address_postal,
    promotion_id
)
FROM '/path/to/data/raw_orders.csv'
WITH (FORMAT csv, HEADER true, DELIMITER ',', QUOTE '"');

-- ============================================================================
-- Load Order Items
-- ============================================================================
COPY stg_order_items (
    order_id, line_number, product_id, quantity,
    unit_price, discount_amount, tax_amount, shipping_cost
)
FROM '/path/to/data/raw_order_items.csv'
WITH (FORMAT csv, HEADER true, DELIMITER ',', QUOTE '"');

-- ============================================================================
-- Verification: Row counts after load
-- ============================================================================
SELECT 'stg_customers'   AS table_name, COUNT(*) AS row_count FROM stg_customers
UNION ALL
SELECT 'stg_products',    COUNT(*) FROM stg_products
UNION ALL
SELECT 'stg_promotions',  COUNT(*) FROM stg_promotions
UNION ALL
SELECT 'stg_orders',      COUNT(*) FROM stg_orders
UNION ALL
SELECT 'stg_order_items', COUNT(*) FROM stg_order_items
ORDER BY table_name;
