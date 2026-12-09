-- Total revenue and units per publisher group.

select
    b.publisher_group   as publisher_name,
    sum(f.sales_value)  as total_revenue,
    sum(f.volume_sold)  as total_books_sold
from {{ ref('fct_sales') }} as f
join {{ ref('dim_books') }} as b
    on f.isbn = b.isbn
group by b.publisher_group
