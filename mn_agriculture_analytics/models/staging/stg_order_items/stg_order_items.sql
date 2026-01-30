{{ config(
    materialized='view'
) }}

with source as (
    select * from {{ source('raw', 'order_items') }}
),

renamed as (
    select
        -- Primary key
        item_id,
        
        -- Foreign keys
        order_id,
        product_id,
        
        -- Line item details
        quantity,
        unit_price,
        discount_percent,
        line_total,
        
        -- Calculate discount amount
        (quantity * unit_price * discount_percent / 100) as discount_amount,
        
        -- Calculate pre-discount total
        (quantity * unit_price) as gross_amount,
        
        -- Validate calculation
        case
            when abs(line_total - (quantity * unit_price * (1 - discount_percent / 100))) < 0.01
            then true
            else false
        end as line_total_validated,
        
        -- Metadata
        current_timestamp() as dbt_loaded_at
        
    from source
)

select * from renamed
