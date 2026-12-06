
  create view "logistics_dw"."public_staging"."stg_products__dbt_tmp"
    
    
  as (
    with source as (

    select * from "logistics_dw"."raw"."products"

),

renamed as (

    select
        
        cast(product_id as varchar) as product_id,

        
        lower(trim(cast(category as varchar))) as product_category,

        
        cast(weight_g as numeric(10, 2)) as product_weight_g,
        cast(coalesce(weight_g, 0) / 1000.0 as numeric(10, 3)) as product_weight_kg

    from source

)

select * from renamed
  );