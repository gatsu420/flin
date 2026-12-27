{{
    config(
        alias="fact_payment",
        materialized="table",
        partition_by={
          "field": "paid_at",
          "data_type": "timestamp",
          "granularity": "day"
        },
        cluster_by=["id", "loan_id"],
    )
}}

select
  distinct payment_id id,
  loan_id,
  amount total_amount,
  currency,
  channel,
  status,
  reversal_of,
  paid_at_utc paid_at,
  ingested_at,
from {{ ref('payments_staging') }}
