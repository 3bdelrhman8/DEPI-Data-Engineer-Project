
  create view "logistics_dw"."public_staging"."stg_orders__dbt_tmp"
    
    
  as (
    with source_orders as (

    select *
    from "logistics_dw"."raw"."orders"

),

cleaned_orders as (

    select
        cast(order_id as varchar) as order_id,
        cast(customer_id as varchar) as customer_id,
        lower(trim(cast(order_status as varchar))) as order_status,
        cast(purchase_ts as timestamp) as purchase_ts,
        cast(shipped_ts as timestamp) as shipped_ts,
        cast(delivered_ts as timestamp) as delivered_ts,
        cast(estimated_delivery_date as date) as estimated_delivery_date

    from source_orders
    where order_id is not null

)

select *
from cleaned_orders
  );