# E-Commerce Data Warehouse — Data Dictionary

This document provides column-level documentation for every table in the data warehouse,
including data types, constraints, and business definitions.

---

## Staging Layer

### `stg_orders`
Raw order header data ingested from source systems.

| Column | Data Type | Nullable | Description |
|---|---|---|---|
| `order_id` | VARCHAR(50) | NO | Source system order identifier |
| `customer_id` | VARCHAR(50) | NO | Source system customer identifier |
| `order_date` | DATE | NO | Date the order was placed |
| `order_status` | VARCHAR(20) | NO | Status: Completed, Pending, Cancelled, Returned |
| `payment_method` | VARCHAR(30) | NO | Payment method used |
| `payment_provider` | VARCHAR(30) | YES | Payment provider (Visa, PayPal, etc.) |
| `shipping_address_city` | VARCHAR(100) | YES | Shipping city |
| `shipping_address_state` | VARCHAR(100) | YES | Shipping state/province |
| `shipping_address_country` | VARCHAR(50) | NO | Shipping country |
| `shipping_address_postal` | VARCHAR(20) | YES | Shipping postal/ZIP code |
| `promotion_id` | VARCHAR(50) | YES | Applied promotion identifier (NULL if none) |
| `loaded_at` | TIMESTAMP | NO | ETL load timestamp |

### `stg_order_items`
Raw order line item data.

| Column | Data Type | Nullable | Description |
|---|---|---|---|
| `order_id` | VARCHAR(50) | NO | Parent order identifier |
| `line_number` | INT | NO | Line item sequence number |
| `product_id` | VARCHAR(50) | NO | Source system product identifier |
| `quantity` | INT | NO | Number of units ordered |
| `unit_price` | DECIMAL(12,2) | NO | Selling price per unit |
| `discount_amount` | DECIMAL(12,2) | NO | Discount applied to this line (default 0) |
| `tax_amount` | DECIMAL(12,2) | NO | Tax amount for this line |
| `shipping_cost` | DECIMAL(12,2) | NO | Shipping cost allocated to this line |
| `loaded_at` | TIMESTAMP | NO | ETL load timestamp |

### `stg_customers`
Raw customer master data.

| Column | Data Type | Nullable | Description |
|---|---|---|---|
| `customer_id` | VARCHAR(50) | NO | Source system customer identifier |
| `first_name` | VARCHAR(100) | NO | Customer first name |
| `last_name` | VARCHAR(100) | NO | Customer last name |
| `email` | VARCHAR(255) | NO | Customer email address |
| `phone` | VARCHAR(30) | YES | Customer phone number |
| `segment` | VARCHAR(30) | NO | Customer segment: Consumer, Corporate, Small Business |
| `city` | VARCHAR(100) | YES | City of residence |
| `state` | VARCHAR(100) | YES | State/province of residence |
| `country` | VARCHAR(50) | NO | Country of residence |
| `registration_date` | DATE | NO | Date customer first registered |
| `loaded_at` | TIMESTAMP | NO | ETL load timestamp |

### `stg_products`
Raw product catalog data.

| Column | Data Type | Nullable | Description |
|---|---|---|---|
| `product_id` | VARCHAR(50) | NO | Source system product identifier |
| `product_name` | VARCHAR(255) | NO | Product display name |
| `category` | VARCHAR(100) | NO | Top-level product category |
| `subcategory` | VARCHAR(100) | NO | Product subcategory |
| `brand` | VARCHAR(100) | NO | Brand name |
| `unit_cost` | DECIMAL(12,2) | NO | Cost to acquire/manufacture one unit |
| `unit_price` | DECIMAL(12,2) | NO | Recommended selling price per unit |
| `size` | VARCHAR(30) | YES | Product size (S, M, L, XL, etc.) |
| `color` | VARCHAR(30) | YES | Product color |
| `weight_kg` | DECIMAL(8,2) | YES | Product weight in kilograms |
| `is_active` | BOOLEAN | NO | Whether the product is currently available |
| `loaded_at` | TIMESTAMP | NO | ETL load timestamp |

### `stg_promotions`
Raw promotion/coupon data.

| Column | Data Type | Nullable | Description |
|---|---|---|---|
| `promotion_id` | VARCHAR(50) | NO | Source system promotion identifier |
| `promotion_name` | VARCHAR(255) | NO | Promotion display name |
| `promotion_type` | VARCHAR(50) | NO | Type: Percentage, Fixed Amount, BOGO, Free Shipping |
| `discount_percent` | DECIMAL(5,2) | YES | Percentage discount (NULL for fixed amount) |
| `discount_amount` | DECIMAL(12,2) | YES | Fixed discount amount (NULL for percentage) |
| `start_date` | DATE | NO | Promotion start date |
| `end_date` | DATE | NO | Promotion end date |
| `loaded_at` | TIMESTAMP | NO | ETL load timestamp |

---

## Dimension Tables

### `dim_date`
Pre-populated calendar dimension (2020–2030). Role-playing dimension used for order date analysis.

| Column | Data Type | Nullable | Description |
|---|---|---|---|
| `date_key` | INT | NO | Surrogate key (format: YYYYMMDD) |
| `full_date` | DATE | NO | Full calendar date |
| `day_of_month` | INT | NO | Day number within the month (1–31) |
| `day_name` | VARCHAR(10) | NO | Name of the day (Monday, Tuesday, etc.) |
| `day_of_week` | INT | NO | ISO day of week (1=Monday, 7=Sunday) |
| `day_of_year` | INT | NO | Day number within the year (1–366) |
| `week_of_year` | INT | NO | ISO week number (1–53) |
| `month_number` | INT | NO | Month number (1–12) |
| `month_name` | VARCHAR(10) | NO | Month name (January, February, etc.) |
| `quarter` | INT | NO | Calendar quarter (1–4) |
| `year` | INT | NO | Calendar year |
| `fiscal_quarter` | VARCHAR(10) | NO | Fiscal quarter (e.g., FY25-Q1) |
| `is_weekend` | BOOLEAN | NO | TRUE if Saturday or Sunday |
| `is_holiday` | BOOLEAN | NO | TRUE if a recognized holiday |
| `season` | VARCHAR(10) | NO | Season: Spring, Summer, Autumn, Winter |

### `dim_customer`
Customer dimension with SCD Type 2 for tracking historical changes.

| Column | Data Type | Nullable | Description |
|---|---|---|---|
| `customer_key` | SERIAL (INT) | NO | Surrogate key (auto-increment) |
| `customer_id` | VARCHAR(50) | NO | Business key from source system |
| `first_name` | VARCHAR(100) | NO | Customer first name |
| `last_name` | VARCHAR(100) | NO | Customer last name |
| `email` | VARCHAR(255) | NO | Customer email address |
| `phone` | VARCHAR(30) | YES | Customer phone number |
| `segment` | VARCHAR(30) | NO | Customer segment |
| `city` | VARCHAR(100) | YES | City |
| `state` | VARCHAR(100) | YES | State/province |
| `country` | VARCHAR(50) | NO | Country |
| `registration_date` | DATE | NO | Original registration date |
| `valid_from` | DATE | NO | SCD2: Row validity start date |
| `valid_to` | DATE | YES | SCD2: Row validity end date (NULL = current) |
| `is_current` | BOOLEAN | NO | SCD2: TRUE if this is the current row |

### `dim_product`
Product catalog dimension.

| Column | Data Type | Nullable | Description |
|---|---|---|---|
| `product_key` | SERIAL (INT) | NO | Surrogate key (auto-increment) |
| `product_id` | VARCHAR(50) | NO | Business key from source system |
| `product_name` | VARCHAR(255) | NO | Product display name |
| `category` | VARCHAR(100) | NO | Top-level category |
| `subcategory` | VARCHAR(100) | NO | Subcategory |
| `brand` | VARCHAR(100) | NO | Brand name |
| `unit_cost` | DECIMAL(12,2) | NO | Unit cost |
| `unit_price` | DECIMAL(12,2) | NO | Unit selling price |
| `size` | VARCHAR(30) | YES | Product size |
| `color` | VARCHAR(30) | YES | Product color |
| `weight_kg` | DECIMAL(8,2) | YES | Weight in kilograms |
| `is_active` | BOOLEAN | NO | Active status |

### `dim_promotion`
Promotion/coupon dimension.

| Column | Data Type | Nullable | Description |
|---|---|---|---|
| `promotion_key` | SERIAL (INT) | NO | Surrogate key |
| `promotion_id` | VARCHAR(50) | NO | Business key |
| `promotion_name` | VARCHAR(255) | NO | Promotion display name |
| `promotion_type` | VARCHAR(50) | NO | Type of promotion |
| `discount_percent` | DECIMAL(5,2) | YES | Percentage discount |
| `discount_amount` | DECIMAL(12,2) | YES | Fixed discount amount |
| `start_date` | DATE | NO | Start date |
| `end_date` | DATE | NO | End date |
| `is_active` | BOOLEAN | NO | Currently active flag |

### `dim_geography`
Geographic hierarchy dimension.

| Column | Data Type | Nullable | Description |
|---|---|---|---|
| `geography_key` | SERIAL (INT) | NO | Surrogate key |
| `city` | VARCHAR(100) | NO | City name |
| `state` | VARCHAR(100) | YES | State/province |
| `country` | VARCHAR(50) | NO | Country name |
| `region` | VARCHAR(50) | NO | Business region (North America, Europe, etc.) |
| `postal_code` | VARCHAR(20) | YES | Postal/ZIP code |
| `continent` | VARCHAR(30) | NO | Continent |

### `dim_payment`
Payment method dimension.

| Column | Data Type | Nullable | Description |
|---|---|---|---|
| `payment_key` | SERIAL (INT) | NO | Surrogate key |
| `payment_method` | VARCHAR(30) | NO | Method: Credit Card, Debit Card, PayPal, etc. |
| `payment_provider` | VARCHAR(30) | YES | Provider: Visa, Mastercard, PayPal, etc. |
| `card_type` | VARCHAR(20) | YES | Card type if applicable |

---

## Fact Tables

### `fact_sales`
Transaction-grain fact table. **Grain: one row per order line item.**

| Column | Data Type | Nullable | Description |
|---|---|---|---|
| `sale_key` | SERIAL (INT) | NO | Surrogate key |
| `date_key` | INT | NO | FK → dim_date |
| `customer_key` | INT | NO | FK → dim_customer |
| `product_key` | INT | NO | FK → dim_product |
| `promotion_key` | INT | YES | FK → dim_promotion (NULL if no promotion) |
| `geography_key` | INT | NO | FK → dim_geography |
| `payment_key` | INT | NO | FK → dim_payment |
| `order_number` | VARCHAR(50) | NO | Degenerate dimension — order ID |
| `order_line_number` | INT | NO | Line item sequence |
| `quantity` | INT | NO | Units sold |
| `unit_price` | DECIMAL(12,2) | NO | Selling price per unit |
| `unit_cost` | DECIMAL(12,2) | NO | Cost per unit |
| `discount_amount` | DECIMAL(12,2) | NO | Total discount for this line |
| `tax_amount` | DECIMAL(12,2) | NO | Tax for this line |
| `shipping_cost` | DECIMAL(12,2) | NO | Shipping for this line |
| `gross_revenue` | DECIMAL(12,2) | NO | quantity × unit_price |
| `net_revenue` | DECIMAL(12,2) | NO | gross_revenue − discount_amount |
| `cost_of_goods` | DECIMAL(12,2) | NO | quantity × unit_cost |
| `profit` | DECIMAL(12,2) | NO | net_revenue − cost_of_goods − tax − shipping |
| `created_at` | TIMESTAMP | NO | Record creation timestamp |

### `fact_daily_sales_snapshot`
Periodic snapshot fact table. **Grain: one row per product per day.**

| Column | Data Type | Nullable | Description |
|---|---|---|---|
| `snapshot_key` | SERIAL (INT) | NO | Surrogate key |
| `date_key` | INT | NO | FK → dim_date |
| `product_key` | INT | NO | FK → dim_product |
| `total_quantity` | INT | NO | Total units sold for this product on this day |
| `total_revenue` | DECIMAL(12,2) | NO | Total net revenue |
| `total_cost` | DECIMAL(12,2) | NO | Total cost of goods |
| `total_profit` | DECIMAL(12,2) | NO | Total profit |
| `total_orders` | INT | NO | Number of distinct orders |
| `avg_order_value` | DECIMAL(12,2) | NO | Average order value |
| `total_customers` | INT | NO | Distinct customers who purchased |
