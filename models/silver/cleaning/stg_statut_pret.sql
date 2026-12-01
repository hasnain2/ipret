select cd_statut_pret, lb_statut_pret
from {{ ref('_stg_statut_pret_deduplicated') }}
where rejected_reason is null
