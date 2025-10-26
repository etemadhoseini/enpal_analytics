{{ config(materialized='view', tags=['layer:staging']) }}

select
  id::integer     as activity_type_id,
  name::text      as activity_type_name,
  type::text      as activity_type_key,
  active::text    as active_flag
from {{ source('pipedrive','activity_types') }}
