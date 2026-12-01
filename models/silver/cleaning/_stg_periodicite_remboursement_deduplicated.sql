with cleaned_periodicite_remboursement as
(
    select
        nullif(upper(trim(cd_periodicite_remboursement)), '') as cd_periodicite_remboursement,
        nullif(trim(regexp_replace(lb_periodicite_remboursement, '\\s+', ' ')), '') as lb_periodicite_remboursement
    from {{ source('bronze', 'tb_periodicite_remboursement') }}
),

ranked_periodicite_remboursement as
(
    select *,
        row_number() over (
            partition by cd_periodicite_remboursement
            order by lb_periodicite_remboursement
        ) as rn
    from cleaned_periodicite_remboursement
)

select *,
    case
        when cd_periodicite_remboursement is null then 'missing_periodicite_remboursement_code'
        when lb_periodicite_remboursement is null then 'missing_periodicite_remboursement_label'
        when rn > 1 then 'duplicate_key'
    end as rejected_reason
from ranked_periodicite_remboursement
