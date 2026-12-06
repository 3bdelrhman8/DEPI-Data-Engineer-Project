
  create view "logistics_dw"."public_staging"."stg_order_items__dbt_tmp"
    
    
  as (
    with source as (

    select * from "logistics_dw"."raw"."order_items"

),

renamed as (

    select
        
        cast(order_id as varchar) as order_id,
        cast(item_seq as integer) as item_seq,
        cast(product_id as varchar) as product_id,
        cast(seller_id as varchar) as seller_id,

        
        cast(price as numeric(10, 2)) as item_price,
        cast(freight_value as numeric(10, 2)) as freight_value,
        cast(coalesce(price, 0) + coalesce(freight_value, 0) as numeric(10, 2)) as total_item_amount

    from source

)

select * from renamed
  );