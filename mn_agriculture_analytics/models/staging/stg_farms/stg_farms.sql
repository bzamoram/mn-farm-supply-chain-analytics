{{ config(
    materialized='view'
) }}

with source as (
    select * from {{ source('raw', 'farms') }}
),

renamed as (
    select
        -- Primary key
        farm_id,
        
        -- Farm details
        farm_name,
        farm_type,
        farm_size_category,
        total_acreage,
        
        -- Location
        county,
        region,
        
        -- Characteristics
        organic_certified,
        customer_since,
        annual_revenue_tier,
        
        -- Payment preferences
        preferred_payment_method,
        
        -- Metadata
        current_timestamp() as dbt_loaded_at
        
    from source
)

select * from renamed
