-- Total revenue and units per author (across all publisher groups).

select
    b.author_name,
    sum(f.sales_value)  as total_revenue,
    sum(f.volume_sold)  as total_books_sold
from {{ ref('fct_sales') }} as f
join {{ ref('dim_books') }} as b
    on f.isbn = b.isbn
where b.author_name is not null
group by b.author_name
