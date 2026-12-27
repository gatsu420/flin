{{
    config(
        alias="fact_loan",
        materialized="table",
        partition_by={
          "field": "disbursed_at",
          "data_type": "date",
          "granularity": "day"
        },
        cluster_by=["id", "app_id"],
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

