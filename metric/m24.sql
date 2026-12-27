with appid as (
  select
    *,
    replace(replace(text, 'Application : ', ''), 'No. Aplikasi : ', '') figure,
  from `rumah-aya.flin.cdt_staging`
  where line_number = 2
  and (
    text like '%Application : %'
    or text like '%No. Aplikasi : %'
  )
)

, income as (
  select
    *,
    replace(
      replace(replace(
        replace(
          replace(text, 'Net Monthly Income (IDR) ', ''),
          'Penghasilan Bersih / bln : Rp ', ''
        ),'O', '0'), 'l', '1'),
      '.', ''
    ) figure,
  from `rumah-aya.flin.cdt_staging`
  where line_number in (3, 4)
  and (
    text like '%Net Monthly Income (IDR) %'
    or text like '%Penghasilan Bersih / bln : Rp %'
  )
)

, tidy_income as (
  select
    * replace(
      if(figure like '%jt%',
        cast(cast(replace(replace(figure, ' jt', ''), ',', '.') as float64)*1000000 as int),
        cast(figure as int)
      ) as figure
    )
  from income
)

, obligation as (
  select
    *,
    replace(
      replace(replace(
        replace(
          replace(text, 'Existing Obligations (IDR) ', ''),
          'Total Cicilan Eksisting : Rp ', ''
        ),'O', '0'), 'l', '1'),
      '.', ''
    ) figure,
  from `rumah-aya.flin.cdt_staging`
  where line_number in (4, 5)
  and (
    text like '%Existing Obligations (IDR) %'
    or text like '%Total Cicilan Eksisting : Rp %'
  )
)

, tidy_obligation as (
  select
    * replace(
      if(figure like '%jt%',
        cast(cast(replace(replace(figure, ' jt', ''), ',', '.') as float64)*1000000 as int),
        cast(figure as int)
      ) as figure
    )
  from obligation
)

, breakdown as (
  select
    ti.table_id,
    a.figure app_id,
    ti.figure total_income,
    tob.figure total_obligation,
  from appid a
  left join tidy_income ti on
    a.table_id = ti.table_id
  left join tidy_obligation tob on
    a.table_id = tob.table_id
)

, comparison as (
  select
    b.table_id,
    b.app_id,
    b.total_income total_income_from_cdt,
    f.total_income total_income_from_application,
    (f.total_income-b.total_income)/b.total_income income_difference_pct_compared_to_cdt,
    b.total_obligation total_obligation_from_cdt,
    f.total_obligation total_obligation_from_application,
    (f.total_obligation-b.total_obligation)/b.total_obligation obligation_difference_pct_compared_to_cdt
  from breakdown b
  left join `rumah-aya.flin.fact_application` f on
    b.app_id = f.id
)

select * from comparison
where income_difference_pct_compared_to_cdt = 0

