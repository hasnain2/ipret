{{
    config(
        materialized='incremental',
        unique_key='rejection_id'
    )
}}
select
    {{ dbt_utils.generate_surrogate_key(['cd_type_emprunteur', 'lb_type_emprunteur', 'rn']) }} as rejection_id,
    cd_type_emprunteur,
    lb_type_emprunteur,
    convert_timezone('Europe/Paris', current_timestamp()) as rejected_at,
    rejected_reason
from {{ ref('_stg_type_emprunteur_deduplicated') }}
where rejected_reason is not null
