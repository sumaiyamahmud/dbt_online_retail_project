with dates as (

    select distinct
        cast(invoicedate as date) as date_day
    from {{ ref('stg_online_retail') }}
    where invoicedate is not null

),

date_parts as (

    select
        date_day,
        extract(year from date_day) as year,
        extract(month from date_day) as month,
        to_char(date_day, 'Month') as month_name,
        extract(day from date_day) as day,
        to_char(date_day, 'Day') as day_of_week,
        extract(week from date_day) as week
    from dates

)

select *
from date_parts
