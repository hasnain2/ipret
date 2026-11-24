{{
    config(
        materialized='incremental',
        unique_key='rejection_id'
    )
}}
select
    {{ dbt_utils.generate_surrogate_key(['cd_type_pret', 'lb_type_pret', 'rn']) }} as rejection_id,
    cd_type_pret,
    lb_type_pret,
    convert_timezone('Europe/Paris', current_timestamp()) as rejected_at,
    rejected_reason
from {{ ref('_stg_type_pret_deduplicated') }}
where rejected_reason is not null
