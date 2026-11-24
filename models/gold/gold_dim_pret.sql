{{ config(alias='dim_pret') }}

select
    p.id_dim_pret,
    p.valid_from,
    p.valid_to,
    p.is_current_version,
    p.id_pret,
    p.id_emprunteur,
    p.dt_pret,
    p.mt_pret,
    p.nb_duree_remboursement,
    p.tx_interet_pret,
    t.cd_type_pret,
    t.lb_type_pret,
    s.cd_statut_pret,
    s.lb_statut_pret,
    pe.cd_periodicite_remboursement,
    pe.lb_periodicite_remboursement,
    pe.nb_mois as nb_mois_periodicite,
    ceil(p.nb_duree_remboursement / pe.nb_mois) as nb_echeances_prevues
from {{ ref('dim_pret') }} p
    inner join {{ ref('dim_type_pret') }} t on p.id_dim_type_pret = t.id_dim_type_pret
    inner join {{ ref('dim_statut_pret') }} s on p.id_dim_statut_pret = s.id_dim_statut_pret
    inner join {{ ref('dim_periodicite_remboursement') }} pe
        on p.id_dim_periodicite_remboursement = pe.id_dim_periodicite_remboursement
