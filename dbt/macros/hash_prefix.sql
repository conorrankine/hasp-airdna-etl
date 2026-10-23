{% macro hash_prefix(namespace) -%}
    {%- set salt = env_var('AIRDNA_HASH_SALT', '') -%}
    '{{ (salt ~ ':' ~ namespace ~ ':') | replace("'", "''") }}'
{%- endmacro %}
