select
  country,
  count(distinct if(is_settled_on_time, concat(loan_id, installment_number), null)) /
    count(distinct concat(loan_id, installment_number)) on_time_settlement_rate
from `rumah-aya.flin.fact_payment_history`
where settlement_status = 'settled'
and settled_at_local_date between '2026-10-01' and '2026-10-31'
group by 1
order by 1
