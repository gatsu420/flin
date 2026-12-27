select
  count(distinct p1.id)
from `rumah-aya.flin.fact_payment` p1
left join `rumah-aya.flin.fact_payment` p2 on
  p1.id = p2.reversal_of
  and p2.status = 'REVERSAL'
where p2.id is not null
and p1.status = 'SUCCESS'
