select
  count(distinct app_id)
from (
  select
    distinct app_id,
    system_recommendation != final_decision custom_override_flag,
    override_flag,
  from `rumah-aya.flin.applications`
  where system_recommendation not in (
    'REFER',
    'MANUAL'
  )
)
where custom_override_flag
