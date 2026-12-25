{{
    config(
        alias="loans_staging",
        materialized="table"
    )
}}

select
    *
from {{ source("flin", "loans") }}
