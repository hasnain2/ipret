select cd_periodicite_remboursement, lb_periodicite_remboursement
from {{ ref('_stg_periodicite_remboursement_deduplicated') }}
where rejected_reason is null
