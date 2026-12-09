-- One row per author + publisher group (some authors publish with more than one group).
-- Average rating is taken across the author's distinct books, not across repeated yearly rows.

with books as (

    select
        b.isbn,
        b.author_name,
        b.publisher_group,
        g.gr_rating
    from {{ ref('int_books') }} as b
    left join {{ ref('int_goodreads') }} as g
        on b.isbn = g.isbn
    where b.author_name is not null

)

select
    {{ dbt_utils.generate_surrogate_key(['author_name', 'publisher_group']) }} as author_id,
    author_name,
    publisher_group,
    count(*)                      as books_count,
    round(avg(gr_rating), 2)      as avg_rating
from books
group by author_name, publisher_group
