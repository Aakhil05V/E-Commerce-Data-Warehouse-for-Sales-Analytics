-- ============================================================================
-- E-Commerce Data Warehouse — ETL: Transform Dimensions
-- ============================================================================
-- Populates dimension tables from staging data.
-- Database: PostgreSQL
-- ============================================================================

-- ============================================================================
-- 1. Populate dim_date (2020–2030 calendar)
-- ============================================================================
INSERT INTO dim_date (date_key, full_date, day_of_month, day_name, day_of_week,
    day_of_year, week_of_year, month_number, month_name, quarter, year,
    fiscal_quarter, is_weekend, is_holiday, season)
SELECT
    TO_CHAR(d, 'YYYYMMDD')::INT                          AS date_key,
    d                                                      AS full_date,
    EXTRACT(DAY FROM d)::INT                               AS day_of_month,
    TO_CHAR(d, 'Day')                                      AS day_name,
    EXTRACT(ISODOW FROM d)::INT                            AS day_of_week,
    EXTRACT(DOY FROM d)::INT                               AS day_of_year,
    EXTRACT(WEEK FROM d)::INT                              AS week_of_year,
    EXTRACT(MONTH FROM d)::INT                             AS month_number,
    TO_CHAR(d, 'Month')                                    AS month_name,
    EXTRACT(QUARTER FROM d)::INT                           AS quarter,
    EXTRACT(YEAR FROM d)::INT                              AS year,
    'FY' || SUBSTRING(EXTRACT(YEAR FROM d)::TEXT FROM 3)
        || '-Q' || EXTRACT(QUARTER FROM d)::TEXT           AS fiscal_quarter,
    CASE WHEN EXTRACT(ISODOW FROM d) IN (6, 7) THEN TRUE ELSE FALSE END AS is_weekend,
    FALSE                                                  AS is_holiday,
    CASE
        WHEN EXTRACT(MONTH FROM d) IN (3,4,5) THEN 'Spring'
        WHEN EXTRACT(MONTH FROM d) IN (6,7,8) THEN 'Summer'
        WHEN EXTRACT(MONTH FROM d) IN (9,10,11) THEN 'Autumn'
        ELSE 'Winter'
    END                                                    AS season
FROM generate_series('2020-01-01'::DATE, '2030-12-31'::DATE, '1 day'::INTERVAL) AS d
ON CONFLICT (date_key) DO NOTHING;

-- ============================================================================
-- 2. Populate dim_customer (SCD Type 2 — initial load)
-- ============================================================================
INSERT INTO dim_customer (customer_id, first_name, last_name, email, phone,
    segment, city, state, country, registration_date, valid_from, valid_to, is_current)
SELECT
    s.customer_id,
    TRIM(s.first_name),
    TRIM(s.last_name),
    LOWER(TRIM(s.email)),
    s.phone,
    s.segment,
    s.city,
    s.state,
    s.country,
    s.registration_date,
    CURRENT_DATE        AS valid_from,
    NULL                AS valid_to,
    TRUE                AS is_current
FROM stg_customers s
WHERE NOT EXISTS (
    SELECT 1 FROM dim_customer dc
    WHERE dc.customer_id = s.customer_id AND dc.is_current = TRUE
);

-- ============================================================================
-- 3. Populate dim_product (SCD Type 1 — upsert)
-- ============================================================================
INSERT INTO dim_product (product_id, product_name, category, subcategory, brand,
    unit_cost, unit_price, size, color, weight_kg, is_active)
SELECT
    s.product_id,
    TRIM(s.product_name),
    TRIM(s.category),
    TRIM(s.subcategory),
    TRIM(s.brand),
    s.unit_cost,
    s.unit_price,
    s.size,
    s.color,
    s.weight_kg,
    s.is_active
FROM stg_products s
WHERE NOT EXISTS (
    SELECT 1 FROM dim_product dp WHERE dp.product_id = s.product_id
);

-- Update existing products (SCD Type 1)
UPDATE dim_product dp SET
    product_name = TRIM(s.product_name),
    category     = TRIM(s.category),
    subcategory  = TRIM(s.subcategory),
    brand        = TRIM(s.brand),
    unit_cost    = s.unit_cost,
    unit_price   = s.unit_price,
    size         = s.size,
    color        = s.color,
    weight_kg    = s.weight_kg,
    is_active    = s.is_active
FROM stg_products s
WHERE dp.product_id = s.product_id;

-- ============================================================================
-- 4. Populate dim_promotion (SCD Type 1)
-- ============================================================================
INSERT INTO dim_promotion (promotion_id, promotion_name, promotion_type,
    discount_percent, discount_amount, start_date, end_date, is_active)
SELECT
    s.promotion_id,
    TRIM(s.promotion_name),
    s.promotion_type,
    s.discount_percent,
    s.discount_amount,
    s.start_date,
    s.end_date,
    CASE WHEN CURRENT_DATE BETWEEN s.start_date AND s.end_date THEN TRUE ELSE FALSE END
FROM stg_promotions s
WHERE NOT EXISTS (
    SELECT 1 FROM dim_promotion dp WHERE dp.promotion_id = s.promotion_id
);

-- ============================================================================
-- 5. Populate dim_geography (distinct locations from orders)
-- ============================================================================
INSERT INTO dim_geography (city, state, country, region, postal_code, continent)
SELECT DISTINCT
    COALESCE(o.shipping_address_city, 'Unknown'),
    o.shipping_address_state,
    o.shipping_address_country,
    CASE
        WHEN o.shipping_address_country IN ('United States','Canada','Mexico') THEN 'North America'
        WHEN o.shipping_address_country IN ('United Kingdom','Germany','France','Italy','Spain','Netherlands') THEN 'Europe'
        WHEN o.shipping_address_country IN ('Japan','China','India','South Korea','Australia','Singapore') THEN 'Asia-Pacific'
        WHEN o.shipping_address_country IN ('Brazil','Argentina','Colombia') THEN 'South America'
        ELSE 'Other'
    END AS region,
    o.shipping_address_postal,
    CASE
        WHEN o.shipping_address_country IN ('United States','Canada','Mexico') THEN 'North America'
        WHEN o.shipping_address_country IN ('Brazil','Argentina','Colombia') THEN 'South America'
        WHEN o.shipping_address_country IN ('United Kingdom','Germany','France','Italy','Spain','Netherlands') THEN 'Europe'
        WHEN o.shipping_address_country IN ('Japan','China','South Korea','India','Singapore') THEN 'Asia'
        WHEN o.shipping_address_country = 'Australia' THEN 'Oceania'
        ELSE 'Other'
    END AS continent
FROM stg_orders o
WHERE NOT EXISTS (
    SELECT 1 FROM dim_geography dg
    WHERE dg.city = COALESCE(o.shipping_address_city, 'Unknown')
      AND dg.country = o.shipping_address_country
      AND COALESCE(dg.postal_code,'') = COALESCE(o.shipping_address_postal,'')
);

-- ============================================================================
-- 6. Populate dim_payment (distinct payment methods)
-- ============================================================================
INSERT INTO dim_payment (payment_method, payment_provider, card_type)
SELECT DISTINCT
    o.payment_method,
    o.payment_provider,
    CASE
        WHEN o.payment_method = 'Credit Card' THEN
            CASE o.payment_provider
                WHEN 'Visa' THEN 'Credit'
                WHEN 'Mastercard' THEN 'Credit'
                WHEN 'Amex' THEN 'Credit'
                ELSE 'Credit'
            END
        WHEN o.payment_method = 'Debit Card' THEN 'Debit'
        ELSE NULL
    END
FROM stg_orders o
WHERE NOT EXISTS (
    SELECT 1 FROM dim_payment dpm
    WHERE dpm.payment_method = o.payment_method
      AND COALESCE(dpm.payment_provider,'') = COALESCE(o.payment_provider,'')
);

-- ============================================================================
-- Verification: Dimension row counts
-- ============================================================================
SELECT 'dim_date'      AS dim_table, COUNT(*) AS rows FROM dim_date
UNION ALL SELECT 'dim_customer',   COUNT(*) FROM dim_customer
UNION ALL SELECT 'dim_product',    COUNT(*) FROM dim_product
UNION ALL SELECT 'dim_promotion',  COUNT(*) FROM dim_promotion
UNION ALL SELECT 'dim_geography',  COUNT(*) FROM dim_geography
UNION ALL SELECT 'dim_payment',    COUNT(*) FROM dim_payment
ORDER BY dim_table;
