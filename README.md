Q1.2
Material issues:

1. applied_at and decision_at in applications tables doesn’t have timezone, when uploaded to bigquery it applies UTC timezone (WIB -> UTC+7, PHT -> UTC+8)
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

Business impact:
Treatment: for ID, set timesatmp to UTC+7, for PH to UTC+8
Automated test:

2. PH application starts from 5 january, not 1 july
   evidence:

```
select
  min(applied_at),
from `rumah-aya.flin.applications`
where country = 'PH'
```

3. override_flag in applications isnt accurate

```
select
  distinct system_recommendation,
  final_decision,
  override_flag,
from `rumah-aya.flin.applications`
where system_recommendation not in (
  'REFER',
  'MANUAL'
)
order by 1, 2, 3

```

4. created_at in crm_leads doesnt have consistent timestamp format
5. phone in crm_leads doesnt have consistent format (debatable)
   outlier in phone length (10 and 12 characters) and they are test
   btw test accounts, beside phone length, email like %test%
   email also have some +asd123 addition that can be used for fraud
   just check model for crm_leads_staging for further detail
6. stated_income in crm_leads doesnt have consistent format (debatable)

7. payment_id in payments table not unique, dedup pakai ingested_at most recent

```
select
  payment_id,
  count(*)
from `rumah-aya.flin.payments`
group by 1
order by 2 desc
```

8. ingested_at in payments doesnt have timestamp (server time is which UTC?)
9. monthly_rate in loans table doesnt have same unit (0.0185 in ID vs 21 in PH)
   bigquery silently convert 21 to 0.021 because first rows in raw table is float, so 21 will
   conform to float
   this better need explicit schema, if 21 come first?
   and just add test (pct <= 1) to make sure
10. first due date in loans doesnt always come in the same date (debatable)

```
select
  disbursed_at,
  format_date("%d", disbursed_at),
  first_due_date,
  format_date("%d", first_due_date)
from `rumah-aya.flin.loans`
where format_date("%d", disbursed_at) != format_date("%d", first_due_date)
```

11. some users were given loan in flin before they have obligation in a creditor

```
select
  a.app_id,
  a.decision_at,
  p.loan_date,
from `rumah-aya.flin.applications` a
left join `rumah-aya.flin.afpi_p2p` p on
  a.app_id = p.app_id
where final_decision = 'APPROVE'
and date(a.decision_at) < date(p.loan_date)

```

12. clik_responses have information that doesnt conform with afpi_p2p

```
select
  a.app_id,
  p.platform_name,
  p.loan_date,
  c.facilities,
  c.pulled_at,
from `rumah-aya.flin.applications` a
left join `rumah-aya.flin.afpi_p2p` p on
  a.app_id = p.app_id
left join `rumah-aya.flin.clik_responses` c on
  a.app_id = c.app_id
where p.platform_name is not null
and c.facilities is not null
and date(p.loan_date) > date(c.pulled_at)
order by 1

```

13. exisitng obligatiosn in table applicatiosn compared to

- outstanding in afpi_p2p and cic ph
