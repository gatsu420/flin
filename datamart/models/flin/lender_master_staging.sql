{{
    config(
        alias="lender_master_staging",
        materialized="table"
    )
}}

select
    *
from {{ source("flin", "lender_master") }}
