{{ config(
    materialized='view'
) }}

with source as (
    select * from {{ source('raw', 'inventory') }}
),

renamed as (
    select
        -- Primary key
        inventory_id,
        
        -- Foreign keys
        product_id,
        supplier_id,
        
        -- Inventory levels
        stock_level,
        min_stock_level,
        warehouse_location,
        
        -- Dates
        last_restocked_date,
        
        -- Calculate stock status
        case
            when stock_level = 0 then 'Out of Stock'
            when stock_level <= min_stock_level then 'Low Stock'
            when stock_level > min_stock_level * 2 then 'Overstocked'
            else 'Normal'
        end as stock_status,
        
        -- Calculate days since restock
        datediff(day, last_restocked_date, current_date()) as days_since_restock,
        
        -- Calculate stock coverage (simplified)
        case
            when stock_level > 0 
            then stock_level::float / min_stock_level
            else 0
        end as stock_coverage_ratio,
        
        -- Metadata
        current_timestamp() as dbt_loaded_at
        
    from source
)

select * from renamed
