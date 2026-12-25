{{
    config(
        alias="fact_bureau_tradeline",
        materialized="table"
    )
}}


with afpi_p2p as (
  select
    app_id,
    platform_name,
    sum(outstanding) total_outstanding,
    max(dpd) highest_dpd
  from {{ ref('afpi_p2p_staging') }}
  group by 1, 2
)

, cic_ph as (
  select
    app_id,
    provider platform_name,
    sum(outstanding_php) total_outstanding,
    max(days_past_due) highest_dpd
  from {{ ref('cic_ph_staging') }}
  group by 1, 2
)

, clik_response as (
  select
    app_id,
    facilities_creditor_name platform_name,
    sum(facilities_outstanding) total_outstanding,
    max(facilities_dpd) highest_dpd
  from {{ ref('clik_responses_staging') }}
  group by 1, 2
)

, breakdown as (
  select * from afpi_p2p
  union all select * from cic_ph
  union all select * from clik_response
)

select * from breakdown


