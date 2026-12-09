-- Genre dimension with lifetime sales. Books without a Google Books genre are grouped as 'Unknown'.

select
    coalesce(b.genre, 'Unknown')   as genre,
    count(distinct b.isbn)         as books_in_genre,
    sum(f.volume_sold)             as total_books_sold,
    sum(f.sales_value)             as total_revenue
from {{ ref('fct_sales') }} as f
join {{ ref('dim_books') }} as b
    on f.isbn = b.isbn
group by 1
