select cd_mode_remboursement, lb_mode_remboursement
from {{ ref('_stg_mode_remboursement_deduplicated') }}
where rejected_reason is null
