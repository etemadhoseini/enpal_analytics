{{ config(materialized='view', tags=['layer:report']) }}

with base as (
  select
    date_trunc('month', event_at)::date as month,
    funnel_step,
    stage_id,
    count(distinct deal_id) as deals_count
  from {{ ref('fct_funnel_events') }}
  group by 1,2,3
)
select
  month,
  funnel_step as kpi_name,
  stage_id as funnel_step,
  deals_count
from base
order by month, funnel_step
