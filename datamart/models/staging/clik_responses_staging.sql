{{
    config(
        alias="clik_responses_staging",
        materialized="table"
    )
}}

select
    f.opened facilities_opened,
    f.collectibility facilities_collectibility,
    f.monthly_installment facilities_monthly_installment,
    f.dpd facilities_dpd,
    f.outstanding facilities_outstanding,
    f.facility_type,
    f.creditor_name facilities_creditor_name,
    c.subject.match_quality subject_match_quality,
    c.* except(facilities, subject)
from {{ source("flin", "clik_responses") }} c
cross join unnest(c.facilities) f
