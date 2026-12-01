with cleaned_type_pret as
(
    select
        nullif(upper(trim(cd_type_pret)), '') as cd_type_pret,
        nullif(trim(regexp_replace(lb_type_pret, '\\s+', ' ')), '') as lb_type_pret
    from {{ source('bronze', 'tb_type_pret') }}
),

ranked_type_pret as
(
    select *,
        row_number() over (
            partition by cd_type_pret
            order by lb_type_pret
        ) as rn
    from cleaned_type_pret
)

select *,
    case
        when cd_type_pret is null then 'missing_type_pret_code'
        when lb_type_pret is null then 'missing_type_pret_label'
        when rn > 1 then 'duplicate_key'
    end as rejected_reason
from ranked_type_pret
