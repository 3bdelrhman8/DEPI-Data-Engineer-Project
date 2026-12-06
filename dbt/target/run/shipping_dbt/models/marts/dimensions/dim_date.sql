
  
    

  create  table "logistics_dw"."public_marts"."dim_date__dbt_tmp"
  
  
    as
  
  (
    with order_dates as (

    select cast(purchase_ts as date) as dt
    from "logistics_dw"."public_staging"."stg_orders"
    where purchase_ts is not null

    union

    select cast(shipped_ts as date) as dt
    from "logistics_dw"."public_staging"."stg_orders"
    where shipped_ts is not null

    union

    select cast(delivered_ts as date) as dt
    from "logistics_dw"."public_staging"."stg_orders"
    where delivered_ts is not null

    union

    select cast(estimated_delivery_date as date) as dt
    from "logistics_dw"."public_staging"."stg_orders"
    where estimated_delivery_date is not null

),

weather_dates as (

    select cast(weather_date as date) as dt
    from "logistics_dw"."public_staging"."stg_weather"
    where weather_date is not null

),

bounds as (

    select
        min(dt) as min_date,
        max(dt) as max_date
    from (
        select dt from order_dates
        union
        select dt from weather_dates
    ) as all_dates

),

date_spine as (

    select generate_series(min_date, max_date, interval '1 day')::date as full_date
    from bounds
    where min_date is not null
      and max_date is not null

)

select
    cast(to_char(full_date, 'YYYYMMDD') as integer) as date_key,
    full_date,
    extract(year from full_date)::integer as year,
    extract(quarter from full_date)::integer as quarter,
    extract(month from full_date)::integer as month,
    trim(to_char(full_date, 'Month')) as month_name,
    extract(day from full_date)::integer as day,
    trim(to_char(full_date, 'Day')) as day_name,
    extract(isodow from full_date)::integer as day_of_week,

    case
        when extract(isodow from full_date) in (6, 7)
        then true
        else false
    end as is_weekend

from date_spine
order by full_date
  );
  