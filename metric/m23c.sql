select
  count(*)
from (
  select
    app_id,
    platform_name,
    platform_type,
    outstanding,
    count(distinct data_source) unique_data_source,
    string_agg(distinct data_source order by data_source) agg_data_source,
  from `rumah-aya.flin.fact_bureau_tradeline`
  group by 1, 2, 3, 4
  order by 5 desc
)
where platform_type = 'P2P'
and unique_data_source = 2
and agg_data_source = 'AFPI,CLIK'
