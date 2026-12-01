with cleaned_statut_pret as
(
    select
        nullif(upper(trim(cd_statut_pret)), '') as cd_statut_pret,
        nullif(trim(regexp_replace(lb_statut_pret, '\\s+', ' ')), '') as lb_statut_pret
    from {{ source('bronze', 'tb_statut_pret') }}
),

ranked_statut_pret as
(
    select *,
        row_number() over (
            partition by cd_statut_pret
            order by lb_statut_pret
        ) as rn
    from cleaned_statut_pret
)

select *,
    case
        when cd_statut_pret is null then 'missing_statut_pret_code'
        when lb_statut_pret is null then 'missing_statut_pret_label'
        when rn > 1 then 'duplicate_key'
    end as rejected_reason
from ranked_statut_pret
