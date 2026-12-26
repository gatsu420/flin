{{
    config(
        alias="lender_master_staging",
        materialized="table"
    )
}}

select
    l.* except(known_aliases),
    alias
from {{ source("flin", "lender_master") }} l
cross join unnest(split(l.known_aliases, '|')) alias
