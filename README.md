Q1.2
Material issues:

1. applied_at in applications tables doesn’t have timezone, when uploaded to bigquery it applies UTC timezone (WIB -> UTC+7, PHT -> UTC+8)
   evidence:

```
select
  *
from `rumah-aya.flin.applications`
where app_id in (
  'APP-ID-000001',
  'APP-PH-000001'
)
```
