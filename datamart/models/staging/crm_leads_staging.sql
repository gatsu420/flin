{{
    config(
        alias="crm_leads_staging",
        materialized="table"
    )
}}

select
    lead_id,
    case
        when country in ('ID', 'IDN', 'INA', 'Indonesia')
            then coalesce(
                safe_cast(created_at as timestamp),
                safe.parse_timestamp('%d/%m/%Y %H:%M', created_at, 'Asia/Jakarta')
            )
        when country in ('PH', 'PHL', 'Philippines')
            then coalesce(
                safe_cast(created_at as timestamp),
                safe.parse_timestamp('%d/%m/%Y %H:%M', created_at, 'Asia/Manila')
            )
    else coalesce(
            safe_cast(created_at as timestamp),
            safe.parse_timestamp('%d/%m/%Y %H:%M', created_at)
    ) end created_at,
    phone,
    email,
    country,
    source_channel,
    employer_name,
    stated_income,
    lead_status,
from {{ source("flin", "crm_leads") }}
