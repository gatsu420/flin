{{
    config(
        alias="cic_ph_staging",
        materialized="table"
    )
}}

select
    *
from {{ source("flin", "cic_ph") }}
