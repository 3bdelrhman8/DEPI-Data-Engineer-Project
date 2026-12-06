
  create view "logistics_dw"."public_staging"."stg_sellers__dbt_tmp"
    
    
  as (
    with source as (

    select * from "logistics_dw"."raw"."sellers"

),

renamed as (

    select
        
        cast(seller_id as varchar) as seller_id,

        
        lower(trim(cast(city as varchar))) as seller_city,
        upper(trim(cast(state as varchar))) as seller_state

    from source

)

select * from renamed
  );