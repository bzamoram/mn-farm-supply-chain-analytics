-- ============================================================================
-- Snowflake Database Setup Script
-- Project: Minnesota Farm Supply Chain Analytics
-- Purpose: Create database, schemas, warehouse, and stages
-- ============================================================================

-- Step 1: Create Warehouse
CREATE WAREHOUSE IF NOT EXISTS MN_AGRI_WH
    WAREHOUSE_SIZE = 'X-SMALL'
    AUTO_SUSPEND = 60
    AUTO_RESUME = TRUE
    COMMENT = 'Warehouse for MN Agriculture Analytics';

-- Step 2: Create Database
CREATE DATABASE IF NOT EXISTS MN_AGRICULTURE_DB
    COMMENT = 'Minnesota Farm Supply Chain Analytics Database';

USE DATABASE MN_AGRICULTURE_DB;

-- Step 3: Create Schemas (Medallion Architecture)
CREATE SCHEMA IF NOT EXISTS RAW
    COMMENT = 'Bronze Layer - Raw data from S3';

CREATE SCHEMA IF NOT EXISTS STAGING
    COMMENT = 'Silver Layer - Cleaned and standardized data (dbt views)';

CREATE SCHEMA IF NOT EXISTS ANALYTICS
    COMMENT = 'Gold Layer - Business-ready analytics tables (dbt models)';

-- Step 4: Create File Format
CREATE OR REPLACE FILE FORMAT csv_format
    TYPE = 'CSV'
    FIELD_DELIMITER = ','
    SKIP_HEADER = 1
    NULL_IF = ('NULL', 'null', '')
    FIELD_OPTIONALLY_ENCLOSED_BY = '"'
    TRIM_SPACE = TRUE
    ERROR_ON_COLUMN_COUNT_MISMATCH = TRUE
    COMMENT = 'Standard CSV format for agricultural data';

-- Step 5: Create External Stages (Update with your S3 bucket details)
CREATE OR REPLACE STAGE products_stage
    URL = 's3://your-bucket-name/raw/products/'
    FILE_FORMAT = csv_format
    COMMENT = 'Stage for products data';

CREATE OR REPLACE STAGE suppliers_stage
    URL = 's3://your-bucket-name/raw/suppliers/'
    FILE_FORMAT = csv_format
    COMMENT = 'Stage for suppliers data';

CREATE OR REPLACE STAGE farms_stage
    URL = 's3://your-bucket-name/raw/farms/'
    FILE_FORMAT = csv_format
    COMMENT = 'Stage for farms data';

CREATE OR REPLACE STAGE orders_stage
    URL = 's3://your-bucket-name/raw/orders/'
    FILE_FORMAT = csv_format
    COMMENT = 'Stage for orders data';

CREATE OR REPLACE STAGE order_items_stage
    URL = 's3://your-bucket-name/raw/order_items/'
    FILE_FORMAT = csv_format
    COMMENT = 'Stage for order items data';

CREATE OR REPLACE STAGE inventory_stage
    URL = 's3://your-bucket-name/raw/inventory/'
    FILE_FORMAT = csv_format
    COMMENT = 'Stage for inventory data';

-- Verify setup
SHOW WAREHOUSES LIKE 'MN_AGRI_WH';
SHOW DATABASES LIKE 'MN_AGRICULTURE_DB';
SHOW SCHEMAS IN DATABASE MN_AGRICULTURE_DB;
SHOW FILE FORMATS IN DATABASE MN_AGRICULTURE_DB;
SHOW STAGES IN DATABASE MN_AGRICULTURE_DB;

-- ============================================================================
-- End of setup script
-- Next: Run load_s3_to_snowflake.sql to load data into RAW tables
-- ============================================================================
