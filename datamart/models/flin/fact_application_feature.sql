{{
    config(
        alias="fact_application_feature",
        materialized="table"
    )
}}

with matured_loan as (
    select
        loan_id,
        coalesce(
          agg_installment_dpd_status like '%30-59%'
            or agg_installment_dpd_status like '%60-89%'
            or agg_installment_dpd_status like '%90+%',
          false
        ) is_bad_loan
    from (
        select
            loan_id,
            string_agg(installment_dpd_status) agg_installment_dpd_status
        from {{ ref('fact_payment_history') }}
        where installment_number = 6
        and due_date <= '2026-10-31'
        group by 1
    )
)

, matured_application as (
    select
        distinct l.app_id,
        m.is_bad_loan,
    from matured_loan m
    left join {{ ref('fact_loan') }} l on
        m.loan_id = l.id
)

, tradeline as (
    select
        app_id,
        loan_date,
        count(distinct if(platform_type = 'P2P', platform_name, null)) total_p2p_platform_loaned_from,
        count(distinct if(platform_type = 'CREDIT_CARD', platform_name, null)) total_credit_card_platform_loaned_from,
        count(distinct if(platform_type = 'KTA', platform_name, null)) total_kta_platform_loaned_from,
        count(distinct if(platform_type = 'MULTIFINANCE', platform_name, null)) total_multifinance_platform_loaned_from,
        count(distinct if(platform_type = 'ONLINE_LOAN', platform_name, null)) total_online_loan_platform_loaned_from,
        sum(outstanding) total_outstanding,
        max(dpd) highest_dpd
    from {{ ref('fact_bureau_tradeline') }}
    group by 1, 2
)

, breakdown as (
    select
        a.* except(
            lead_id,
            national_id_hash,
            score_version,
            system_recommendation,
            updated_at,
            decision_at
        ),
        c.* except(
            lead_id,
            full_name,
            phone,
            email,
            country,
            total_income
        ),
        c.total_income total_income_from_lead,
        t.* except(app_id),
        m.is_bad_loan,
    from {{ ref('fact_application') }} a
    left join {{ ref('dim_customer') }} c on
        a.lead_id = c.lead_id
    left join matured_application m on
        a.id = m.app_id
    left join tradeline t on
        a.id = t.app_id
        and date(a.created_at) >= t.loan_date
)

select * from breakdown
