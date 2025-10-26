with d as (
  select deal_id, funnel_step, count(*) c
  from {{ ref('fct_funnel_events') }}
  group by 1,2
)
select * from d where c > 1
