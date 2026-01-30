{{ config(
    materialized='table',
    tags=['metrics', 'reporting']
) }}

with fct_orders as (
    select * from {{ ref('fct_orders') }}
),

dim_suppliers as (
    select * from {{ ref('dim_suppliers') }}
),

supplier_metrics as (
    select
        supplier_id,
        
        -- Order volume
        count(distinct order_id) as total_orders,
        count(distinct case when is_delivered then order_id end) as delivered_orders,
        count(distinct farm_id) as unique_customers,
        
        -- Revenue
        sum(net_order_total) as total_revenue,
        avg(net_order_total) as avg_order_value,
        
        -- Delivery performance
        avg(case when is_delivered then delivery_delay_days end) as avg_delivery_delay,
        sum(case when on_time_delivery then 1 else 0 end)::float / 
            nullif(sum(case when is_delivered then 1 end), 0) * 100 as on_time_rate,
        
        -- Recent activity
        max(order_date) as last_order_date,
        datediff(day, max(order_date), current_date()) as days_since_last_order
        
    from fct_orders
    group by supplier_id
),

final as (
    select
        -- Supplier info
        s.supplier_id,
        s.supplier_name,
        s.supplier_type,
        s.city,
        s.region,
        s.reliability_score,
        s.reliability_tier,
        s.avg_delivery_days as promised_avg_delivery_days,
        s.delivery_speed_category,
        s.years_active,
        
        -- Performance metrics
        sm.total_orders,
        sm.delivered_orders,
        sm.unique_customers,
        sm.total_revenue,
        sm.avg_order_value,
        sm.avg_delivery_delay,
        sm.on_time_rate,
        sm.last_order_date,
        sm.days_since_last_order,
        
        -- Performance vs promise
        sm.avg_delivery_delay - s.avg_delivery_days as delivery_variance,
        
        -- Categorize supplier status
        case
            when sm.days_since_last_order <= 30 then 'Active'
            when sm.days_since_last_order <= 90 then 'Recently Active'
            when sm.days_since_last_order <= 180 then 'Inactive'
            else 'Dormant'
        end as supplier_status,
        
        -- Overall score (0-100)
        (
            (sm.on_time_rate * 0.4) + 
            (s.reliability_score * 20 * 0.3) + 
            (case 
                when sm.avg_delivery_delay <= 0 then 100
                when sm.avg_delivery_delay <= 2 then 80
                when sm.avg_delivery_delay <= 5 then 60
                else 40
            end * 0.3)
        ) as overall_performance_score,
        
        -- Metadata
        current_timestamp() as dbt_updated_at
        
    from dim_suppliers s
    left join supplier_metrics sm on s.supplier_id = sm.supplier_id
)

select * from final
order by total_revenue desc nulls last
