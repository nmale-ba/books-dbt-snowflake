-- Author dimension (author + publisher group) with lifetime sales.

with author_sales as (

    select
        author_id,
        sum(volume_sold)  as total_books_sold,
        sum(sales_value)  as total_revenue
    from {{ ref('fct_sales') }}
    where author_id is not null
    group by author_id

)

select
    a.author_id,
    a.author_name,
    a.publisher_group,
    a.books_count,
    a.avg_rating,
    coalesce(s.total_books_sold, 0) as total_books_sold,
    coalesce(s.total_revenue, 0)    as total_revenue
from {{ ref('int_authors') }} as a
left join author_sales as s
    on a.author_id = s.author_id
