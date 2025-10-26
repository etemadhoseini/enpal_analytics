{{ config(materialized='table', tags=['layer:intermediate','type:dim']) }}

with current as (
  select * from {{ ref('activity_types_snapshot') }} where dbt_valid_to is null
)
select
  activity_type_id               as activity_type_key,
  activity_type_id,
  activity_type_name,
  activity_type_key              as activity_type_machine_key
from current
