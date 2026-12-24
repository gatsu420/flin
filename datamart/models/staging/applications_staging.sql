{{
    config(
        alias="applications_staging",
        materialized="table"
    )
}}

select
    app_id,
    lead_id,
    country,
    national_id_hash,
    case country
        when 'ID' then timestamp_sub(applied_at, interval 7 hour)
        when 'PH' then timestamp_sub(applied_at, interval 8 hour)
    else applied_at end applied_at,
    analyst_id,
    score_version,
    hybrid_score,
    evidence_grade,
    system_recommendation,
    final_decision,
    override_flag,
    requested_amount,
    net_income,
    existing_obligations,
    decision_at,
    last_status_updated_at,
    collections_flag,
from {{ source("flin", "applications") }}
