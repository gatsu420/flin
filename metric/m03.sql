select
  country,
  count(distinct phone)
from (
  select
    *,
    length(phone),
    coalesce(
      length(phone) in (10, 12) or lower(email) like '%test%',
      false
    ) is_test_lead,
  from `rumah-aya.flin.crm_leads_staging`
)
where not(is_test_lead)
group by 1
order by 1


