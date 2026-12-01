with cleaned_remboursement as
(
    select
        try_to_number(trim(id_remboursement)) as id_remboursement,
        {{ parse_date('dt_remboursement') }} as dt_remboursement,
        {{ to_amount('mt_rembourse', 2) }} as mt_rembourse,
        {{ to_amount('mt_capital_paye', 2) }} as mt_capital_paye,
        {{ to_amount('mt_interet_paye', 2) }} as mt_interet_paye,
        nullif(upper(trim(cd_mode_remboursement)), '') as cd_mode_remboursement,
        try_to_number(trim(id_pret)) as id_pret
    from {{ source('bronze', 'tb_remboursement') }}
),

ranked_remboursement as
(
    select *,
        row_number() over (
            partition by id_remboursement
            order by dt_remboursement
        ) as rn
    from cleaned_remboursement
)

select *,
    case
        when id_remboursement is null then 'missing_repayment_id'
        when rn > 1 then 'duplicate_key'
        when dt_remboursement is null then 'invalid_repayment_date'
        when mt_rembourse is null or mt_rembourse < 0
          or mt_capital_paye is null or mt_capital_paye < 0
          or mt_interet_paye is null or mt_interet_paye < 0 then 'invalid_repayment_amount'
        when id_pret is null then 'missing_loan_id'
        when cd_mode_remboursement is null then 'missing_mode'
    end as rejected_reason
from ranked_remboursement
