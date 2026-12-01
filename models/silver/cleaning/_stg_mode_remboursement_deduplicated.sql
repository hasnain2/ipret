with cleaned_mode_remboursement as
(
    select
        nullif(upper(trim(cd_mode_remboursement)), '') as cd_mode_remboursement,
        nullif(trim(regexp_replace(lb_mode_remboursement, '\\s+', ' ')), '') as lb_mode_remboursement
    from {{ source('bronze', 'tb_mode_remboursement') }}
),

ranked_mode_remboursement as
(
    select *,
        row_number() over (
            partition by cd_mode_remboursement
            order by lb_mode_remboursement
        ) as rn
    from cleaned_mode_remboursement
)

select *,
    case
        when cd_mode_remboursement is null then 'missing_mode_remboursement_code'
        when lb_mode_remboursement is null then 'missing_mode_remboursement_label'
        when rn > 1 then 'duplicate_key'
    end as rejected_reason
from ranked_mode_remboursement
