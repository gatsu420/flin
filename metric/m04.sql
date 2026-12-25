select
  country,
  count(distinct phone)
from (
  select
    country,
    phone,
    count(distinct full_name) total_shared_person
  from `rumah-aya.flin.crm_leads_staging`
  group by 1, 2
)
where total_shared_person > 1
group by 1
order by 1
