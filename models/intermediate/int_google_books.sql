-- Google Books attributes, one row per ISBN.

select
    isbn,
    gb_title,
    gb_author,
    gb_desc,
    gb_pages,
    genre
from {{ ref('stg_books_sales') }}
qualify row_number() over (partition by isbn order by sales_year desc) = 1
