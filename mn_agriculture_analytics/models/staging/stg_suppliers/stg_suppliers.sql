{{ config(
    materialized='view'
) }}

with source as (
    select * from {{ source('raw', 'suppliers') }}
),

renamed as (
    select
        -- Primary key
        supplier_id,
        
        -- Supplier details
        supplier_name,
        supplier_type,
        city,
        region,
        
        -- Contact information
        contact_email,
        phone,
        
        -- Performance metrics
        reliability_score,
        avg_delivery_days,
        payment_terms_days,
        
        -- Metadata
        active_since,
        current_timestamp() as dbt_loaded_at
        
    from source
)

select * from renamed