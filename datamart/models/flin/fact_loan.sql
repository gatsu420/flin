{{
    config(
        alias="fact_loan",
        materialized="table"
    )
}}

select
  distinct loan_id id,
  app_id,
  country,
  currency,
  principal,
  tenor_months,
  monthly_rate,
  installment,
  first_due_date,
  settlement_mode,
  lms_source,
  disbursed_at,
from {{ ref('loans_staging') }}

