{{ config(alias='dim_calendar') }}

select * from {{ ref('dim_calendar') }}
