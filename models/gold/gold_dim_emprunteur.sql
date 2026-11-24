{{ config(alias='dim_emprunteur') }}

select
    e.id_dim_emprunteur,
    e.valid_from,
    e.valid_to,
    e.is_current_version,
    e.id_emprunteur,
    e.lb_civilite_emprunteur,
    e.lb_nom_emprunteur,
    e.lb_prenom_emprunteur,
    e.dt_naissance_emprunteur,
    datediff('year', e.dt_naissance_emprunteur, current_date) as age,
    e.lb_email_emprunteur,
    e.cd_postal_emprunteur,
    t.cd_type_emprunteur,
    t.lb_type_emprunteur,
    s.cd_statut_emprunteur,
    s.lb_statut_emprunteur
from {{ ref('dim_emprunteur') }} e
    inner join {{ ref('dim_type_emprunteur') }} t on e.id_dim_type_emprunteur = t.id_dim_type_emprunteur
    inner join {{ ref('dim_statut_emprunteur') }} s on e.id_dim_statut_emprunteur = s.id_dim_statut_emprunteur
