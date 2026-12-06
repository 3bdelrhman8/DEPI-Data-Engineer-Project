
  
    

  create  table "logistics_dw"."public_marts"."dim_locations__dbt_tmp"
  
  
    as
  
  (
    with locations as (

    select *
    from "logistics_dw"."public_staging"."stg_locations"

),

deduplicated as (

    select
        location_id,
        location_state as state,
        location_city as city,
        latitude,
        longitude,

        row_number() over (
            partition by location_id
            order by
                case
                    when latitude is not null
                     and longitude is not null
                    then 0
                    else 1
                end,
                location_city,
                location_state
        ) as row_num

    from locations
    where location_id is not null

)

select
    md5(cast(location_id as text)) as location_key,
    location_id,
    state,
    city,
    latitude,
    longitude

from deduplicated
where row_num = 1
  );
  