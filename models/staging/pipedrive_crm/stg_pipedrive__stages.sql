{{ config(materialized='view', tags=['layer:staging']) }}

select
  stage_id::integer as stage_id,
  stage_name::text  as stage_name
from {{ source('pipedrive','stages') }}
