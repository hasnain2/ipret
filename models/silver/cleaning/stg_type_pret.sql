select cd_type_pret, lb_type_pret
from {{ ref('_stg_type_pret_deduplicated') }}
where rejected_reason is null
