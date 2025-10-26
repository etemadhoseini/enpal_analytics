{{ config(materialized='table', tags=['layer:intermediate','type:dim']) }}

with current as (
  select * from {{ ref('stages_snapshot') }} where dbt_valid_to is null
)
select
  stage_id                       as stage_key,
  stage_id,
  stage_name
from current
