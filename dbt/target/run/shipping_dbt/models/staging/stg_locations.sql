
  create view "logistics_dw"."public_staging"."stg_locations__dbt_tmp"
    
    
  as (
    with source as (

    select * from "logistics_dw"."raw"."locations"

),

renamed as (

    select
        
        cast(location_id as varchar) as location_id,

        
        lower(trim(cast(city as varchar))) as location_city,
        upper(trim(cast(state as varchar))) as location_state,

        
        cast(latitude as double precision) as latitude,
        cast(longitude as double precision) as longitude

    from source

)

select * from renamed
  );