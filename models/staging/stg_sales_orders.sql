{{
    config(
        materialized='view'
    )
}}

with source as (

    select * from {{ source('raw', 'sales_orders') }}

),

renamed as (

    select
        order_id,
        customer_id,
        sku            as product_sku,
        product_name,
        category       as product_category,
        region         as sales_region,
        channel        as sales_channel,
        order_date,
        loaded_at      as row_loaded_at,
        quantity       as order_quantity,
        unit_price     as unit_price_usd,
        total_amount   as order_total_usd,
        load_run_id    as source_run_id

    from source

)

select * from renamed