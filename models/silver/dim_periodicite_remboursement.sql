select
    row_number() over (order by p.cd_periodicite_remboursement) as id_dim_periodicite_remboursement,
    p.cd_periodicite_remboursement,
    p.lb_periodicite_remboursement,
    m.nb_mois
from {{ ref('stg_periodicite_remboursement') }} p
left join {{ ref('stg_ref_periodicite_mois') }} m
    on p.cd_periodicite_remboursement = m.cd_periodicite_remboursement
