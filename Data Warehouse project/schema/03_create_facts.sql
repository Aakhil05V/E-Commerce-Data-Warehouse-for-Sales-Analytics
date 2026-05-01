-- ============================================================================
-- E-Commerce Data Warehouse — Fact Tables
-- ============================================================================
-- Central fact tables for the star schema.
-- Database: PostgreSQL
-- ============================================================================

DROP TABLE IF EXISTS fact_sales CASCADE;
DROP TABLE IF EXISTS fact_daily_sales_snapshot CASCADE;

-- 1. Transaction Fact Table (Grain: one row per order line item)
CREATE TABLE fact_sales (
    sale_key          SERIAL        NOT NULL,
    date_key          INT           NOT NULL,
    customer_key      INT           NOT NULL,
    product_key       INT           NOT NULL,
    promotion_key     INT,
    geography_key     INT           NOT NULL,
    payment_key       INT           NOT NULL,
    order_number      VARCHAR(50)   NOT NULL,
    order_line_number INT           NOT NULL,
    quantity          INT           NOT NULL,
    unit_price        DECIMAL(12,2) NOT NULL,
    unit_cost         DECIMAL(12,2) NOT NULL,
    discount_amount   DECIMAL(12,2) NOT NULL DEFAULT 0,
    tax_amount        DECIMAL(12,2) NOT NULL DEFAULT 0,
    shipping_cost     DECIMAL(12,2) NOT NULL DEFAULT 0,
    gross_revenue     DECIMAL(12,2) NOT NULL,
    net_revenue       DECIMAL(12,2) NOT NULL,
    cost_of_goods     DECIMAL(12,2) NOT NULL,
    profit            DECIMAL(12,2) NOT NULL,
    created_at        TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT pk_fact_sales PRIMARY KEY (sale_key),
    CONSTRAINT fk_fs_date FOREIGN KEY (date_key) REFERENCES dim_date(date_key),
    CONSTRAINT fk_fs_customer FOREIGN KEY (customer_key) REFERENCES dim_customer(customer_key),
    CONSTRAINT fk_fs_product FOREIGN KEY (product_key) REFERENCES dim_product(product_key),
    CONSTRAINT fk_fs_promotion FOREIGN KEY (promotion_key) REFERENCES dim_promotion(promotion_key),
    CONSTRAINT fk_fs_geography FOREIGN KEY (geography_key) REFERENCES dim_geography(geography_key),
    CONSTRAINT fk_fs_payment FOREIGN KEY (payment_key) REFERENCES dim_payment(payment_key)
);

-- 2. Periodic Snapshot Fact Table (Grain: one row per product per day)
CREATE TABLE fact_daily_sales_snapshot (
    snapshot_key    SERIAL        NOT NULL,
    date_key        INT           NOT NULL,
    product_key     INT           NOT NULL,
    total_quantity  INT           NOT NULL DEFAULT 0,
    total_revenue   DECIMAL(12,2) NOT NULL DEFAULT 0,
    total_cost      DECIMAL(12,2) NOT NULL DEFAULT 0,
    total_profit    DECIMAL(12,2) NOT NULL DEFAULT 0,
    total_orders    INT           NOT NULL DEFAULT 0,
    avg_order_value DECIMAL(12,2) NOT NULL DEFAULT 0,
    total_customers INT           NOT NULL DEFAULT 0,

    CONSTRAINT pk_fact_snapshot PRIMARY KEY (snapshot_key),
    CONSTRAINT fk_fss_date FOREIGN KEY (date_key) REFERENCES dim_date(date_key),
    CONSTRAINT fk_fss_product FOREIGN KEY (product_key) REFERENCES dim_product(product_key),
    CONSTRAINT uq_fss_date_product UNIQUE (date_key, product_key)
);
