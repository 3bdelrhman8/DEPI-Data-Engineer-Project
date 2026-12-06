
  
    

  create  table "logistics_dw"."public_marts"."dim_products__dbt_tmp"
  
  
    as
  
  (
    with products as (

    select *
    from "logistics_dw"."public_staging"."stg_products"

),

deduplicated as (

    select
        product_id,
        product_category,
        product_weight_g,
        product_weight_kg,

        case
            when product_weight_kg is null
              or product_weight_kg <= 0
                then 'unknown'

            when product_weight_kg < 1
                then 'light (< 1 kg)'

            when product_weight_kg < 5
                then 'medium (1 - 5 kg)'

            when product_weight_kg < 20
                then 'heavy (5 - 20 kg)'

            else 'oversized (>= 20 kg)'
        end as weight_category,

        row_number() over (
            partition by product_id
            order by
                case
                    when product_category is not null
                     and product_weight_g is not null
                    then 0
                    else 1
                end,
                product_category,
                product_weight_g desc nulls last
        ) as row_num

    from products
    where product_id is not null

)

select
    md5(cast(product_id as text)) as product_key,
    product_id,
    product_category,
    product_weight_g,
    product_weight_kg,
    weight_category

from deduplicated
where row_num = 1
  );
  