{{
    config(
        materialized='incremental',
        unique_key='rejection_id'
    )
}}
select
    {{ dbt_utils.generate_surrogate_key(['cd_mode_remboursement', 'lb_mode_remboursement', 'rn']) }} as rejection_id,
    cd_mode_remboursement,
    lb_mode_remboursement,
    convert_timezone('Europe/Paris', current_timestamp()) as rejected_at,
    rejected_reason
from {{ ref('_stg_mode_remboursement_deduplicated') }}
where rejected_reason is not null
