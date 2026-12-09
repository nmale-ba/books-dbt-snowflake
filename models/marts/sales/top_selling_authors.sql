-- Top 10 authors by copies sold.

with authors as (

    select
        b.author_name,
        sum(f.volume_sold)          as total_books_sold,
        sum(f.sales_value)          as total_revenue,
        round(avg(b.rating), 2)     as avg_rating
    from {{ ref('fct_sales') }} as f
    join {{ ref('dim_books') }} as b
        on f.isbn = b.isbn
    where b.author_name is not null
    group by b.author_name

)

select
    rank() over (order by total_books_sold desc) as sales_rank,
    *
from authors
qualify sales_rank <= 10
