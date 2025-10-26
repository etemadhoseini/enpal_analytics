{{ config(materialized='view', tags=['layer:report']) }}

with events as (
  select deal_id, funnel_step, event_at
  from {{ ref('fct_funnel_events') }}
),
pairs as (
  select
    e1.deal_id,
    date_trunc('month', e1.event_at)::date as cohort_month,
    e1.event_at as from_at,
    e2.event_at as to_at
  from events e1
  join events e2
    on e1.deal_id = e2.deal_id
   and e1.funnel_step = 'Step 2: Qualified Lead'
   and e2.funnel_step = 'Step 6: Closing'
   and e2.event_at >= e1.event_at
),
durations as (
  select cohort_month, extract(epoch from (to_at - from_at))/86400.0 as days_diff
  from pairs
)
select
  cohort_month as month,
  'Qualified→Closing duration (median days)' as kpi_name,
  'Qualified→Closing' as funnel_step,
  percentile_cont(0.5) within group (order by days_diff) as median_days_diff,
  avg(days_diff) as avg_days_diff,
  count(*) as deal_count
from durations
group by 1
