with cleaned_statut_emprunteur as
(
    select
        nullif(upper(trim(cd_statut_emprunteur)), '') as cd_statut_emprunteur,
        nullif(trim(regexp_replace(lb_statut_emprunteur, '\\s+', ' ')), '') as lb_statut_emprunteur
    from {{ source('bronze', 'tb_statut_emprunteur') }}
),

ranked_statut_emprunteur as
(
    select *,
        row_number() over (
            partition by cd_statut_emprunteur
            order by lb_statut_emprunteur
        ) as rn
    from cleaned_statut_emprunteur
)

select *,
    case
        when cd_statut_emprunteur is null then 'missing_statut_emprunteur_code'
        when lb_statut_emprunteur is null then 'missing_statut_emprunteur_label'
        when rn > 1 then 'duplicate_key'
    end as rejected_reason
from ranked_statut_emprunteur
