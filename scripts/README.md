# Setup Scripts

This folder contains SQL scripts for setting up the Snowflake environment and loading data.

## Scripts

### 1. `setup_snowflake.sql`
**Purpose**: Create Snowflake infrastructure  
**What it does**:
- Creates warehouse (`MN_AGRI_WH`)
- Creates database (`MN_AGRICULTURE_DB`)
- Creates schemas (RAW, STAGING, ANALYTICS)
- Creates file format for CSV files
- Creates external stages pointing to S3

**Run this FIRST** before loading data.

### 2. `load_s3_to_snowflake.sql`
**Purpose**: Load data from S3 into Snowflake RAW tables  
**What it does**:
- Creates RAW tables with proper schemas
- Copies data from S3 stages into tables
- Verifies row counts

**Run this SECOND** after setup is complete.

## Usage

### From Snowflake Web UI:
1. Open Snowflake worksheets
2. Copy and paste `setup_snowflake.sql`
3. Update S3 bucket URLs in the stages section
4. Execute script
5. Copy and paste `load_s3_to_snowflake.sql`
6. Execute script
7. Verify data loaded correctly

### From SnowSQL CLI:
```bash
snowsql -a your-account -u your-username
!source scripts/setup_snowflake.sql
!source scripts/load_s3_to_snowflake.sql
```
---

## Prerequisites

- AWS S3 bucket with CSV files uploaded
- Snowflake account with ACCOUNTADMIN role
- S3 bucket configured for Snowflake access (IAM policies)

**Notes**

- Update S3 URLs in setup_snowflake.sql with your actual bucket name
- Ensure AWS credentials are configured for Snowflake
- Scripts are idempotent (safe to run multiple times)