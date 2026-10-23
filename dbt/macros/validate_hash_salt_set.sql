{% macro validate_hash_salt_set() -%}
    {%- if execute and not env_var('AIRDNA_HASH_SALT', '') -%}
        {{ exceptions.raise_compiler_error(
            'the `AIRDNA_HASH_SALT` environment variable is not set'
        ) }}
    {%- endif -%}
{%- endmacro %}
