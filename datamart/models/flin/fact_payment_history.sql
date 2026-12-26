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
    p1.currency,
    p1.paid_at,
    p1.total_amount,
  from {{ ref('fact_payment') }} p1
  left join {{ ref('fact_payment') }} p2 on
    p1.id = p2.reversal_of
    and p2.status = 'REVERSAL'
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

, payment_breakdown as (
  select
    p.loan_id,
    p.settled_at_local_date,
    total_amount,
    sum(p.total_amount) over(
      partition by p.loan_id
      order by p.settled_at_local_date
      rows between unbounded preceding and current row
    ) cumulative_amount,
  from (
    select
      loan_id,
      date(if(currency = 'IDR',
        datetime(paid_at, 'Asia/Jakarta'),
        datetime(paid_at, 'Asia/Manila')
      )) settled_at_local_date,
      sum(total_amount) total_amount
    from payment
    group by 1, 2
  ) p
)

, settled_payment_breakdown as (
  select
    p.loan_id,
    p.settled_at_local_date,
    div(p.cumulative_amount, isz.installment) settled_installment_number,
    max(div(p.cumulative_amount, isz.installment)) over(
      partition by p.loan_id
    ) max_settled_installment_number
  from payment_breakdown p
  left join installment_size isz on
    p.loan_id = isz.loan_id
)

, numbered_payment_breakdown as (
  select
    m.*,
    m_numbered,
  from (
    select
      distinct loan_id,
      max_settled_installment_number,
    from settled_payment_breakdown
  ) m
  cross join unnest(generate_array(1, m.max_settled_installment_number)) m_numbered
)

, dated_payment_breakdown as (
  select
    np.loan_id,
    np.m_numbered,
    min(pb.settled_at_local_date) settled_at_local_date
  from numbered_payment_breakdown np
  left join settled_payment_breakdown pb on
    np.loan_id = pb.loan_id
    and np.m_numbered <= pb.settled_installment_number
  group by 1, 2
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

, loan_settlement as (
  select
    loan_id,
    max(installment_dpd_status) loan_dpd_status,
    string_agg(settlement_status) agg_settlement_status
  from history
  group by 1
)

, overall_history as (
  select
    h.*,
    d.loan_dpd_status,
    d.agg_settlement_status like '%partially paid%'
      or d.agg_settlement_status like '%open%' is_active_loan,
    dp.settled_at_local_date,
    dp.settled_at_local_date <= h.due_date is_settled_on_time,
  from history h
  left join loan_settlement d on
    h.loan_id = d.loan_id
  left join dated_payment_breakdown dp on
    h.loan_id = dp.loan_id
    and h.installment_number = dp.m_numbered
)

select * from overall_history


