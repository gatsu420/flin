{{
    config(
        alias="dim_customer",
        materialized="table"
    )
}}

select
  full_name,
  phone,
  email,
  country,
  employer_name,
  lead_id,
  stated_income total_income,
  source_channel lead_channel,
  lead_status,
  created_at lead_created_at,
from {{ ref('crm_leads_staging') }}
where true
qualify row_number() over(
  partition by country, full_name, phone
  order by created_at desc
) = 1
