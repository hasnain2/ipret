with cleaned_pret as
(
    select
        try_to_number(trim(id_pret)) as id_pret,
        {{ parse_date('dt_pret') }} as dt_pret,
        {{ to_amount('mt_pret', 2) }} as mt_pret,
        try_to_number(trim(nb_duree_remboursement)) as nb_duree_remboursement,
        {{ to_amount('tx_interet_pret', 2) }} as tx_interet_pret,
        nullif(upper(trim(cd_type_pret)), '') as cd_type_pret,
        try_to_number(trim(id_emprunteur)) as id_emprunteur,
        nullif(upper(trim(cd_statut_pret)), '') as cd_statut_pret,
        nullif(upper(trim(cd_periodicite_remboursement)), '') as cd_periodicite_remboursement
    from {{ source('bronze', 'tb_pret') }}
),

ranked_pret as
(
    select *,
        row_number() over (
            partition by id_pret
            order by dt_pret, mt_pret
        ) as rn
    from cleaned_pret
)

select *,
    case
        when id_pret is null then 'missing_loan_id'
        when rn > 1 then 'duplicate_key'
        when dt_pret is null then 'invalid_loan_date'
        when dt_pret > current_date then 'future_loan_date'
        when mt_pret is null or mt_pret <= 0 then 'invalid_loan_amount'
        when nb_duree_remboursement is null or nb_duree_remboursement <= 0 then 'invalid_duration'
        when tx_interet_pret is null or tx_interet_pret < 0 or tx_interet_pret > 100 then 'invalid_interest_rate'
        when id_emprunteur is null then 'missing_borrower_id'
        when cd_type_pret is null or cd_statut_pret is null or cd_periodicite_remboursement is null then 'missing_code'
    end as rejected_reason
from ranked_pret
