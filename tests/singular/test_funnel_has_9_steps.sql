select *
from (
  select count(*) as c
  from {{ ref('funnel_step_map') }}
  where funnel_index in (1,2,3,4,5,6,7,8,9)
) t
where c <> 9
