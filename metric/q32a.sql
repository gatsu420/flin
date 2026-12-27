with duplicate_p2p as (
  select
    distinct app_id,
    platform_name,
    loan_date
  from `rumah-aya.flin.fact_bureau_tradeline`
  where platform_type = 'P2P'
  and data_source in ('AFPI', 'CLIK')
  qualify row_number() over(
    partition by app_id, platform_name, loan_date
    order by app_id
  ) > 1
)

, tradeline as (
  select
    t.*
  from `rumah-aya.flin.fact_bureau_tradeline` t
  left join duplicate_p2p d on
    t.app_id = d.app_id
    and t.platform_name = d.platform_name
    and t.loan_date = d.loan_date
  where d.app_id is null
)

select * from tradeline
