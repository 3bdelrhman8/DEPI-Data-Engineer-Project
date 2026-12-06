
  
    

  create  table "logistics_dw"."public_marts"."fact_orders__dbt_tmp"
  
  
    as
  
  (
    with order_items as (

    select
        order_id,
        item_seq,
        product_id,
        seller_id,

        coalesce(item_price, 0)::numeric(10, 2) as price,
        coalesce(freight_value, 0)::numeric(10, 2) as freight_value,

        row_number() over (
            partition by order_id, item_seq
            order by
                item_price desc nulls last,
                freight_value desc nulls last
        ) as item_row_num

    from "logistics_dw"."public_staging"."stg_order_items"

    where order_id is not null
      and item_seq is not null

),

dedup_items as (

    select
        order_id,
        item_seq,
        product_id,
        seller_id,
        price,
        freight_value

    from order_items
    where item_row_num = 1

),

orders as (

    select
        order_id,
        customer_id,
        order_status,
        purchase_ts,
        shipped_ts,
        delivered_ts,
        estimated_delivery_date,

        row_number() over (
            partition by order_id
            order by
                delivered_ts desc nulls last,
                shipped_ts desc nulls last,
                purchase_ts desc nulls last
        ) as order_row_num

    from "logistics_dw"."public_staging"."stg_orders"

    where order_id is not null

),

dedup_orders as (

    select
        order_id,
        customer_id,
        order_status,
        purchase_ts,
        shipped_ts,
        delivered_ts,
        estimated_delivery_date

    from orders
    where order_row_num = 1

),

customers as (

    select
        customer_key,
        customer_id,
        location_id

    from "logistics_dw"."public_marts"."dim_customers"

),

sellers as (

    select
        seller_key,
        seller_id

    from "logistics_dw"."public_marts"."dim_sellers"

),

products as (

    select
        product_key,
        product_id

    from "logistics_dw"."public_marts"."dim_products"

),

locations as (

    select
        location_key,
        location_id

    from "logistics_dw"."public_marts"."dim_locations"

),

dates as (

    select
        date_key,
        full_date

    from "logistics_dw"."public_marts"."dim_date"

),

final as (

    select

        md5(
            cast(oi.order_id as text)
            || '-'
            || cast(oi.item_seq as text)
        ) as order_item_key,

        oi.order_id,
        oi.item_seq,
        o.order_status,

        c.customer_key,
        loc.location_key,
        s.seller_key,
        p.product_key,

        purchase_date.date_key as purchase_date_key,
        shipped_date.date_key as shipped_date_key,
        delivered_date.date_key as delivered_date_key,
        estimated_date.date_key as estimated_date_key,

        oi.price,
        oi.freight_value,

        case
            when o.delivered_ts is not null
             and o.purchase_ts is not null
            then
                cast(o.delivered_ts as date)
                - cast(o.purchase_ts as date)
        end as delivery_days,

        case
            when o.delivered_ts is not null
             and o.estimated_delivery_date is not null
            then (
                cast(o.delivered_ts as date)
                <= o.estimated_delivery_date
            )
        end as is_delivered_on_time

    from dedup_items oi

    left join dedup_orders o
        on oi.order_id = o.order_id

    left join customers c
        on o.customer_id = c.customer_id

    left join sellers s
        on oi.seller_id = s.seller_id

    left join products p
        on oi.product_id = p.product_id

    left join locations loc
        on c.location_id = loc.location_id

    left join dates purchase_date
        on cast(o.purchase_ts as date) = purchase_date.full_date

    left join dates shipped_date
        on cast(o.shipped_ts as date) = shipped_date.full_date

    left join dates delivered_date
        on cast(o.delivered_ts as date) = delivered_date.full_date

    left join dates estimated_date
        on o.estimated_delivery_date = estimated_date.full_date

)

select * from final
  );
  