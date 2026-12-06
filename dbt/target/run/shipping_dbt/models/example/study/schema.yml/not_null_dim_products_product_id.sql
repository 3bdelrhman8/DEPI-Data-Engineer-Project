
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    



select product_id
from "logistics_dw"."public_marts"."dim_products"
where product_id is null



  
  
      
    ) dbt_internal_test