{{ config(
    materialized='table',
    tags=['dimension']
) }}

with stg_products as (
    select * from {{ ref('stg_products') }}
),

final as (
    select
        -- Primary key
        product_id,
        
        -- Product attributes
        product_name,
        category,
        unit_of_measure,
        
        -- Pricing
        unit_price,
        
        -- Supply chain attributes
        supplier_lead_time_days,
        reorder_point,
        storage_temp_required,
        
        -- Categorization flags
        case
            when category in ('Crop Seeds', 'Fertilizers', 'Crop Protection') 
            then 'Crop Inputs'
            when category in ('Equipment', 'Equipment Parts') 
            then 'Equipment'
            when category in ('Livestock Feed', 'Dairy Supplies') 
            then 'Livestock Inputs'
            when category = 'Precision Ag Tech' 
            then 'Technology'
            else 'Other'
        end as product_category_group,
        
        case
            when unit_price < 500 then 'Low'
            when unit_price < 5000 then 'Medium'
            when unit_price < 50000 then 'High'
            else 'Very High'
        end as price_tier,
        
        -- Metadata
        dbt_loaded_at,
        current_timestamp() as dbt_updated_at
        
    from stg_products
)

select * from final
