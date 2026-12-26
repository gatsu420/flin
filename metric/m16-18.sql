with matured_loan as (
  select
    distinct loan_id
  from `rumah-aya.flin.fact_payment_history`
  where installment_number = 6
  and due_date <= '2026-10-31'
)

, installment as (
  select
    f.loan_id,
    f.country,
    f.installment_number,
    f.due_date,
    f.settlement_status,
    f.installment_dpd_status,
    f.is_active_loan
  from `rumah-aya.flin.fact_payment_history` f
  join matured_loan m on
    f.loan_id = m.loan_id
  where f.installment_number <= 6
)

, breakdown as (
  select
    loan_id,
    country,
    coalesce(
      agg_installment_dpd_status like '%30-59%'
        or agg_installment_dpd_status like '%60-89%'
        or agg_installment_dpd_status like '%90+%',
      false
    ) is_bad_loan
  from (
    select
      loan_id,
      country,
      string_agg(distinct installment_dpd_status) agg_installment_dpd_status
    from installment
    group by 1, 2
  )
)

select
  country,
  count(distinct if(is_bad_loan, loan_id, null)) total_bad_matured_loan,
  count(distinct loan_id) total_matured_loan,
  count(distinct if(is_bad_loan, loan_id, null)) / count(distinct loan_id) bad_matured_rate
from breakdown
group by 1
order by 1
