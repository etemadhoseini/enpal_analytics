{% docs __overview__ %}
# Enpal Pipedrive Analytics — Project Overview

This project models Pipedrive CRM data into a governed star schema and a semantic layer for consistent metrics (dbt MetricFlow). It includes:
- Source definitions with data contracts & freshness
- Snapshots for SCD dimensions
- Staging (views), Intermediate (helpers/facts/dims), Marts, Semantic models, Metrics
- Tests (generic, singular, unit) and governance packages (dbt-expectations, audit-helper)
- Reports (monthly funnel & stage duration)

# CRM & Business Logic

- **Funnel steps** mapped from Pipedrive stages with a seed (`funnel_step_map`).
- **Qualified Lead** is first entry to the "Qualified Lead" stage.
- **Sales Call 1/2** derived from `activity` + `activity_types` with robust deduping.
- **Closing** is the first time a deal enters the "Closing" stage.
- See `fct_funnel_events` for canonical funnel events; metrics reference this fact.

# CRM Funnel Logic

1. Stage transitions are derived from `deal_changes` where `changed_field_key = 'stage_id'`.
2. First occurrence of each stage per deal is the canonical event.
3. Sales Call steps are derived from `activity` joined with `activity_types` by machine key.
4. Funnel labels and order come from `seeds/funnel_step_map.csv` to avoid hard-coded CASE logic.
5. Cohort month is the month of the event (or Step 1 for conversion cohorts).

# Business Glossary (Pipedrive)

- **Lead Generation (Step 1)**: First touch / creation of a deal.
- **Qualified Lead (Step 2)**: Sales-qualified based on internal criteria.
- **Sales Call 1 (Step 2.1)**: First scheduled sales call for the deal.
- **Needs Assessment (Step 3)**: Discovery complete, needs captured.
- **Sales Call 2 (Step 3.1)**: Second call focused on solution fit.
- **Proposal/Quote Preparation (Step 4)**: Offer is prepared.
- **Negotiation (Step 5)**: Commercial negotiation is active.
- **Closing (Step 6)**: Won or formal closure milestone reached.
- **Implementation/Onboarding (Step 7)**: Post-sale handover.
- **Follow-up/Customer Success (Step 8)**: Ongoing success touchpoints.
- **Renewal/Expansion (Step 9)**: Renewal or upsell achieved.

# Semantic Layer & Metrics

- Semantic models defined for `fct_deal_stage_events`, `fct_sales_calls`, time spine.
- Metrics (e.g., `deals_reached_step`, `stage_entries`, `closing_rate`) defined with filters.
- Use MetricFlow queries or BI tools connected to dbt Cloud’s semantic layer for a single source of truth.

# Runbook

- **Freshness failed**: Check upstream sync; rerun `dbt source freshness`; if late-arriving updates expected, increase `incremental_lookback_days` temporarily.
- **Contract failure**: Schema drift detected; coordinate with source owners; update contracts and tests as needed.
- **Slow builds**: Verify indexes on facts; check partitioning strategy; narrow slim CI selectors.

# Data Governance

- **Contracts** enabled for dims & facts; schema enforced.
- **PII tagging** on user email columns with column-level `meta`.
- **Freshness** checks for sources; **snapshots** for dims.
- **Testing**: nulls/uniqueness/relationships + unit & singular tests.
- **Monitoring**: Elementary models + alerts views included.
{% enddocs %}