{{ config(
    materialized='incremental',
    unique_key='deal_id,stage_id',
    tags=['layer:intermediate','type:fact'],
    post_hook=[
      "create index if not exists idx_stage_evt_event_at on {{ this }} (event_at)",
      "create index if not exists idx_stage_evt_deal on {{ this }} (deal_id)"
    ]
) }}

with stage_changes as (
  select
    deal_id,
    new_value_int as stage_id,
    change_time as stage_entry_at
  from {{ ref('stg_pipedrive__deal_changes') }}
  where changed_field_key = 'stage_id'
  {% if is_incremental() %}
    and change_time >= (select coalesce(max(event_at), '1900-01-01') - (interval '{{ var("incremental_lookback_days") }} day') from {{ this }})
  {% endif %}
),
firsts as (
  select 
    deal_id, 
    stage_id, 
    min(stage_entry_at) as event_at
  from stage_changes
  group by 1,2
),
joined as (
  select 
    f.deal_id, 
    f.stage_id, 
    f.event_at, 
    ds.stage_name
  from firsts f
  left join {{ ref('dim_stage') }} ds on ds.stage_id = f.stage_id
)
select * from joined
