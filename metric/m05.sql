select
  country,
  count(distinct concat(full_name, phone))
from `rumah-aya.flin.crm_leads_staging`
group by 1
order by 1
