{{ config(materialized='view', tags=['layer:staging']) }}

select
  deal_id::integer                as deal_id,
  changed_field_key::text         as changed_field_key,
  new_value::text                 as new_value,
  case when changed_field_key = 'stage_id' then new_value::integer end as new_value_int,
  case when changed_field_key = 'add_time' then new_value::timestamp end as new_value_ts,
  change_time::timestamp          as change_time
from {{ source('pipedrive','deal_changes') }}
