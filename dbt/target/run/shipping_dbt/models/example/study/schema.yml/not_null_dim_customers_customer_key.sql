
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    



select customer_key
from "logistics_dw"."public_marts"."dim_customers"
where customer_key is null



  
  
      
    ) dbt_internal_test