{{ config(
    materialized='incremental',
    unique_key='deal_id,activity_type_key',
    tags=['layer:intermediate','type:fact'],
    post_hook=[
      "create index if not exists idx_call_evt_event_at on {{ this }} (event_at)",
      "create index if not exists idx_call_evt_deal on {{ this }} (deal_id)"
    ]
) }}

with typed as (
  select
    a.deal_id,
    at.activity_type_name,
    a.assigned_to_user_id,
    a.due_at as event_at
  from {{ ref('stg_pipedrive__activity') }} a
  join {{ ref('dim_activity_type') }} at
    on at.activity_type_machine_key = a.activity_type_key
  where at.activity_type_name in ('Sales Call 1','Sales Call 2')
  {% if is_incremental() %}
    and a.due_at >= (select coalesce(max(event_at), '1900-01-01') - (interval '{{ var("incremental_lookback_days") }} day') from {{ this }})
  {% endif %}
),
ranked as (
  select *,
    row_number() over (partition by deal_id, activity_type_name order by event_at) as rn
  from typed
)
select deal_id, activity_type_name, assigned_to_user_id, min(event_at) as event_at
from ranked
where rn = 1
group by 1,2,3
