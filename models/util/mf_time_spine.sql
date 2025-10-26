{{ config(materialized='table', tags=['layer:util']) }}

select
  gs::date as date_day
from generate_series(
       date '2018-01-01',
       (current_date + interval '1 day')::date,
       interval '1 day'
     ) as gs
