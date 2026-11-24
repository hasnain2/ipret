with repayment_detail as (
    select
        r.id_remboursement,
        r.dt_remboursement,
        r.id_pret,
        p.id_emprunteur,
        r.cd_mode_remboursement,
        r.mt_rembourse,
        r.mt_capital_paye,
        r.mt_interet_paye,
        1 as repayment_count
    from {{ ref('stg_remboursement') }} r
    inner join {{ ref('stg_pret') }} p on r.id_pret = p.id_pret
),

joined as (
    select
        rd.id_remboursement,
        rd.dt_remboursement,
        e.id_dim_emprunteur,
        pr.id_dim_pret,
        cal.id_dim_calendar,
        m.id_dim_mode_remboursement,
        rd.mt_rembourse,
        rd.mt_capital_paye,
        rd.mt_interet_paye,
        rd.repayment_count
    from repayment_detail rd
    left join {{ ref('dim_emprunteur') }} e
        on rd.id_emprunteur = e.id_emprunteur
    left join {{ ref('dim_pret') }} pr
        on rd.id_pret = pr.id_pret
    left join {{ ref('dim_calendar') }} cal
        on rd.dt_remboursement = cal.dt_calendar
    left join {{ ref('dim_mode_remboursement') }} m
        on rd.cd_mode_remboursement = m.cd_mode_remboursement
    qualify row_number() over (
        partition by rd.id_remboursement
        order by e.valid_from desc, pr.valid_from desc
    ) = 1
)

select
    id_remboursement,
    id_dim_calendar,
    id_dim_emprunteur,
    id_dim_pret,
    id_dim_mode_remboursement,
    mt_rembourse,
    mt_capital_paye,
    mt_interet_paye,
    repayment_count
from joined
where id_dim_emprunteur is not null
    and id_dim_pret is not null
    and id_dim_calendar is not null
    and id_dim_mode_remboursement is not null
