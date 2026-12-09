-- Top 10 publisher groups by copies sold.

with publishers as (

    select
        b.publisher_group,
        sum(f.volume_sold)          as total_books_sold,
        sum(f.sales_value)          as total_revenue,
        round(avg(b.rating), 2)     as avg_rating
    from {{ ref('fct_sales') }} as f
    join {{ ref('dim_books') }} as b
        on f.isbn = b.isbn
    group by b.publisher_group

)

select
    rank() over (order by total_books_sold desc) as sales_rank,
    *
from publishers
qualify sales_rank <= 10
