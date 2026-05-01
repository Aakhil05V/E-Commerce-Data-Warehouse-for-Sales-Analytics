-- ============================================================================
-- E-Commerce Data Warehouse — Dimension Tables
-- ============================================================================
-- Star schema dimension tables with surrogate keys.
-- Database: PostgreSQL
-- ============================================================================

DROP TABLE IF EXISTS dim_date CASCADE;
DROP TABLE IF EXISTS dim_customer CASCADE;
DROP TABLE IF EXISTS dim_product CASCADE;
DROP TABLE IF EXISTS dim_promotion CASCADE;
DROP TABLE IF EXISTS dim_geography CASCADE;
DROP TABLE IF EXISTS dim_payment CASCADE;

-- 1. Date Dimension (pre-populated calendar)
CREATE TABLE dim_date (
    date_key       INT          NOT NULL,
    full_date      DATE         NOT NULL,
    day_of_month   INT          NOT NULL,
    day_name       VARCHAR(10)  NOT NULL,
    day_of_week    INT          NOT NULL,
    day_of_year    INT          NOT NULL,
    week_of_year   INT          NOT NULL,
    month_number   INT          NOT NULL,
    month_name     VARCHAR(10)  NOT NULL,
    quarter        INT          NOT NULL,
    year           INT          NOT NULL,
    fiscal_quarter VARCHAR(10)  NOT NULL,
    is_weekend     BOOLEAN      NOT NULL,
    is_holiday     BOOLEAN      NOT NULL DEFAULT FALSE,
    season         VARCHAR(10)  NOT NULL,
    CONSTRAINT pk_dim_date PRIMARY KEY (date_key)
);

-- 2. Customer Dimension (SCD Type 2)
CREATE TABLE dim_customer (
    customer_key      SERIAL       NOT NULL,
    customer_id       VARCHAR(50)  NOT NULL,
    first_name        VARCHAR(100) NOT NULL,
    last_name         VARCHAR(100) NOT NULL,
    email             VARCHAR(255) NOT NULL,
    phone             VARCHAR(30),
    segment           VARCHAR(30)  NOT NULL,
    city              VARCHAR(100),
    state             VARCHAR(100),
    country           VARCHAR(50)  NOT NULL,
    registration_date DATE         NOT NULL,
    valid_from        DATE         NOT NULL,
    valid_to          DATE,
    is_current        BOOLEAN      NOT NULL DEFAULT TRUE,
    CONSTRAINT pk_dim_customer PRIMARY KEY (customer_key)
);

-- 3. Product Dimension
CREATE TABLE dim_product (
    product_key  SERIAL       NOT NULL,
    product_id   VARCHAR(50)  NOT NULL,
    product_name VARCHAR(255) NOT NULL,
    category     VARCHAR(100) NOT NULL,
    subcategory  VARCHAR(100) NOT NULL,
    brand        VARCHAR(100) NOT NULL,
    unit_cost    DECIMAL(12,2) NOT NULL,
    unit_price   DECIMAL(12,2) NOT NULL,
    size         VARCHAR(30),
    color        VARCHAR(30),
    weight_kg    DECIMAL(8,2),
    is_active    BOOLEAN      NOT NULL DEFAULT TRUE,
    CONSTRAINT pk_dim_product PRIMARY KEY (product_key)
);

-- 4. Promotion Dimension
CREATE TABLE dim_promotion (
    promotion_key    SERIAL       NOT NULL,
    promotion_id     VARCHAR(50)  NOT NULL,
    promotion_name   VARCHAR(255) NOT NULL,
    promotion_type   VARCHAR(50)  NOT NULL,
    discount_percent DECIMAL(5,2),
    discount_amount  DECIMAL(12,2),
    start_date       DATE         NOT NULL,
    end_date         DATE         NOT NULL,
    is_active        BOOLEAN      NOT NULL DEFAULT TRUE,
    CONSTRAINT pk_dim_promotion PRIMARY KEY (promotion_key)
);

-- 5. Geography Dimension
CREATE TABLE dim_geography (
    geography_key SERIAL      NOT NULL,
    city          VARCHAR(100) NOT NULL,
    state         VARCHAR(100),
    country       VARCHAR(50)  NOT NULL,
    region        VARCHAR(50)  NOT NULL,
    postal_code   VARCHAR(20),
    continent     VARCHAR(30)  NOT NULL,
    CONSTRAINT pk_dim_geography PRIMARY KEY (geography_key)
);

-- 6. Payment Dimension
CREATE TABLE dim_payment (
    payment_key      SERIAL      NOT NULL,
    payment_method   VARCHAR(30) NOT NULL,
    payment_provider VARCHAR(30),
    card_type        VARCHAR(20),
    CONSTRAINT pk_dim_payment PRIMARY KEY (payment_key)
);

-- Add a "No Promotion" default row for orders without promotions
INSERT INTO dim_promotion (promotion_id, promotion_name, promotion_type, discount_percent, discount_amount, start_date, end_date, is_active)
VALUES ('NO_PROMO', 'No Promotion', 'None', 0, 0, '1900-01-01', '9999-12-31', TRUE);
