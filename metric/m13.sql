select
  currency,
  sum(total_amount)
from (
  select
    p1.currency,
    p1.total_amount,
    if(p1.currency = 'IDR',
      datetime(p1.paid_at, 'Asia/Jakarta'),
      datetime(p1.paid_at, 'Asia/Manila')
    ) paid_at_local_time
  from `rumah-aya.flin.fact_payment` p1
  left join `rumah-aya.flin.fact_payment` p2 on
    p1.id = p2.reversal_of
    and p2.status = 'REVERSAL'
  where p2.id is not null
  and p1.status = 'SUCCESS'
)
where paid_at_local_time between '2026-11-01' and '2026-11-30'
group by 1
order by 1

