{{ config(materialized='view', tags=['layer:staging']) }}

select
  id::integer           as user_id,
  name::text            as user_name,
  {{ pii_mask('email') }} as email,
  modified::timestamp   as modified_at
from {{ source('pipedrive','users') }}
