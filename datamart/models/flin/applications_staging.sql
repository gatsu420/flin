{{
    config(
        alias="applications_staging",
        materialized="table"
    )
}}

select
    * replace(
        case country
            when 'ID' then timestamp_sub(applied_at, interval 7 hour)
            when 'PH' then timestamp_sub(applied_at, interval 8 hour)
        else applied_at end as applied_at,
        case country
            when 'ID' then timestamp_sub(decision_at, interval 7 hour)
            when 'PH' then timestamp_sub(decision_at, interval 8 hour)
        else decision_at end as decision_at
    )
from {{ source("flin", "applications") }}
