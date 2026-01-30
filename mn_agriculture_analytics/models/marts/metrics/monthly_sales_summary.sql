{{ config(
    materialized='table',
    tags=['metrics', 'reporting']
) }}

with fct_orders as (
    select * from {{ ref('fct_orders') }}
),

final as (
    select
        -- Time dimensions
        order_year,
        order_month,
        order_month_start,
        season,
        
        -- Region
        farm_region,
        
        -- Order metrics
        count(distinct order_id) as total_orders,
        count(distinct case when is_delivered then order_id end) as delivered_orders,
        count(distinct case when is_cancelled then order_id end) as cancelled_orders,
        count(distinct farm_id) as unique_customers,
        count(distinct supplier_id) as unique_suppliers,
        
        -- Revenue metrics
        sum(gross_order_total) as gross_revenue,
        sum(total_discount_amount) as total_discounts,
        sum(net_order_total) as net_revenue,
        avg(net_order_total) as avg_order_value,
        
        -- Product metrics
        sum(total_quantity) as total_units_sold,
        sum(total_line_items) as total_line_items,
        avg(unique_products) as avg_products_per_order,
        
        -- Delivery performance
        avg(delivery_delay_days) as avg_delivery_delay_days,
        sum(case when on_time_delivery then 1 else 0 end)::float / 
            nullif(count(case when is_delivered then 1 end), 0) * 100 as on_time_delivery_rate,
        
        -- Rush orders
        sum(case when is_rush_order then 1 else 0 end) as rush_orders_count,
        sum(case when is_rush_order then 1 else 0 end)::float / 
            nullif(count(*), 0) * 100 as rush_order_percentage,
        
        -- Metadata
        current_timestamp() as dbt_updated_at
        
    from fct_orders
    where order_status in ('Delivered', 'Cancelled')  -- Exclude pending/processing
    group by 
        order_year,
        order_month,
        order_month_start,
        season,
        farm_region
)

select * from final
order by order_year desc, order_month desc, farm_region
