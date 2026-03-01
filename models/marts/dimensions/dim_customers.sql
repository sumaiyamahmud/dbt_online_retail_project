with source as (

    select *
    from {{ ref('stg_online_retail') }}

),

customers as (

    select distinct
        customerid
    from source
    where customerid is not null

)

select *
from customers
