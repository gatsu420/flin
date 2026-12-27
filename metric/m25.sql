with simplified as (
  select
    case_id,
    country,
    loan_remaining_months months,
    loan_monthly_payment monthly_payment,
    loan_quoted_rate quoted_rate,
    loan_type loan_type,
    loan_outstanding outstanding,
    loan_early_settlement_fee_pct early_penalty_fee,
    (loan_remaining_months*loan_monthly_payment)-loan_outstanding compensation,
    loan_outstanding*(loan_remaining_months+1)/2 money_month,
    if(loan_remaining_months is null,
      cast(regexp_replace(loan_quoted_rate, r'\% per bulan|\% per month|% per day', '') as float64)/100,
      cast(null as float64)
    ) no_month_quoted_rate,
    other_fixed_obligations,
    net_income,
  from `rumah-aya.flin.debt_reco_cases_staging`
  order by case_id, loan_type
)

, breakdown as (
  select
    *,
    coalesce(no_month_quoted_rate, compensation/money_month) monthly_rate,
    outstanding*(1+early_penalty_fee) takeover,
    outstanding*(1+early_penalty_fee)*1.03 new_principal,
    if(country = 'ID', 0.016, 0.019) new_monthly_rate
  from simplified
)

, approved_loan as (
  select
    case_id,
    country,
    other_fixed_obligations,
    net_income,
    new_monthly_rate,
    sum(new_principal) new_principal
  from breakdown
  where new_monthly_rate < monthly_rate
  group by 1, 2, 3, 4, 5
)

, rejected_loan as (
  select
    case_id,
    sum(monthly_payment) monthly_payment
  from breakdown
  where new_monthly_rate >= monthly_rate
  group by 1
)

, person_breakdown as (
  select
    a.*,
    r.monthly_payment,
    coalesce(a.new_principal, 0) + coalesce(r.monthly_payment, 0) obligation,
  from approved_loan a
  left join rejected_loan r on
    a.case_id = r.case_id
)

, new_money_month as (
  select
    *,
    if(country = 'ID', obligation*36/2, cast(null as float64)) new_money_month_id_36,
    if(country = 'ID', obligation*42/2, cast(null as float64)) new_money_month_id_42,
    if(country = 'ID', obligation*48/2, cast(null as float64)) new_money_month_id_48,
    if(country = 'PH', obligation*24/2, cast(null as float64)) new_money_month_ph_24,
    if(country = 'PH', obligation*36/2, cast(null as float64)) new_money_month_ph_36,
  from person_breakdown
)

, pre_person_metric as (
  select
    *,
    if(country = 'ID',
      ((new_monthly_rate*new_money_month_id_36)+new_principal)/36,
      cast(null as float64)
    ) new_monthly_payment_id_36,
    if(country = 'ID',
      ((new_monthly_rate*new_money_month_id_42)+new_principal)/42,
      cast(null as float64)
    ) new_monthly_payment_id_42,
    if(country = 'ID',
      ((new_monthly_rate*new_money_month_id_48)+new_principal)/48,
      cast(null as float64)
    ) new_monthly_payment_id_48,
    if(country = 'PH',
      ((new_monthly_rate*new_money_month_ph_24)+new_principal)/24,
      cast(null as float64)
    ) new_monthly_payment_ph_24,
    if(country = 'PH',
      ((new_monthly_rate*new_money_month_ph_36)+new_principal)/36,
      cast(null as float64)
    ) new_monthly_payment_ph_36,
  from new_money_month
)

, person_metric as (
  select
    *,

    if(country = 'ID',
      (new_monthly_payment_id_36+other_fixed_obligations)/net_income,
      cast(null as float64)
    ) foir_id_36,
    if(country = 'ID',
      (new_monthly_payment_id_42+other_fixed_obligations)/net_income,
      cast(null as float64)
    ) foir_id_42,
    if(country = 'ID',
      (new_monthly_payment_id_48+other_fixed_obligations)/net_income,
      cast(null as float64)
    ) foir_id_48,
    if(country = 'PH',
      (new_monthly_payment_ph_24+other_fixed_obligations)/net_income,
      cast(null as float64)
    ) foir_ph_24,
    if(country = 'PH',
      (new_monthly_payment_ph_36+other_fixed_obligations)/net_income,
      cast(null as float64)
    ) foir_ph_36,

    if(country = 'ID',
      net_income/new_monthly_payment_id_36,
      cast(null as float64)
    ) lxi_id_36,
    if(country = 'ID',
      net_income/new_monthly_payment_id_42,
      cast(null as float64)
    ) lxi_id_42,
    if(country = 'ID',
      net_income/new_monthly_payment_id_48,
      cast(null as float64)
    ) lxi_id_48,
    if(country = 'PH',
      net_income/new_monthly_payment_ph_24,
      cast(null as float64)
    ) lxi_ph_24,
    if(country = 'PH',
      net_income/new_monthly_payment_ph_36,
      cast(null as float64)
    ) lxi_ph_36,

  from pre_person_metric
)

, person_decision as (
  select
    *,
    foir_id_36 <= 0.6 and lxi_id_36 <= 8 is_eligible_id_36,
    foir_id_42 <= 0.6 and lxi_id_42 <= 8 is_eligible_id_42,
    foir_id_48 <= 0.6 and lxi_id_48 <= 8 is_eligible_id_48,
    foir_ph_24 <= 0.5 and lxi_ph_24 <= 6 is_eligible_ph_24,
    foir_ph_36 <= 0.5 and lxi_ph_36 <= 6 is_eligible_ph_36
  from person_metric
)

, summary as (
  select
    case_id,
    country,
    is_eligible_id_36,
    is_eligible_id_42,
    is_eligible_id_48,
    is_eligible_ph_24,
    is_eligible_ph_36,
    cast(new_principal as int) new_principal,
    round(new_monthly_payment_id_36, -3) new_monthly_payment_id_36,
    round(new_monthly_payment_id_42, -3) new_monthly_payment_id_42,
    round(new_monthly_payment_id_48, -3) new_monthly_payment_id_48,
    round(new_monthly_payment_ph_24, -1) new_monthly_payment_ph_24,
    round(new_monthly_payment_ph_36, -1) new_monthly_payment_ph_36,
    foir_id_36,
    foir_id_42,
    foir_id_48,
    foir_ph_24,
    foir_ph_36,
    lxi_id_36,
    lxi_id_42,
    lxi_id_48,
    lxi_ph_24,
    lxi_ph_36
  from person_decision
  order by case_id
)

select * from summary
