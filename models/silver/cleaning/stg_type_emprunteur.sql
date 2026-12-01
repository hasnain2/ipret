select cd_type_emprunteur, lb_type_emprunteur
from {{ ref('_stg_type_emprunteur_deduplicated') }}
where rejected_reason is null
