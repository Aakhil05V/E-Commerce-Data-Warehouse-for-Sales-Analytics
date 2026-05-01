-- ============================================================================
-- E-Commerce Data Warehouse — Staging Tables
-- ============================================================================
-- Purpose:  Raw data landing zone before star schema transformation.
-- Database: PostgreSQL
-- ============================================================================

DROP TABLE IF EXISTS stg_order_items CASCADE;
DROP TABLE IF EXISTS stg_orders CASCADE;
DROP TABLE IF EXISTS stg_customers CASCADE;
DROP TABLE IF EXISTS stg_products CASCADE;
DROP TABLE IF EXISTS stg_promotions CASCADE;

-- 1. Orders Header
CREATE TABLE stg_orders (
    order_id                VARCHAR(50)     NOT NULL,
    customer_id             VARCHAR(50)     NOT NULL,
    order_date              DATE            NOT NULL,
    order_status            VARCHAR(20)     NOT NULL,
    payment_method          VARCHAR(30)     NOT NULL,
    payment_provider        VARCHAR(30),
    shipping_address_city   VARCHAR(100),
    shipping_address_state  VARCHAR(100),
    shipping_address_country VARCHAR(50)    NOT NULL,
    shipping_address_postal VARCHAR(20),
    promotion_id            VARCHAR(50),
    loaded_at               TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT pk_stg_orders PRIMARY KEY (order_id)
);

-- 2. Order Line Items
CREATE TABLE stg_order_items (
    order_id        VARCHAR(50)     NOT NULL,
    line_number     INT             NOT NULL,
    product_id      VARCHAR(50)     NOT NULL,
    quantity        INT             NOT NULL,
    unit_price      DECIMAL(12,2)   NOT NULL,
    discount_amount DECIMAL(12,2)   NOT NULL DEFAULT 0,
    tax_amount      DECIMAL(12,2)   NOT NULL DEFAULT 0,
    shipping_cost   DECIMAL(12,2)   NOT NULL DEFAULT 0,
    loaded_at       TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT pk_stg_order_items PRIMARY KEY (order_id, line_number),
    CONSTRAINT fk_stg_oi_order FOREIGN KEY (order_id) REFERENCES stg_orders(order_id)
);

-- 3. Customers
CREATE TABLE stg_customers (
    customer_id       VARCHAR(50)   NOT NULL,
    first_name        VARCHAR(100)  NOT NULL,
    last_name         VARCHAR(100)  NOT NULL,
    email             VARCHAR(255)  NOT NULL,
    phone             VARCHAR(30),
    segment           VARCHAR(30)   NOT NULL,
    city              VARCHAR(100),
    state             VARCHAR(100),
    country           VARCHAR(50)   NOT NULL,
    registration_date DATE          NOT NULL,
    loaded_at         TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT pk_stg_customers PRIMARY KEY (customer_id)
);

-- 4. Products
CREATE TABLE stg_products (
    product_id   VARCHAR(50)   NOT NULL,
    product_name VARCHAR(255)  NOT NULL,
    category     VARCHAR(100)  NOT NULL,
    subcategory  VARCHAR(100)  NOT NULL,
    brand        VARCHAR(100)  NOT NULL,
    unit_cost    DECIMAL(12,2) NOT NULL,
    unit_price   DECIMAL(12,2) NOT NULL,
    size         VARCHAR(30),
    color        VARCHAR(30),
    weight_kg    DECIMAL(8,2),
    is_active    BOOLEAN       NOT NULL DEFAULT TRUE,
    loaded_at    TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT pk_stg_products PRIMARY KEY (product_id)
);

-- 5. Promotions
CREATE TABLE stg_promotions (
    promotion_id     VARCHAR(50)   NOT NULL,
    promotion_name   VARCHAR(255)  NOT NULL,
    promotion_type   VARCHAR(50)   NOT NULL,
    discount_percent DECIMAL(5,2),
    discount_amount  DECIMAL(12,2),
    start_date       DATE          NOT NULL,
    end_date         DATE          NOT NULL,
    loaded_at        TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT pk_stg_promotions PRIMARY KEY (promotion_id)
);
