{{ config(materialized='table', tags=['layer:intermediate','testable']) }}

with stage_changes as (
  select
    deal_id,
    new_value_int as stage_id,
    change_time   as stage_entry_at
  from {{ ref('stg_pipedrive__deal_changes') }}
  where changed_field_key = 'stage_id'
),
firsts as (
  select
    deal_id,
    stage_id,
    min(stage_entry_at) as event_at
  from stage_changes
  group by 1,2
)
select * from firsts
