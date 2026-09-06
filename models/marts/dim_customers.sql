{{
    config(
        materialized='table'
    )
}}

-- Dimension: one row per unique customer.
-- Derived from stg_sales_orders — we don't join to any customer master table
-- since we don't have one yet. If a real customers master table is added later,
-- this model becomes the place to enrich (SCD Type 1 update-in-place).

with sales as (
    select * from {{ ref('stg_sales_orders') }}
),

customer_aggregates as (
    select
        customer_id,
        min(order_date)                      as first_order_date,
        max(order_date)                      as last_order_date,
        count(distinct order_id)             as total_orders,
        sum(order_total_usd)                 as lifetime_revenue_usd
    from sales
    group by customer_id
)

select
    customer_id                              as customer_key,
    first_order_date,
    last_order_date,
    total_orders,
    lifetime_revenue_usd,
    current_timestamp                        as dim_loaded_at

from customer_aggregates