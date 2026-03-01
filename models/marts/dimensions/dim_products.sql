select
    stockcode,
    description
from {{ ref('stg_online_retail') }}
where stockcode is not null
group by stockcode, description
