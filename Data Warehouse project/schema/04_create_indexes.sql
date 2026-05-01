-- ============================================================================
-- E-Commerce Data Warehouse — Performance Indexes
-- ============================================================================
-- Indexes optimized for common analytical query patterns.
-- Database: PostgreSQL
-- ============================================================================

-- Fact Sales: Foreign key indexes
CREATE INDEX idx_fs_date_key      ON fact_sales (date_key);
CREATE INDEX idx_fs_customer_key  ON fact_sales (customer_key);
CREATE INDEX idx_fs_product_key   ON fact_sales (product_key);
CREATE INDEX idx_fs_promotion_key ON fact_sales (promotion_key);
CREATE INDEX idx_fs_geography_key ON fact_sales (geography_key);
CREATE INDEX idx_fs_payment_key   ON fact_sales (payment_key);

-- Fact Sales: Composite indexes for common query patterns
CREATE INDEX idx_fs_date_product    ON fact_sales (date_key, product_key);
CREATE INDEX idx_fs_date_customer   ON fact_sales (date_key, customer_key);
CREATE INDEX idx_fs_date_geography  ON fact_sales (date_key, geography_key);
CREATE INDEX idx_fs_order           ON fact_sales (order_number);

-- Fact Sales: Covering index for revenue analysis
CREATE INDEX idx_fs_revenue_analysis ON fact_sales (date_key, product_key, net_revenue, quantity);

-- Snapshot: Composite index
CREATE INDEX idx_fss_date_product ON fact_daily_sales_snapshot (date_key, product_key);

-- Dimension indexes for lookups
CREATE INDEX idx_dc_customer_id   ON dim_customer (customer_id);
CREATE INDEX idx_dc_segment       ON dim_customer (segment);
CREATE INDEX idx_dc_current       ON dim_customer (is_current) WHERE is_current = TRUE;

CREATE INDEX idx_dp_product_id    ON dim_product (product_id);
CREATE INDEX idx_dp_category      ON dim_product (category);
CREATE INDEX idx_dp_brand         ON dim_product (brand);

CREATE INDEX idx_dd_year_month    ON dim_date (year, month_number);
CREATE INDEX idx_dd_full_date     ON dim_date (full_date);

CREATE INDEX idx_dg_country       ON dim_geography (country);
CREATE INDEX idx_dg_region        ON dim_geography (region);

CREATE INDEX idx_dpm_method       ON dim_payment (payment_method);
