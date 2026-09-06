{{
    config(
        materialized='table'
    )
}}

-- Fact: one row per sales order. Joined via keys to dim_customers and dim_products.
-- This is the "transactional" table — grain = one order per row.
-- Aggregations happen downstream in marts, never here.

with sales as (
    select * from {{ ref('stg_sales_orders') }}
)

select
    -- Business keys
    order_id                       as order_key,

    -- Foreign keys to dimensions
    customer_id                    as customer_key,
    product_sku                    as product_key,

    -- Dates
    order_date,
    row_loaded_at,

    -- Attributes (denormalized for query convenience)
    sales_region,
    sales_channel,

    -- Measures
    order_quantity,
    unit_price_usd,
    order_total_usd,

    -- Lineage
    source_run_id

from sales