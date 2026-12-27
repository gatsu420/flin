select
  data_source,
  count(*)
from `rumah-aya.flin.fact_bureau_tradeline`
group by 1
order by 1
