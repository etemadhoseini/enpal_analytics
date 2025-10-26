{% snapshot stages_snapshot %}
{{
  config(
    target_schema='snapshots',
    unique_key='stage_id',
    strategy='check',
    check_cols=['stage_name']
  )
}}
select * from {{ ref('stg_pipedrive__stages') }}
{% endsnapshot %}
