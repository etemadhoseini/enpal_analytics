-- -----------------------------------------------------------------------------
-- Analysis: stage_leakage_debug.sql
-- Purpose : Identify stages with high drop-off and long dwell-time outliers
-- Inputs  : fct_deal_stage_events, dim_stage
-- -----------------------------------------------------------------------------

with events as (
    select
        e.deal_id,
        e.stage_id,
        s.stage_name,
        e.event_at,
        lead(e.event_at) over (
          partition by e.deal_id
          order by e.event_at
        ) as next_event_at
    from {{ ref('fct_deal_stage_events') }} e
    join {{ ref('dim_stage') }} s
      on s.stage_id = e.stage_id
),

dwell as (
    select
        stage_id,
        stage_name,
        count(distinct deal_id)                               as deals_seen_stage,
        percentile_disc(0.5) within group (order by
           extract(epoch from (coalesce(next_event_at, now()) - event_at)) / 3600.0
        ) as p50_hours,
        percentile_disc(0.9) within group (order by
           extract(epoch from (coalesce(next_event_at, now()) - event_at)) / 3600.0
        ) as p90_hours
    from events
    group by 1,2
),

-- simple leakage proxy: deals that are seen at this stage but never advance
leakage as (
    select
        stage_id,
        count(*) filter (where next_event_at is null)                 as stalled_cnt,
        count(*)                                                      as total_rows
    from events
    group by 1
)

select
    d.stage_id,
    d.stage_name,
    d.deals_seen_stage,
    d.p50_hours,
    d.p90_hours,
    round(100.0 * l.stalled_cnt / nullif(l.total_rows,0), 2) as stall_rate_pct
from dwell d
left join leakage l using (stage_id)
order by stall_rate_pct desc nulls last, p90_hours desc;
