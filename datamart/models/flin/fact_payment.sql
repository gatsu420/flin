{{
    config(
        alias="fact_payment",
        materialized="table"
    )
}}

select
  distinct payment_id id,
  loan_id,
  amount total_payment,
  currency,
  channel,
  status,
  reversal_of,
  paid_at_utc paid_at,
  ingested_at,
from {{ ref('payments_staging') }}

