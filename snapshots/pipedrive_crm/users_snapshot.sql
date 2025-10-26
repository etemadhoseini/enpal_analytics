{% snapshot users_snapshot %}
{{
  config(
    target_schema='snapshots',
    unique_key='user_id',
    strategy='check',
    check_cols=['user_name','email']
  )
}}
select * from {{ ref('stg_pipedrive__users') }}
{% endsnapshot %}
