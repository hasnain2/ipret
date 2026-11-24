select
    row_number() over (order by se.dbt_scd_id) as id_dim_emprunteur,
    se.dbt_valid_from as valid_from,
    se.dbt_valid_to as valid_to,
    case when se.dbt_valid_to is null then 1 else 0 end as is_current_version,
    se.id_emprunteur,
    se.lb_civilite_emprunteur,
    se.lb_nom_emprunteur,
    se.lb_prenom_emprunteur,
    se.dt_naissance_emprunteur,
    se.lb_email_emprunteur,
    se.cd_postal_emprunteur,
    tp.id_dim_type_emprunteur,
    st.id_dim_statut_emprunteur
from {{ ref('snap_emprunteur') }} se
    left outer join {{ ref('dim_type_emprunteur') }} tp on se.cd_type_emprunteur = tp.cd_type_emprunteur
    left outer join {{ ref('dim_statut_emprunteur') }} st on se.cd_statut_emprunteur = st.cd_statut_emprunteur
where tp.cd_type_emprunteur is not null
    and st.cd_statut_emprunteur is not null
