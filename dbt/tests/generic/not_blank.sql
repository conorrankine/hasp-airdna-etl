{% test not_blank(model, column_name) %}
    SELECT {{ adapter.quote(column_name) }}
    FROM {{ model }}
    WHERE REGEXP_FULL_MATCH({{ adapter.quote(column_name) }}, '\s*')
{% endtest %}
