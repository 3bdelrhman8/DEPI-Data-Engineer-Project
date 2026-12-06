
  create view "logistics_dw"."public_staging"."stg_customers__dbt_tmp"
    
    
  as (
    with source as (

    select * from "logistics_dw"."raw"."customers"

),

renamed as (

    select
        
        cast(customer_id as varchar) as customer_id,

        
        lower(trim(cast(city as varchar))) as customer_city,
        upper(trim(cast(state as varchar))) as customer_state

    from source

)

select * from renamed
  );