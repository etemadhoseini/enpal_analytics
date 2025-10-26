{{ config(materialized='table', tags=['layer:intermediate','type:dim']) }}

with current as (
  select * from {{ ref('users_snapshot') }} where dbt_valid_to is null
)
select
  user_id                        as user_key,
  user_id,
  user_name,
  email
from current
