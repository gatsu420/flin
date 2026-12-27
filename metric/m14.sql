select
  loan_dpd_status,
  country,
  count(distinct loan_id)
from `rumah-aya.flin.fact_payment_history`
where is_active_loan
and loan_dpd_status is not null
group by 1, 2
order by 1, 2
