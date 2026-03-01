with sales as (

    select
        customerid,
        stockcode,
        cast(invoicedate as date) as date_day,
        quantity,
        unitprice,
        quantity * unitprice as sales_amount
    from {{ ref('stg_online_retail') }}

    where customerid is not null
      and stockcode is not null
      and quantity > 0
      and unitprice > 0

)

select *
from sales
