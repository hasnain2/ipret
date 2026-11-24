select cd_periodicite_remboursement, nb_mois
from {{ ref('_stg_ref_periodicite_mois_deduplicated') }}
where rejected_reason is null
