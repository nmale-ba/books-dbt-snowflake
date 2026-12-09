-- One row per book per sales year (all 10 yearly files stacked together).
-- Light cleaning only: rename to snake_case, cast types, turn placeholder values into NULL.

{% set years = range(2014, 2024) %}

with unioned as (

    {% for year in years %}
    select
        *,
        {{ year }} as source_year
    from {{ source('raw_books', 'final_books_dataset_' ~ year) }}
    {% if not loop.last %}union all{% endif %}
    {% endfor %}

)

select
    -- keys
    cast(isbn as varchar)                       as isbn,
    cast(sales_year as integer)                 as sales_year,
    cast(position as integer)                   as chart_position,

    -- book details
    title                                       as book_title,
    author                                      as author_name,
    imprint,
    publisher_group,
    binding,
    {{ parse_date('publ_date') }}               as publish_date,
    product_class,

    -- sales measures
    cast(volume as integer)                     as volume_sold,
    cast(value as decimal(18, 2))                as sales_value,
    cast(rrp as decimal(10, 2))                  as recommended_retail_price,
    cast(asp as decimal(10, 2))                  as average_selling_price,

    -- Goodreads enrichment (a rating of 0 means "no rating", so treat it as missing)
    gr_title,
    nullif(gr_author, 'Na')                     as gr_author,
    nullif(cast(gr_rating as decimal(3, 2)), 0)  as gr_rating,
    cast(gr_pages as integer)                   as gr_pages,

    -- Google Books enrichment
    gb_title,
    gb_author,
    gb_desc,
    cast(gb_pages as integer)                   as gb_pages,
    {{ clean_genre('gb_genre') }}               as genre,

    source_year

from unioned
