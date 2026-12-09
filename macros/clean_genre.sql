{#- Google Books genres arrive as list-style text, e.g. "['Cooking']" or "['Fiction', 'Humor']".
    This keeps the first genre and strips the brackets and quotes -> 'Cooking'. -#}
{% macro clean_genre(genre_column) %}
    nullif(
        trim(
            replace(replace(replace(replace(split_part({{ genre_column }}, ',', 1), '[', ''), ']', ''), '''', ''), '"', '')
        ),
        ''
    )
{% endmacro %}
