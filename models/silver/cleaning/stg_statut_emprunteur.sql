select cd_statut_emprunteur, lb_statut_emprunteur
from {{ ref('_stg_statut_emprunteur_deduplicated') }}
where rejected_reason is null
