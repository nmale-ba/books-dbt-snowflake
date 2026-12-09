{#- Converts a text date such as '27/02/2014' into a DATE. Returns NULL instead of failing on bad values. -#}
{% macro parse_date(date_column, format='DD/MM/YYYY') %}
    try_to_date({{ date_column }}, '{{ format }}')
{% endmacro %}
