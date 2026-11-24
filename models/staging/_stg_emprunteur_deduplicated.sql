with cleaned_emprunteur as
(
    select
        try_to_number(trim(id_emprunteur)) as id_emprunteur,
        case
            when upper(trim(lb_civilite_emprunteur)) in ('M.', 'M', 'MR') then 'M.'
            when upper(trim(lb_civilite_emprunteur)) in ('MME', 'MADAME') then 'Mme'
            else 'Inconnu'
        end as lb_civilite_emprunteur,
        {{ clean_text('lb_nom_emprunteur') }} as lb_nom_emprunteur,
        {{ clean_text('lb_prenom_emprunteur') }} as lb_prenom_emprunteur,
        {{ parse_date('dt_naissance_emprunteur') }} as dt_naissance_emprunteur,
        case
            when regexp_like(trim(lb_email_emprunteur), '^[^@\\s]+@[^@\\s]+\\.[^@\\s]+$')
                then lower(trim(lb_email_emprunteur))
        end as lb_email_emprunteur,
        case
            when regexp_like(trim(cd_postal_emprunteur), '^\\d{5}$') then trim(cd_postal_emprunteur)
        end as cd_postal_emprunteur,
        nullif(upper(trim(cd_type_emprunteur)), '') as cd_type_emprunteur,
        nullif(upper(trim(cd_statut_emprunteur)), '') as cd_statut_emprunteur
    from {{ source('bronze', 'tb_emprunteur') }}
),

ranked_emprunteur as
(
    select *,
        row_number() over (
            partition by id_emprunteur
            order by dt_naissance_emprunteur
        ) as rn
    from cleaned_emprunteur
)

select *,
    case
        when id_emprunteur is null then 'missing_borrower_id'
        when rn > 1 then 'duplicate_key'
        when dt_naissance_emprunteur is null then 'invalid_birth_date'
        when dt_naissance_emprunteur > current_date
          or dt_naissance_emprunteur < '1900-01-01'::date then 'birth_date_out_of_range'
        when lb_nom_emprunteur is null or lb_prenom_emprunteur is null then 'missing_name'
        when cd_type_emprunteur is null or cd_statut_emprunteur is null then 'missing_type_or_status'
    end as rejected_reason
from ranked_emprunteur
