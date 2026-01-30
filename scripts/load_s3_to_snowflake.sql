-- ============================================================================
-- Load Data from S3 to Snowflake RAW Schema
-- Project: Minnesota Farm Supply Chain Analytics
-- Purpose: COPY data from S3 stages into Snowflake RAW tables
-- ============================================================================

USE DATABASE MN_AGRICULTURE_DB;
USE SCHEMA RAW;
USE WAREHOUSE MN_AGRI_WH;

-- Step 1: Create RAW Tables

-- Products Table
CREATE OR REPLACE TABLE raw.products (
    product_id INT,
    product_name VARCHAR(200),
    category VARCHAR(100),
    unit_price DECIMAL(10,2),
    unit_of_measure VARCHAR(50),
    supplier_lead_time_days INT,
    reorder_point INT,
    storage_temp_required VARCHAR(50)
);

-- Suppliers Table
CREATE OR REPLACE TABLE raw.suppliers (
    supplier_id INT,
    supplier_name VARCHAR(200),
    supplier_type VARCHAR(100),
    city VARCHAR(100),
    region VARCHAR(100),
    contact_email VARCHAR(200),
    phone VARCHAR(50),
    reliability_score DECIMAL(3,2),
    avg_delivery_days INT,
    payment_terms_days INT,
    active_since DATE
);

-- Farms Table
CREATE OR REPLACE TABLE raw.farms (
    farm_id INT,
    farm_name VARCHAR(200),
    farm_type VARCHAR(100),
    farm_size_category VARCHAR(50),
    total_acreage INT,
    county VARCHAR(100),
    region VARCHAR(100),
    organic_certified VARCHAR(10),
    customer_since DATE,
    annual_revenue_tier VARCHAR(50),
    preferred_payment_method VARCHAR(50)
);

-- Orders Table
CREATE OR REPLACE TABLE raw.orders (
    order_id INT,
    farm_id INT,
    supplier_id INT,
    order_date DATE,
    expected_delivery_date DATE,
    actual_delivery_date DATE,
    order_status VARCHAR(50),
    payment_method VARCHAR(50),
    rush_order VARCHAR(10),
    delivery_county VARCHAR(100),
    delivery_region VARCHAR(100)
);

-- Order Items Table
CREATE OR REPLACE TABLE raw.order_items (
    item_id INT,
    order_id INT,
    product_id INT,
    quantity INT,
    unit_price DECIMAL(10,2),
    discount_percent DECIMAL(5,2),
    line_total DECIMAL(12,2)
);

-- Inventory Table
CREATE OR REPLACE TABLE raw.inventory (
    inventory_id INT,
    product_id INT,
    supplier_id INT,
    stock_level INT,
    min_stock_level INT,
    warehouse_location VARCHAR(100),
    last_restocked_date DATE
);

-- Step 2: Load Data from S3 Stages

-- Load Products
COPY INTO raw.products
FROM @products_stage
FILE_FORMAT = csv_format
ON_ERROR = 'ABORT_STATEMENT';

-- Load Suppliers
COPY INTO raw.suppliers
FROM @suppliers_stage
FILE_FORMAT = csv_format
ON_ERROR = 'ABORT_STATEMENT';

-- Load Farms
COPY INTO raw.farms
FROM @farms_stage
FILE_FORMAT = csv_format
ON_ERROR = 'ABORT_STATEMENT';

-- Load Orders
COPY INTO raw.orders
FROM @orders_stage
FILE_FORMAT = csv_format
ON_ERROR = 'ABORT_STATEMENT';

-- Load Order Items
COPY INTO raw.order_items
FROM @order_items_stage
FILE_FORMAT = csv_format
ON_ERROR = 'ABORT_STATEMENT';

-- Load Inventory
COPY INTO raw.inventory
FROM @inventory_stage
FILE_FORMAT = csv_format
ON_ERROR = 'ABORT_STATEMENT';

-- Step 3: Verify Data Load
SELECT 'products' as table_name, COUNT(*) as row_count FROM raw.products
UNION ALL
SELECT 'suppliers', COUNT(*) FROM raw.suppliers
UNION ALL
SELECT 'farms', COUNT(*) FROM raw.farms
UNION ALL
SELECT 'orders', COUNT(*) FROM raw.orders
UNION ALL
SELECT 'order_items', COUNT(*) FROM raw.order_items
UNION ALL
SELECT 'inventory', COUNT(*) FROM raw.inventory;

-- ============================================================================
-- End of load script
-- Next: Run dbt models to transform data
-- ============================================================================
