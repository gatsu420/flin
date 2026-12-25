select
  country,
  count(distinct lead_id)
from (
  select
    lead_id,
    country,
    if(country = 'ID', datetime(created_at, 'Asia/Jakarta'), datetime(created_at, 'Asia/Manila')) local_datetime,
    coalesce(
      length(phone) in (10, 12) or lower(email) like '%test%',
      false
    ) is_test_lead,
  from `rumah-aya.flin.crm_leads_staging`
)
where local_datetime between '2026-10-01' and '2026-10-31'
and not(is_test_lead)
group by 1
