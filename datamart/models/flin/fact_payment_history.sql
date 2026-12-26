{{
    config(
        alias="fact_payment_history",
        materialized="table"
    )
}}

with schedule as (
  select
    loan_id,
    country,
    due_date,
    installment_number,
    installment,
  from {{ ref('fact_installment_schedule') }}
)

, last_installment as (
  select
    loan_id,
    installment_number,
    if(country = 'ID', installment-1000, installment-10) installment,
  from (
    select * from schedule
    where true
    qualify row_number() over(
      partition by loan_id
      order by installment_number desc
    ) = 1
  )
)

, installment_size as (
  select
    distinct loan_id,
    installment
  from schedule
)

, payment as (
  select
    p1.loan_id,
    p1.paid_at,
    p1.total_amount,
  from {{ ref('fact_payment') }} p1
  left join {{ ref('fact_payment') }} p2 on
    p1.id = p2.reversal_of
  where p2.id is null
  and p1.status = 'SUCCESS'
)

, payment_summary as (
  select
    loan_id,
    sum(total_amount) total_amount
  from payment
  group by 1
)

, breakdown as (
  select
    loan_id,
    settled_installment_number,
    if(partial_payment > 0,
      settled_installment_number+1,
      cast(null as int)
    ) partial_installment_number,
  from (
    select
      ps.loan_id,
      div(ps.total_amount, isz.installment) settled_installment_number,
      mod(ps.total_amount, isz.installment) partial_payment,
    from payment_summary ps
    left join installment_size isz on
      ps.loan_id = isz.loan_id
  )
)

, history as (
  select
    *,
    if(settlement_status != 'settled' and due_date <= '2026-11-30',
      case
        when due_date = '2026-11-30' then '0'
        when date_diff('2026-11-30', due_date, day) <= 29 then '1-29'
        when date_diff('2026-11-30', due_date, day) <= 59 then '30-59'
        when date_diff('2026-11-30', due_date, day) <= 89 then '60-89'
      else '90+' end,
      null
    ) installment_dpd_status,
  from (
    select
      s.*,
      coalesce(li.installment, s.installment) tolerated_installment,
      case
        when s.installment_number <= b.settled_installment_number
          then 'settled'
        when s.installment_number = b.partial_installment_number
          then 'partially paid'
      else 'open' end settlement_status,
    from schedule s
    left join last_installment li on
      s.loan_id = li.loan_id
      and s.installment_number = li.installment_number
    left join breakdown b on
      s.loan_id = b.loan_id
  )
)

, dpd_summary as (
  select
    loan_id,
    max(installment_dpd_status) dpd_status,
  from history
  group by 1
)

, overall_history as (
  select
    h.*,
    d.dpd_status loan_dpd_status
  from history h
  left join dpd_summary d on
    h.loan_id = d.loan_id
)

select * from overall_history
