
  
    

  create  table "logistics_dw"."public_marts"."dim_sellers__dbt_tmp"
  
  
    as
  
  (
    with sellers as (

    select *
    from "logistics_dw"."public_staging"."stg_sellers"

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
        s.seller_id,
        s.seller_city,
        s.seller_state,

        coalesce(
            e.location_id,
            sl.location_id
        ) as location_id,

        case
            when e.location_id is not null
            then e.latitude
            else sl.latitude
        end as latitude,

        case
            when e.location_id is not null
            then e.longitude
            else sl.longitude
        end as longitude

    from sellers s

    left join deduplicated_exact_locations e
        on s.seller_city = e.location_city
       and s.seller_state = e.location_state

    left join deduplicated_state_locations sl
        on s.seller_state = sl.location_state

),

deduplicated_sellers as (

    select
        seller_id,
        seller_city,
        seller_state,
        location_id,
        latitude,
        longitude,

        row_number() over (
            partition by seller_id
            order by
                case
                    when location_id is not null then 0
                    else 1
                end,
                seller_city,
                seller_state
        ) as row_num

    from joined
    where seller_id is not null

)

select
    md5(cast(seller_id as text)) as seller_key,
    seller_id,
    seller_city,
    seller_state,
    location_id,
    latitude,
    longitude

from deduplicated_sellers
where row_num = 1
  );
  