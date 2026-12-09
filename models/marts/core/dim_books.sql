-- Book dimension: core attributes + Goodreads + Google Books in one place.

select
    b.isbn,
    -- one raw row has no title; fall back to the Goodreads / Google Books title
    coalesce(b.book_title, gr.gr_title, gb.gb_title, 'Unknown title') as book_title,
    {{ dbt_utils.generate_surrogate_key(['b.author_name', 'b.publisher_group']) }} as author_id,
    b.author_name,
    b.publisher_group,
    b.imprint,
    b.binding,
    b.publish_date,
    b.product_class,
    gb.genre,
    gr.gr_rating                          as rating,
    coalesce(gr.gr_pages, gb.gb_pages)    as pages,
    gb.gb_desc                            as description
from {{ ref('int_books') }} as b
left join {{ ref('int_goodreads') }} as gr
    on b.isbn = gr.isbn
left join {{ ref('int_google_books') }} as gb
    on b.isbn = gb.isbn
