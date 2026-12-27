{{
    config(
        alias="fact_bureau_tradeline",
        materialized="table",
        cluster_by=["app_id"],
    )
}}


with afpi_p2p as (
  select
    'AFPI' data_source,
    a.app_id,
    l.canonical_name platform_name,
    l.facility_type platform_type,
    a.outstanding,
    a.dpd,
    a.loan_date,
  from {{ ref('afpi_p2p_staging') }} a
  left join {{ ref('lender_master_staging') }} l on
    a.platform_name = l.afpi_platform_name
)

, cic_ph as (
  select
    'CIC' data_source,
    app_id,
    provider platform_name,
    contract_type platform_type,
    outstanding_php outstanding,
    days_past_due dpd,
    cast(null as date) loan_date,
  from {{ ref('cic_ph_staging') }}
)

, clik_response as (
  select
    'CLIK' data_source,
    c.app_id,
    l.canonical_name platform_name,
    c.facility_type platform_type,
    c.facilities_outstanding outstanding,
    c.facilities_dpd dpd,
    c.facilities_opened loan_date,
  from {{ ref('clik_responses_staging') }} c
  left join {{ ref('lender_master_staging') }} l on
    c.facilities_creditor_name = l.alias
)

, breakdown as (
    select
      distinct * replace(
        case
          when platform_type in ('KTA', 'SALARY_LOAN') then 'KTA'
          when platform_type in ('MULTIFINANCE', 'AUTO_MOTOR') then 'MULTIFINANCE'
          when platform_type in ('PAYLATER', 'ONLINE_LOAN') then 'ONLINE_LOAN'
        else platform_type end as platform_type
      )
    from (
      select * from afpi_p2p
      union all select * from cic_ph
      union all select * from clik_response
    )
)

select * from breakdown


