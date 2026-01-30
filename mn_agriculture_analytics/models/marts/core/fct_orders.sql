{{ config(
    materialized='table',
    tags=['fact']
) }}

with stg_orders as (
    select * from {{ ref('stg_orders') }}
),

stg_order_items as (
    select * from {{ ref('stg_order_items') }}
),

stg_products as (
    select * from {{ ref('stg_products') }}
),

stg_farms as (
    select * from {{ ref('stg_farms') }}
),

stg_suppliers as (
    select * from {{ ref('stg_suppliers') }}
),

-- Aggregate order items to order level
order_totals as (
    select
        order_id,
        count(distinct item_id) as total_line_items,
        count(distinct product_id) as unique_products,
        sum(quantity) as total_quantity,
        sum(gross_amount) as gross_order_total,
        sum(discount_amount) as total_discount_amount,
        sum(line_total) as net_order_total,
        avg(discount_percent) as avg_discount_percent
    from stg_order_items
    group by order_id
),

final as (
    select
        -- Primary key
        o.order_id,
        
        -- Foreign keys (dimensional references)
        o.farm_id,
        o.supplier_id,
        
        -- Date dimensions
        o.order_date,
        extract(year from o.order_date) as order_year,
        extract(month from o.order_date) as order_month,
        extract(quarter from o.order_date) as order_quarter,
        extract(dayofweek from o.order_date) as order_day_of_week,
        date_trunc('month', o.order_date) as order_month_start,
        
        -- Order attributes
        o.order_status,
        o.payment_method,
        o.rush_order,
        o.delivery_county,
        o.delivery_region,
        
        -- Delivery performance
        o.expected_delivery_date,
        o.actual_delivery_date,
        o.delivery_delay_days,
        o.on_time_delivery,
        
        -- Order metrics from line items
        ot.total_line_items,
        ot.unique_products,
        ot.total_quantity,
        ot.gross_order_total,
        ot.total_discount_amount,
        ot.net_order_total,
        ot.avg_discount_percent,
        
        -- Add farm context
        f.farm_type,
        f.region as farm_region,
        f.farm_size_category,
        
        -- Add supplier context
        s.supplier_name,
        s.reliability_score as supplier_reliability,
        
        -- Add product category (most common in order)
        p.category as primary_product_category,
        
        -- Flags
        case when o.rush_order = 'Yes' then true else false end as is_rush_order,
        case when o.order_status = 'Delivered' then true else false end as is_delivered,
        case when o.order_status = 'Cancelled' then true else false end as is_cancelled,
        
        -- Seasonal flag (planting and harvest seasons)
        case
            when extract(month from o.order_date) in (4, 5) then 'Spring Planting'
            when extract(month from o.order_date) in (9, 10) then 'Fall Harvest'
            when extract(month from o.order_date) in (11, 12, 1, 2) then 'Winter'
            else 'Summer'
        end as season,
        
        -- Metadata
        o.dbt_loaded_at,
        current_timestamp() as dbt_updated_at
        
    from stg_orders o
    left join order_totals ot on o.order_id = ot.order_id
    left join stg_farms f on o.farm_id = f.farm_id
    left join stg_suppliers s on o.supplier_id = s.supplier_id
    left join stg_order_items oi on o.order_id = oi.order_id
    left join stg_products p on oi.product_id = p.product_id
    
    -- Get the first product for category (simplified approach)
    qualify row_number() over (partition by o.order_id order by oi.item_id) = 1
)

select * from final
