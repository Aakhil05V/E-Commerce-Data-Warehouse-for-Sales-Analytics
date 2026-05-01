# E-Commerce Data Warehouse — Entity-Relationship Diagram

## Star Schema Overview

The data warehouse follows the **Kimball Dimensional Modeling** approach with a central fact table
(`fact_sales`) connected to six conformed dimension tables. A secondary snapshot fact table
(`fact_daily_sales_snapshot`) supports trend analysis.

### Grain Definition

| Fact Table | Grain |
|---|---|
| `fact_sales` | **One row per order line item** — the most granular transaction level |
| `fact_daily_sales_snapshot` | **One row per product per day** — pre-aggregated daily snapshot |

---

## ER Diagram

```mermaid
erDiagram
    fact_sales {
        INT sale_key PK
        INT date_key FK
        INT customer_key FK
        INT product_key FK
        INT promotion_key FK
        INT geography_key FK
        INT payment_key FK
        VARCHAR order_number "Degenerate Dimension"
        INT order_line_number
        INT quantity
        DECIMAL unit_price
        DECIMAL unit_cost
        DECIMAL discount_amount
        DECIMAL tax_amount
        DECIMAL shipping_cost
        DECIMAL gross_revenue
        DECIMAL net_revenue
        DECIMAL cost_of_goods
        DECIMAL profit
        TIMESTAMP created_at
    }

    dim_date {
        INT date_key PK
        DATE full_date
        INT day_of_month
        VARCHAR day_name
        INT day_of_week
        INT day_of_year
        INT week_of_year
        INT month_number
        VARCHAR month_name
        INT quarter
        INT year
        VARCHAR fiscal_quarter
        BOOLEAN is_weekend
        BOOLEAN is_holiday
        VARCHAR season
    }

    dim_customer {
        INT customer_key PK
        VARCHAR customer_id "Business Key"
        VARCHAR first_name
        VARCHAR last_name
        VARCHAR email
        VARCHAR phone
        VARCHAR segment
        VARCHAR city
        VARCHAR state
        VARCHAR country
        DATE registration_date
        DATE valid_from "SCD Type 2"
        DATE valid_to "SCD Type 2"
        BOOLEAN is_current "SCD Type 2"
    }

    dim_product {
        INT product_key PK
        VARCHAR product_id "Business Key"
        VARCHAR product_name
        VARCHAR category
        VARCHAR subcategory
        VARCHAR brand
        DECIMAL unit_cost
        DECIMAL unit_price
        VARCHAR size
        VARCHAR color
        DECIMAL weight_kg
        BOOLEAN is_active
    }

    dim_promotion {
        INT promotion_key PK
        VARCHAR promotion_id "Business Key"
        VARCHAR promotion_name
        VARCHAR promotion_type
        DECIMAL discount_percent
        DECIMAL discount_amount
        DATE start_date
        DATE end_date
        BOOLEAN is_active
    }

    dim_geography {
        INT geography_key PK
        VARCHAR city
        VARCHAR state
        VARCHAR country
        VARCHAR region
        VARCHAR postal_code
        VARCHAR continent
    }

    dim_payment {
        INT payment_key PK
        VARCHAR payment_method
        VARCHAR payment_provider
        VARCHAR card_type
    }

    fact_daily_sales_snapshot {
        INT snapshot_key PK
        INT date_key FK
        INT product_key FK
        INT total_quantity
        DECIMAL total_revenue
        DECIMAL total_cost
        DECIMAL total_profit
        INT total_orders
        DECIMAL avg_order_value
        INT total_customers
    }

    dim_date ||--o{ fact_sales : "date_key"
    dim_customer ||--o{ fact_sales : "customer_key"
    dim_product ||--o{ fact_sales : "product_key"
    dim_promotion ||--o{ fact_sales : "promotion_key"
    dim_geography ||--o{ fact_sales : "geography_key"
    dim_payment ||--o{ fact_sales : "payment_key"
    dim_date ||--o{ fact_daily_sales_snapshot : "date_key"
    dim_product ||--o{ fact_daily_sales_snapshot : "product_key"
```

---

## Relationship Summary

| Relationship | Cardinality | Description |
|---|---|---|
| `dim_date` → `fact_sales` | 1:N | Each date can have many sales |
| `dim_customer` → `fact_sales` | 1:N | Each customer can have many purchases |
| `dim_product` → `fact_sales` | 1:N | Each product can appear in many line items |
| `dim_promotion` → `fact_sales` | 1:N | Each promotion can apply to many sales |
| `dim_geography` → `fact_sales` | 1:N | Each location can have many sales |
| `dim_payment` → `fact_sales` | 1:N | Each payment method can be used in many sales |
| `dim_date` → `fact_daily_sales_snapshot` | 1:N | Daily aggregation per product |
| `dim_product` → `fact_daily_sales_snapshot` | 1:N | Daily aggregation per product |

---

## SCD (Slowly Changing Dimension) Strategy

| Dimension | SCD Type | Rationale |
|---|---|---|
| `dim_date` | Type 0 (Fixed) | Dates never change |
| `dim_customer` | Type 2 (Add Row) | Preserve history of customer attribute changes (address, segment) |
| `dim_product` | Type 1 (Overwrite) | Product attributes updated in-place; history not required |
| `dim_promotion` | Type 1 (Overwrite) | Promotions are time-bound; changes overwritten |
| `dim_geography` | Type 0 (Fixed) | Geographic data is static |
| `dim_payment` | Type 1 (Overwrite) | Payment methods rarely change |

---

## Conformed Dimensions

The `dim_date`, `dim_customer`, and `dim_product` dimensions are **conformed** — meaning they are
shared across all fact tables in the warehouse and use consistent definitions, enabling cross-fact
analysis.
