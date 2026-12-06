
  create view "logistics_dw"."public_staging"."stg_weather__dbt_tmp"
    
    
  as (
    with source as (

    select * from "logistics_dw"."raw"."weather_data_cleaned"

),

renamed as (

    select
    
        cast(location_id as varchar) as location_id,

        
        cast(weather_date as date) as weather_date,

        
        cast(temp_max_c as numeric(5, 2)) as temp_max_c,
        cast(temp_min_c as numeric(5, 2)) as temp_min_c,
        cast(coalesce(temp_max_c, 0) - coalesce(temp_min_c, 0) as numeric(5, 2)) as temp_range_c,
        cast(precipitation_mm as numeric(7, 2)) as precipitation_mm

    from source

)

select * from renamed
  );