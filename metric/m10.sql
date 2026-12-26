select
  country,
  count(distinct id)
from `rumah-aya.flin.fact_loan`
where country = 'PH'
group by 1
order by 1
