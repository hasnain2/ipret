{# Text : trim, collapse spaces, placeholders ('', '-', N/A, NULL) -> NULL #}
{% macro clean_text(col) -%}
(case
    when upper(trim({{ col }})) in ('', '-', 'N/A', 'NA', 'NULL', 'NONE') then null
    else regexp_replace(trim({{ col }}), '\\s+', ' ')
end)
{%- endmacro %}

{# Dates : YYYY-MM-DD, DD/MM/YYYY, DD-MM-YYYY, DD.MM.YYYY, DD/MM/YY (spaces ignored) #}
{% macro parse_date(col) -%}
(case
    when regexp_like(trim({{ col }}), '^\\d{4}-\\d{2}-\\d{2}$')
        then try_to_date(trim({{ col }}), 'YYYY-MM-DD')
    when regexp_like(trim({{ col }}), '^\\d{2}[/.-]\\d{2}[/.-]\\d{4}$')
        then try_to_date(regexp_replace(trim({{ col }}), '[/.-]', '/'), 'DD/MM/YYYY')
    when regexp_like(trim({{ col }}), '^\\d{2}[/.-]\\d{2}[/.-]\\d{2}$')
        then try_to_date(regexp_replace(trim({{ col }}), '[/.-]', '/'), 'DD/MM/YY')
end)
{%- endmacro %}

{# Amounts : "444 000,00", "1 668,59 EUR", "3,18 %", "199.79" -> number #}
{% macro to_amount(col, scale=2) -%}
try_to_decimal(replace(regexp_replace({{ col }}, '[^0-9,.-]', ''), ',', '.'), 18, {{ scale }})
{%- endmacro %}
