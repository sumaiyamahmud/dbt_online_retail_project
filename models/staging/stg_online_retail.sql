with source as (
    select *
    from {{ source('raw', 'online_retail') }}
),

cleaned as (
    select
        invoiceno,
        stockcode,
        description,
        -- cast quantity to integer and remove negatives
        case 
            when quantity::integer > 0 then quantity::integer 
            else null 
        end as quantity,
        -- cast unitprice to numeric and remove negatives
        case 
            when unitprice::numeric > 0 then unitprice::numeric 
            else null 
        end as unitprice,
        customerid,
        country,
        invoicedate::date as invoicedate
    from source
    where invoiceno is not null
)

select *
from cleaned
