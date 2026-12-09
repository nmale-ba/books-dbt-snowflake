-- One row per book (ISBN). A book can appear in several years; keep its most recent attributes.

select
    isbn,
    book_title,
    author_name,
    publisher_group,
    imprint,
    binding,
    publish_date,
    product_class
from {{ ref('stg_books_sales') }}
qualify row_number() over (partition by isbn order by sales_year desc) = 1
