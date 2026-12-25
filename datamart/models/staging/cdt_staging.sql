{{
    config(
        alias="cdt_staging",
        materialized="table"
    )
}}

select
    concat("CDT_", _TABLE_SUFFIX) table_name,
    *
from {{ source("flin", "CDT_*") }}
