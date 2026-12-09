-- Goodreads attributes, one row per ISBN.

select
    isbn,
    gr_title,
    gr_author,
    gr_rating,
    gr_pages
from {{ ref('stg_books_sales') }}
qualify row_number() over (partition by isbn order by sales_year desc) = 1
