with cleaned_ref_periodicite_mois as
(
    select
        nullif(upper(trim(cd_periodicite_remboursement)), '') as cd_periodicite_remboursement,
        try_to_number(trim(nb_mois)) as nb_mois
    from {{ ref('ref_periodicite_mois') }}
),

ranked_ref_periodicite_mois as
(
    select *,
        row_number() over (
            partition by cd_periodicite_remboursement
            order by nb_mois
        ) as rn
    from cleaned_ref_periodicite_mois
)

select *,
    case
        when cd_periodicite_remboursement is null then 'missing_periodicity_code'
        when nb_mois is null or nb_mois <= 0 then 'invalid_months'
        when rn > 1 then 'duplicate_key'
    end as rejected_reason
from ranked_ref_periodicite_mois
