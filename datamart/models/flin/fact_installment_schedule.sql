{{
    config(
        alias="fact_installment_schedule",
        materialized="table",
        partition_by={
          "field": "due_date",
          "data_type": "date",
          "granularity": "day"
        },
        cluster_by=["loan_id", "installment_number"],
    )
}}

select
  distinct l.id loan_id,
  l.country,
  m installment_number,
  l.installment,
  date_add(l.first_due_date, interval m-1 month) due_date,
from {{ ref('fact_loan') }} l
cross join unnest(generate_array(1, l.tenor_months)) m

