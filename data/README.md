# Dataset Documentation

## Overview

This folder contains **synthetically generated data** simulating Minnesota agricultural supply chain operations. The data is designed for portfolio demonstration and follows realistic patterns observed in agricultural businesses.

## Data Files

### Raw Data (CSV Format)

| File | Rows | Description |
|------|------|-------------|
| `mn_agriculture_products.csv` | 40 | Agricultural product catalog (seeds, fertilizers, equipment) |
| `mn_agriculture_suppliers.csv` | 25 | Supplier information with performance metrics |
| `mn_agriculture_farms.csv` | 150 | Customer farm details with location and characteristics |
| `mn_agriculture_orders.csv` | 2,500 | Purchase orders with delivery tracking |
| `mn_agriculture_order_items.csv` | 10,087 | Order line items with pricing and discounts |
| `mn_agriculture_inventory.csv` | 400 | Stock levels across warehouse locations |

**Total Records: 13,202**

## Data Schema

### Products
- `product_id` (INT) - Primary key
- `product_name` (VARCHAR) - Product name
- `category` (VARCHAR) - Product category
- `unit_price` (DECIMAL) - Base price
- `unit_of_measure` (VARCHAR) - UOM (bag, gallon, unit)
- `supplier_lead_time_days` (INT) - Lead time
- `reorder_point` (INT) - Reorder threshold
- `storage_temp_required` (VARCHAR) - Storage requirements

### Suppliers
- `supplier_id` (INT) - Primary key
- `supplier_name` (VARCHAR) - Supplier name
- `supplier_type` (VARCHAR) - Type of supplier
- `city` (VARCHAR) - Location
- `region` (VARCHAR) - Minnesota region
- `contact_email` (VARCHAR) - Email
- `phone` (VARCHAR) - Phone number
- `reliability_score` (DECIMAL) - Performance score (0-5)
- `avg_delivery_days` (INT) - Average delivery time
- `payment_terms_days` (INT) - Payment terms
- `active_since` (DATE) - Start date

### Farms
- `farm_id` (INT) - Primary key
- `farm_name` (VARCHAR) - Farm name
- `farm_type` (VARCHAR) - Type (Crop, Dairy, Livestock, Mixed)
- `farm_size_category` (VARCHAR) - Size category
- `total_acreage` (INT) - Total acres
- `county` (VARCHAR) - County location
- `region` (VARCHAR) - Minnesota region
- `organic_certified` (VARCHAR) - Organic certification (Yes/No)
- `customer_since` (DATE) - Customer start date
- `annual_revenue_tier` (VARCHAR) - Revenue tier
- `preferred_payment_method` (VARCHAR) - Payment preference

### Orders
- `order_id` (INT) - Primary key
- `farm_id` (INT) - Foreign key to farms
- `supplier_id` (INT) - Foreign key to suppliers
- `order_date` (DATE) - Order date
- `expected_delivery_date` (DATE) - Expected delivery
- `actual_delivery_date` (DATE) - Actual delivery
- `order_status` (VARCHAR) - Status (Delivered, Cancelled, etc.)
- `payment_method` (VARCHAR) - Payment method
- `rush_order` (VARCHAR) - Rush flag (Yes/No)
- `delivery_county` (VARCHAR) - Delivery location
- `delivery_region` (VARCHAR) - Delivery region

### Order Items
- `item_id` (INT) - Primary key
- `order_id` (INT) - Foreign key to orders
- `product_id` (INT) - Foreign key to products
- `quantity` (INT) - Quantity ordered
- `unit_price` (DECIMAL) - Price per unit
- `discount_percent` (DECIMAL) - Discount percentage
- `line_total` (DECIMAL) - Total line amount

### Inventory
- `inventory_id` (INT) - Primary key
- `product_id` (INT) - Foreign key to products
- `supplier_id` (INT) - Foreign key to suppliers
- `stock_level` (INT) - Current stock quantity
- `min_stock_level` (INT) - Minimum stock threshold
- `warehouse_location` (VARCHAR) - Warehouse location
- `last_restocked_date` (DATE) - Last restock date

## Data Generation

The data was synthetically generated to include:
- **Realistic Minnesota regions**: Northern, Central, Southern, Western, Twin Cities Metro
- **Seasonal patterns**: Higher order volumes during Spring planting (April-May) and Fall harvest (September-October)
- **Price ranges**: From low-cost items ($50) to high-value equipment ($100,000+)
- **Delivery performance**: 92% average on-time delivery rate with variance by supplier
- **Agricultural diversity**: Crop farms, dairy operations, livestock farms, and mixed operations

## Usage

These CSV files are loaded into:
1. **AWS S3** - Cloud data lake storage
2. **Snowflake RAW schema** - Bronze layer (unmodified data)
3. **dbt transformations** - Create Silver (staging) and Gold (analytics) layers

## Data Quality

- No null values in primary keys
- Referential integrity maintained across all foreign keys
- Date ranges: 2023-01-01 to 2025-12-31
- All prices in USD
- All dates in YYYY-MM-DD format

## Privacy & Ethics

This is **100% synthetic data** with no real:
- Personal information (PII)
- Business proprietary data
- Actual farm or supplier names
- Real transactions

Safe for public sharing and portfolio demonstration.
