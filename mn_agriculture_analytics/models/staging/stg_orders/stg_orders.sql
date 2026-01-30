{{ config(
    materialized='view'
) }}

with source as (
    select * from {{ source('raw', 'orders') }}
),

renamed as (
    select
        -- Primary key
        order_id,
        
        -- Foreign keys
        farm_id,
        supplier_id,
        
        -- Order dates
        order_date,
        expected_delivery_date,
        actual_delivery_date,
        
        -- Order details
        order_status,
        payment_method,
        rush_order,
        
        -- Delivery location
        delivery_county,
        delivery_region,
        
        -- Calculate delivery performance
        case 
            when actual_delivery_date is not null 
            then datediff(day, expected_delivery_date, actual_delivery_date)
            else null
        end as delivery_delay_days,
        
        case
            when order_status = 'Delivered' and actual_delivery_date <= expected_delivery_date
            then true
            else false
        end as on_time_delivery,
        
        -- Metadata
        current_timestamp() as dbt_loaded_at
        
    from source
)

select * from renamed
