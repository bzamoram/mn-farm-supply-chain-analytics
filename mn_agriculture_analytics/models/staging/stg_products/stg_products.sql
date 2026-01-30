{{ config(
    materialized='view'
) }}

with source as (
    select * from {{ source('raw', 'products') }}
),

renamed as (
    select
        -- Primary key
        product_id,
        
        -- Product details
        product_name,
        category,
        
        -- Pricing
        unit_price,
        unit_of_measure,
        
        -- Supply chain metadata
        supplier_lead_time_days,
        reorder_point,
        storage_temp_required,
        
        -- Add metadata
        current_timestamp() as dbt_loaded_at
        
    from source
)

select * from renamed
