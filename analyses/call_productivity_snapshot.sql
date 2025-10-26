-- -----------------------------------------------------------------------------
-- Analysis: call_productivity_snapshot.sql
-- Purpose : Ops snapshot – calls per deal & time-to-first-call
-- Inputs  : fct_sales_calls (deal_id, activity_type_key, event_at, assigned_to_user_id)
--           dim_user
-- -----------------------------------------------------------------------------

with calls as (
    select
        sc.deal_id,
        sc.assigned_to_user_id,
        min(sc.event_at) as first_call_at,
        count(*)         as calls_per_deal
    from {{ ref('fct_sales_calls') }} sc
    group by 1,2
),

user_map as (
    select
        u.user_id,
        u.user_name
    from {{ ref('dim_user') }} u
)

select
    c.deal_id,
    u.user_name,
    c.calls_per_deal,
    c.first_call_at
from calls c
left join user_map u
  on u.user_id = c.assigned_to_user_id
order by c.calls_per_deal desc, c.first_call_at nulls last
limit 500;
