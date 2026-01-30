# Minnesota Agriculture Analytics - dbt Project

This is the dbt (Data Build Tool) project for transforming raw agricultural supply chain data into analytics-ready tables.

## Quick Start

### Prerequisites
- dbt-snowflake installed
- Snowflake connection configured in `~/.dbt/profiles.yml`
- Raw data loaded in Snowflake RAW schema

### Run dbt Models

```bash
# Test connection
dbt debug

# Install dependencies (if any)
dbt deps

# Run all models
dbt run

# Run only staging models
dbt run --select staging

# Run only marts models
dbt run --select marts

# Run a specific model
dbt run --select stg_products

# Run tests
dbt test

# Generate and serve documentation
dbt docs generate
dbt docs serve
```

---

### Models Overview

**Staging Models (6 views)**

Clean and standardize raw data:
- stg_products - Product catalog with categorization
- stg_suppliers - Supplier information with performance metrics
- stg_farms - Farm details with customer tenure
- stg_orders - Orders with delivery performance
- stg_order_items - Line items with calculations
- stg_inventory - Inventory with stock status

**Marts Models (6 tables)**
Dimensions:
- dim_products - Product master with price tiers
- dim_suppliers - Supplier master with reliability scores
- dim_farms - Customer dimension with segmentation

Facts:
- fct_orders - Order transactions with metrics

Metrics:
- monthly_sales_summary - Time-series sales KPIs
- supplier_performance - Supplier scorecards