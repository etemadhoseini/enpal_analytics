{{ config(materialized='view', tags=['layer:staging']) }}

select
  activity_id::integer       as activity_id,
  type::text                 as activity_type_key,
  assigned_to_user::integer  as assigned_to_user_id,
  deal_id::integer           as deal_id,
  done::boolean              as done,
  due_to::timestamp          as due_at
from {{ source('pipedrive','activity') }}
