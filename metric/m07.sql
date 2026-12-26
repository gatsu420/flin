select
  country,
  count(distinct id)
from `rumah-aya.flin.fact_application`
group by 1
order by 1
