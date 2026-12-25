{{
    config(
        alias="debt_reco_cases_staging",
        materialized="table"
    )
}}

select
  l.dpd loan_dpd,
  l.remaining_months loan_remaining_months,
  l.past_due_days loan_past_due_days,
  l.monthly_payment loan_monthly_payment,
  l.quoted_rate loan_quoted_rate,
  l.type loan_type,
  l.outstanding loan_outstanding,
  l.collectibility loan_collectibility,
  l.lender loan_lender,
  l.mn_settlement_estimate_pct loan_mn_settlement_estimate_pct,
  l.early_settlement_fee_pct loan_early_settlement_fee_pct,
  l.secured loan_secured,
  l.loan_ref,
  d.* except(loans),
from {{ source("flin", "debt_reco_cases") }} d
cross join unnest(d.loans) l
