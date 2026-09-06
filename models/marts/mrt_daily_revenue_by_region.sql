{{
    config(
        materialized='table'
    )
}}

-- Mart: business-ready aggregate of daily revenue per region.
-- Answers: "What's the daily sales trend by region?"
-- Used by BI tools like Tableau, Metabase, Looker, QuickSight.

with sales as (
    select * from {{ ref('fct_sales_orders') }}
)

select
    order_date,
    sales_region,
    count(distinct order_key)               as total_orders,
    sum(order_quantity)                     as total_units,
    sum(order_total_usd)                    as total_revenue_usd,
    avg(order_total_usd)                    as avg_order_value_usd
from sales
group by order_date, sales_region
order by order_date desc, total_revenue_usd desc