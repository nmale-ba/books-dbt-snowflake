-- Top 10 books by revenue within each sales year.

select
    f.sales_year,
    rank() over (partition by f.sales_year order by f.sales_value desc) as rank_in_year,
    f.isbn,
    b.book_title          as title,
    b.author_name,
    f.sales_value         as total_revenue,
    f.volume_sold         as total_books_sold
from {{ ref('fct_sales') }} as f
join {{ ref('dim_books') }} as b
    on f.isbn = b.isbn
qualify rank_in_year <= 10
