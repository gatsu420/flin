select
  country,
  count(distinct national_id_hash)
from `rumah-aya.flin.fact_application`
group by 1
order by 1
