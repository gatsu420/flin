{{
    config(
        alias="fact_application",
        materialized="table",
        partition_by={
          "field": "created_at",
          "data_type": "timestamp",
          "granularity": "day"
        },
        cluster_by=["id", "lead_id"],
    )
}}

select
  distinct app_id id,
  lead_id,
  country,
  national_id_hash,
  analyst_id,
  score_version,
  hybrid_score,
  evidence_grade,
  system_recommendation,
  final_decision,
  override_flag is_overridden,
  requested_amount total_loan,
  net_income total_income,
  existing_obligations total_obligation,
  collections_flag is_collected,
  applied_at created_at,
  last_status_updated_at updated_at,
  decision_at,
from {{ ref('applications_staging') }}

