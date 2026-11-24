{{
    config(
        materialized='incremental',
        unique_key='rejection_id'
    )
}}
select
    {{ dbt_utils.generate_surrogate_key(['cd_periodicite_remboursement', 'nb_mois', 'rn']) }} as rejection_id,
    cd_periodicite_remboursement,
    nb_mois,
    convert_timezone('Europe/Paris', current_timestamp()) as rejected_at,
    rejected_reason
from {{ ref('_stg_ref_periodicite_mois_deduplicated') }}
where rejected_reason is not null
