{{
    config(
        materialized='incremental',
        unique_key='rejection_id'
    )
}}
select
    {{ dbt_utils.generate_surrogate_key(['id_emprunteur', 'lb_civilite_emprunteur', 'lb_nom_emprunteur', 'lb_prenom_emprunteur', 'dt_naissance_emprunteur', 'lb_email_emprunteur', 'cd_postal_emprunteur', 'cd_type_emprunteur', 'cd_statut_emprunteur', 'rn']) }} as rejection_id,
    id_emprunteur,
    lb_civilite_emprunteur,
    lb_nom_emprunteur,
    lb_prenom_emprunteur,
    dt_naissance_emprunteur,
    lb_email_emprunteur,
    cd_postal_emprunteur,
    cd_type_emprunteur,
    cd_statut_emprunteur,
    convert_timezone('Europe/Paris', current_timestamp()) as rejected_at,
    rejected_reason
from {{ ref('_stg_emprunteur_deduplicated') }}
where rejected_reason is not null
