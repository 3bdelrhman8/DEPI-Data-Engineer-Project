
  
    

  create  table "logistics_dw"."public_marts"."fact_weather__dbt_tmp"
  
  
    as
  
  (
    with weather as (

    select
        location_id,
        cast(weather_date as date) as weather_date,
        temp_max_c,
        temp_min_c,
        precipitation_mm,

        row_number() over (
            partition by location_id, cast(weather_date as date)
            order by
                case
                    when temp_max_c is not null
                      or temp_min_c is not null
                      or precipitation_mm is not null
                    then 0
                    else 1
                end,
                temp_max_c desc nulls last,
                temp_min_c desc nulls last
        ) as row_num

    from "logistics_dw"."public_staging"."stg_weather"

    where location_id is not null
      and weather_date is not null

),

deduplicated as (

    select
        location_id,
        weather_date,
        temp_max_c,
        temp_min_c,
        precipitation_mm

    from weather
    where row_num = 1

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

)

select

    md5(
        cast(w.location_id as text)
        || '-'
        || cast(w.weather_date as text)
    ) as weather_key,

    loc.location_key,
    d.date_key as weather_date_key,

    w.temp_max_c,
    w.temp_min_c,
    w.precipitation_mm

from deduplicated as w

inner join locations as loc
    on w.location_id = loc.location_id

inner join dates as d
    on w.weather_date = d.full_date
  );
  