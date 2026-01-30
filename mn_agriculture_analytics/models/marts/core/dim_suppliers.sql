{{ config(
    materialized='table',
    tags=['dimension']
) }}

with stg_suppliers as (
    select * from {{ ref('stg_suppliers') }}
),

final as (
    select
        -- Primary key
        supplier_id,
        
        -- Supplier attributes
        supplier_name,
        supplier_type,
        city,
        region,
        
        -- Contact
        contact_email,
        phone,
        
        -- Performance metrics
        reliability_score,
        avg_delivery_days,
        payment_terms_days,
        
        -- Tenure
        active_since,
        datediff(year, active_since, current_date()) as years_active,
        
        -- Performance categorization
        case
            when reliability_score >= 4.5 then 'Excellent'
            when reliability_score >= 4.0 then 'Good'
            when reliability_score >= 3.5 then 'Fair'
            else 'Poor'
        end as reliability_tier,
        
        case
            when avg_delivery_days <= 7 then 'Fast'
            when avg_delivery_days <= 14 then 'Standard'
            else 'Slow'
        end as delivery_speed_category,
        
        -- Metadata
        dbt_loaded_at,
        current_timestamp() as dbt_updated_at
        
    from stg_suppliers
)

select * from final
