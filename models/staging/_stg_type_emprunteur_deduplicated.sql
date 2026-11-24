with cleaned_type_emprunteur as
(
    select
        nullif(upper(trim(cd_type_emprunteur)), '') as cd_type_emprunteur,
        nullif(trim(regexp_replace(lb_type_emprunteur, '\\s+', ' ')), '') as lb_type_emprunteur
    from {{ source('bronze', 'tb_type_emprunteur') }}
),

ranked_type_emprunteur as
(
    select *,
        row_number() over (
            partition by cd_type_emprunteur
            order by lb_type_emprunteur
        ) as rn
    from cleaned_type_emprunteur
)

select *,
    case
        when cd_type_emprunteur is null then 'missing_type_emprunteur_code'
        when lb_type_emprunteur is null then 'missing_type_emprunteur_label'
        when rn > 1 then 'duplicate_key'
    end as rejected_reason
from ranked_type_emprunteur
