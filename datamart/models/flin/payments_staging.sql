{{
    config(
        alias="payments_staging",
        materialized="table"
    )
}}

select
    *
from {{ source("flin", "payments") }}
where true
qualify row_number() over(
    partition by payment_id
    order by ingested_at desc
) = 1
