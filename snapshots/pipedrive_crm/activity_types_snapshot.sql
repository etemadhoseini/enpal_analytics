{% snapshot activity_types_snapshot %}
{{
  config(
    target_schema='snapshots',
    unique_key='activity_type_id',
    strategy='check',
    check_cols=['activity_type_name','activity_type_key','active_flag']
  )
}}
select * from {{ ref('stg_pipedrive__activity_types') }}
{% endsnapshot %}
