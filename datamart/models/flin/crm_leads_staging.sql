{{
    config(
        alias="crm_leads_staging",
        materialized="table"
    )
}}

select
    * replace(
        trim(
            regexp_replace(
                regexp_replace(initcap(trim(full_name)), r'Bpk.|Ibu|Mr.|Ms.', ''),
                r'\s+',
                ' '
            )
        ) as full_name,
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
        ) end as created_at,
        case
            when country in ('ID', 'IDN', 'INA', 'Indonesia')
                then regexp_replace(
                    replace(replace(phone, ' ', ''), '-', ''),
                    r'^(\+?62|0)', '+62'
                )
            when country in ('PH', 'PHL', 'Philippines')
                then regexp_replace(
                    replace(replace(phone, ' ', ''), '-', ''),
                    r'^(\+?63|0)', '+63'
                )
        else phone end as phone,
        trim(regexp_replace(lower(email), r'\+[^@]*@', '@')) as email,
        case
            when country in ('ID', 'IDN', 'INA', 'Indonesia') then 'ID'
            when country in ('PH', 'PHL', 'Philippines') then 'PH'
        else country end as country,
        case
            when stated_income like '% jt'
                then cast(round(cast(replace(replace(stated_income, ' jt', ''), ',', '.') as float64)*1000000, 0) as string)
            when stated_income like 'Rp %'
                then replace(replace(stated_income, 'Rp ', ''), '.', '')
            when stated_income like '%k'
                then cast(cast(replace(stated_income, 'k', '') as int)*1000 as string)
            when stated_income like 'PHP %'
                then replace(replace(stated_income, 'PHP ', ''), ',', '')
        else stated_income end as stated_income
    )
    --
    -- lead_id,
    -- case
    --     when country in ('ID', 'IDN', 'INA', 'Indonesia')
    --         then coalesce(
    --             safe_cast(created_at as timestamp),
    --             safe.parse_timestamp('%d/%m/%Y %H:%M', created_at, 'Asia/Jakarta')
    --         )
    --     when country in ('PH', 'PHL', 'Philippines')
    --         then coalesce(
    --             safe_cast(created_at as timestamp),
    --             safe.parse_timestamp('%d/%m/%Y %H:%M', created_at, 'Asia/Manila')
    --         )
    -- else coalesce(
    --         safe_cast(created_at as timestamp),
    --         safe.parse_timestamp('%d/%m/%Y %H:%M', created_at)
    -- ) end created_at,
    -- case
    --     when country in ('ID', 'IDN', 'INA', 'Indonesia')
    --         then regexp_replace(
    --             replace(replace(phone, ' ', ''), '-', ''),
    --             r'^(\+?62|0)', '+62'
    --         )
    --     when country in ('PH', 'PHL', 'Philippines')
    --         then regexp_replace(
    --             replace(replace(phone, ' ', ''), '-', ''),
    --             r'^(\+?63|0)', '+63'
    --         )
    -- else phone end phone,
    -- regexp_replace(lower(email), r'\+[^@]*@', '@') email,
    -- case
    --     when country in ('ID', 'IDN', 'INA', 'Indonesia') then 'ID'
    --     when country in ('PH', 'PHL', 'Philippines') then 'PH'
    -- else country end country,
    -- source_channel,
    -- employer_name,
    -- case
    --     when stated_income like '% jt'
    --         then cast(round(cast(replace(replace(stated_income, ' jt', ''), ',', '.') as float64)*1000000, 0) as string)
    --     when stated_income like 'Rp %'
    --         then replace(replace(stated_income, 'Rp ', ''), '.', '')
    --     when stated_income like '%k'
    --         then cast(cast(replace(stated_income, 'k', '') as int)*1000 as string)
    --     when stated_income like 'PHP %'
    --         then replace(replace(stated_income, 'PHP ', ''), ',', '')
    -- else stated_income end stated_income,
    -- lead_status,
from {{ source("flin", "crm_leads") }}
