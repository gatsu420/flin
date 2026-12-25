{{
    config(
        alias="afpi_p2p_staging",
        materialized="table"
    )
}}

select
    *
from {{ source("flin", "afpi_p2p") }}
