{{
    config(
        materialized='table'
    )
}}

-- Dimension: one row per unique product.
-- Aggregates product-level metadata + performance metrics.

with sales as (
    select * from {{ ref('stg_sales_orders') }}
),

product_aggregates as (
    select
        product_sku,
        product_name,
        product_category,
        avg(unit_price_usd)                  as avg_unit_price_usd,
        sum(order_quantity)                  as total_units_sold,
        sum(order_total_usd)                 as total_revenue_usd,
        count(distinct order_id)             as total_orders
    from sales
    group by product_sku, product_name, product_category
)

select
    product_sku                              as product_key,
    product_name,
    product_category,
    avg_unit_price_usd,
    total_units_sold,
    total_revenue_usd,
    total_orders,
    current_timestamp                        as dim_loaded_at

from product_aggregates