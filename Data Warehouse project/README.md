# E-Commerce Data Warehouse for Sales Analytics

A complete data warehouse solution designed for e-commerce sales analytics, featuring dimensional modeling (star schema), ETL pipelines, advanced analytical queries, and an interactive web-based dashboard.

---

## 📐 Architecture

```
┌─────────────────┐     ┌──────────────┐     ┌─────────────────┐     ┌──────────────────┐
│  Source Systems  │────▶│  Staging     │────▶│  Star Schema    │────▶│  Analytics       │
│  (CSV / OLTP)   │     │  Layer (Raw) │     │  (Fact + Dims)  │     │  Dashboard (Web) │
└─────────────────┘     └──────────────┘     └─────────────────┘     └──────────────────┘
```

### Star Schema Design

- **Fact Table**: `fact_sales` (grain: one row per order line item)
- **Snapshot Table**: `fact_daily_sales_snapshot` (grain: one row per product per day)
- **6 Dimension Tables**: Date, Customer, Product, Promotion, Geography, Payment

---

## 📁 Project Structure

```
├── docs/                          # Documentation
│   ├── ER_diagram.md              # Entity-Relationship diagram (Mermaid)
│   └── data_dictionary.md         # Column-level data dictionary
├── schema/                        # Database schema (DDL)
│   ├── 01_create_staging.sql      # Staging tables
│   ├── 02_create_dimensions.sql   # Dimension tables
│   ├── 03_create_facts.sql        # Fact tables
│   └── 04_create_indexes.sql      # Performance indexes
├── etl/                           # ETL pipeline
│   ├── 01_load_staging.sql        # Load CSV → Staging
│   ├── 02_transform_dimensions.sql# Staging → Dimensions
│   ├── 03_transform_facts.sql     # Staging + Dims → Facts
│   └── 04_data_quality_checks.sql # Validation queries
├── data/                          # Sample data
│   ├── generate_sample_data.py    # Python data generator
│   ├── raw_customers.csv          # 500 customers
│   ├── raw_products.csv           # 200 products
│   ├── raw_promotions.csv         # 25 promotions
│   ├── raw_orders.csv             # 15,000 orders
│   └── raw_order_items.csv        # 33,784 line items
├── analytics/                     # Analytical queries
│   ├── sales_kpi_queries.sql      # Core KPIs
│   ├── advanced_analytics.sql     # YoY, CLV, RFM, Cohort, Pareto
│   └── dashboard_views.sql        # Pre-built SQL views
├── dashboard/                     # Interactive web dashboard
│   ├── index.html
│   ├── style.css
│   ├── app.js
│   └── data.js
└── README.md
```

---

## 🚀 Quick Start

### 1. Generate Sample Data

```bash
cd data
python generate_sample_data.py
```

This creates 5 CSV files with ~50K rows of realistic e-commerce data.

### 2. Create Database Schema (PostgreSQL)

```bash
psql -U your_user -d your_db -f schema/01_create_staging.sql
psql -U your_user -d your_db -f schema/02_create_dimensions.sql
psql -U your_user -d your_db -f schema/03_create_facts.sql
psql -U your_user -d your_db -f schema/04_create_indexes.sql
```

### 3. Run ETL Pipeline

```bash
# Update file paths in 01_load_staging.sql first
psql -U your_user -d your_db -f etl/01_load_staging.sql
psql -U your_user -d your_db -f etl/02_transform_dimensions.sql
psql -U your_user -d your_db -f etl/03_transform_facts.sql
psql -U your_user -d your_db -f etl/04_data_quality_checks.sql
```

### 4. View Dashboard

Open `dashboard/index.html` directly in your browser — no server required.

---

## 📊 Analytics Capabilities

### Core KPIs
- Total Revenue, Profit, Orders, AOV, Customer Count
- Revenue by Category, Brand, Region
- Payment Method Distribution
- Promotion Effectiveness

### Advanced Analytics
- **Year-over-Year Growth** — LAG() window functions
- **Moving Averages** — 7-day and 30-day revenue smoothing
- **Customer Lifetime Value** — Revenue and tenure analysis
- **RFM Segmentation** — Recency, Frequency, Monetary scoring
- **Cohort Analysis** — Monthly retention tracking
- **Product Affinity** — Co-purchase pattern detection
- **Pareto Analysis** — 80/20 rule identification

---

## 🎨 Dashboard Features

- **6 KPI Scorecards** with animated counters
- **8 Interactive Charts**: Revenue trend, category breakdown, top products, geographic distribution, customer segments, payment methods, daily patterns, quarterly growth
- **Dark Mode** with glassmorphism effects
- **Responsive Design** for desktop and tablet
- **Revenue/Orders Toggle** on the trend chart
- **Chart.js** for all visualizations

---

## 🗄️ Database Details

| Component | Details |
|---|---|
| **Database** | PostgreSQL (compatible with other RDBMS) |
| **Modeling** | Kimball Dimensional Model (Star Schema) |
| **SCD Strategy** | Type 2 for Customers, Type 1 for Products |
| **Fact Grain** | One row per order line item |
| **Data Volume** | 500 customers, 200 products, 33,784 transactions |
| **Date Range** | January 2024 — December 2025 |

---

## 📝 Key Design Decisions

1. **Surrogate Keys**: All dimension tables use auto-incrementing surrogate keys instead of business keys for performance and SCD support.
2. **Degenerate Dimension**: `order_number` is stored directly in the fact table (no separate order dimension needed).
3. **No Promotion Default**: A "No Promotion" row exists in `dim_promotion` to avoid NULLs in the fact table.
4. **Pre-aggregated Snapshot**: `fact_daily_sales_snapshot` provides fast queries for trend analysis without scanning the full fact table.
5. **Conformed Dimensions**: Date, Customer, and Product dimensions are shared across all fact tables.

---

## 🛠️ Technologies

- **SQL** (PostgreSQL) — Schema, ETL, Analytics
- **Python** — Sample data generation
- **HTML/CSS/JavaScript** — Dashboard
- **Chart.js** — Data visualization
- **Kimball Methodology** — Dimensional modeling approach
