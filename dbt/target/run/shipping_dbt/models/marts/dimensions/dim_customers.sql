
  
    

  create  table "logistics_dw"."public_marts"."dim_customers__dbt_tmp"
  
  
    as
  
  (
    with customers as (

    select *
    from "logistics_dw"."public_staging"."stg_customers"

),

locations as (

    select
        location_id,
        location_city,
        location_state,
        latitude,
        longitude
    from "logistics_dw"."public_staging"."stg_locations"

),

-- Exact matching: city + state
exact_locations as (

    select
        location_id,
        location_city,
        location_state,
        latitude,
        longitude,

        row_number() over (
            partition by location_city, location_state
            order by
                case
                    when latitude is not null
                     and longitude is not null
                    then 0 else 1
                end,
                location_id
        ) as row_num

    from locations

),

deduplicated_exact_locations as (

    select *
    from exact_locations
    where row_num = 1

),

-- Fallback matching: state only
state_locations as (

    select
        location_id,
        location_state,
        latitude,
        longitude,

        row_number() over (
            partition by location_state
            order by
                case
                    when latitude is not null
                     and longitude is not null
                    then 0 else 1
                end,
                location_id
        ) as row_num

    from locations

),

deduplicated_state_locations as (

    select
        location_id,
        location_state,
        latitude,
        longitude

    from state_locations
    where row_num = 1

),

-- Apply exact matching first, then fallback
joined as (

    select
        c.customer_id,
        c.customer_city,
        c.customer_state,

        coalesce(
            e.location_id,
            s.location_id
        ) as location_id,

        case
            when e.location_id is not null
            then e.latitude
            else s.latitude
        end as latitude,

        case
            when e.location_id is not null
            then e.longitude
            else s.longitude
        end as longitude

    from customers c

    left join deduplicated_exact_locations e
        on c.customer_city = e.location_city
       and c.customer_state = e.location_state

    left join deduplicated_state_locations s
        on c.customer_state = s.location_state

),

deduplicated_customers as (

    select
        customer_id,
        customer_city,
        customer_state,
        location_id,
        latitude,
        longitude,

        row_number() over (
            partition by customer_id
            order by
                case
                    when location_id is not null then 0
                    else 1
                end,
                customer_city,
                customer_state
        ) as row_num

    from joined
    where customer_id is not null

)

select
    md5(cast(customer_id as text)) as customer_key,
    customer_id,
    customer_city,
    customer_state,
    location_id,
    latitude,
    longitude

from deduplicated_customers
where row_num = 1
  );
  