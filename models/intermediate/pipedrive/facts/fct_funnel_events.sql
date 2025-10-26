{{ config(
    materialized='incremental',
    unique_key='deal_id,funnel_step',
    tags=['layer:intermediate','type:fact'],
    on_schema_change='append_new_columns',
    post_hook=[
      "create index if not exists idx_fun_evt_event_at on {{ this }} (event_at)",
      "create index if not exists idx_fun_evt_deal on {{ this }} (deal_id)"
    ]
) }}

with stage_events as (
  select
      e.deal_id::int          as deal_id,
      'stage_transition'      as source_event,
      e.stage_id::int         as stage_id,
      e.event_at::timestamp   as event_at,
      m.funnel_step::text     as funnel_step
  from {{ ref('fct_deal_stage_events') }} e
  join {{ ref('funnel_step_map') }} m
    on m.stage_name = e.stage_name
),
call_events as (
  select
      c.deal_id::int            as deal_id,
      'sales_call'              as source_event,
      case
        when c.activity_type_name = 'Sales Call 1'
          then 2
        when c.activity_type_name = 'Sales Call 2'
          then 3
      end::int                  as stage_id,
      c.event_at::timestamp     as event_at,
      case
        when c.activity_type_name = 'Sales Call 1'
          then 'Step 2.1: Sales Call 1'
        when c.activity_type_name = 'Sales Call 2'
          then 'Step 3.1: Sales Call 2'
      end::text                 as funnel_step
  from {{ ref('fct_sales_calls') }} c
),
unioned as (
  select deal_id, funnel_step, event_at, source_event, stage_id from stage_events
  union all
  select deal_id, funnel_step, event_at, source_event, stage_id from call_events
),
firsts as (
  select distinct on (deal_id, funnel_step)
         deal_id, funnel_step, event_at, source_event, stage_id
  from unioned
  where funnel_step is not null
  order by deal_id, funnel_step, event_at
)
select
    deal_id,
    funnel_step,
    event_at,
    source_event,
    stage_id
from firsts

{% if is_incremental() %}
where event_at >= date_trunc('day', now() - interval '{{ var("incremental_lookback_days", 3) }} day')
{% endif %}
