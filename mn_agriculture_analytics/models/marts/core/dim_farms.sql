{{ config(
    materialized='table',
    tags=['dimension']
) }}

with stg_farms as (
    select * from {{ ref('stg_farms') }}
),

final as (
    select
        -- Primary key
        farm_id,
        
        -- Farm attributes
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
        preferred_payment_method,
        
        -- Customer tenure
        datediff(year, customer_since, current_date()) as years_as_customer,
        datediff(month, customer_since, current_date()) as months_as_customer,
        
        -- Categorization
        case
            when total_acreage < 500 then 'Small'
            when total_acreage < 1500 then 'Medium'
            when total_acreage < 3000 then 'Large'
            else 'Very Large'
        end as acreage_category,
        
        case
            when organic_certified = 'Yes' then true
            else false
        end as is_organic,
        
        -- Regional grouping
        case
            when region in ('Twin Cities Metro') then 'Urban/Metro'
            when region in ('Northern') then 'Northern'
            when region in ('Southern', 'Central') then 'Central/Southern'
            when region in ('Western') then 'Western'
            else 'Other'
        end as region_group,
        
        -- Metadata
        dbt_loaded_at,
        current_timestamp() as dbt_updated_at
        
    from stg_farms
)

select * from final
