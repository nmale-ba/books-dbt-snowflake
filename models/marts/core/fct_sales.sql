-- Sales fact: one row per book per year. Join to dim_books / dim_authors for attributes.

select
    s.sales_id,
    s.isbn,
    case when b.author_name is not null then b.author_id end as author_id,
    s.sales_year,
    s.chart_position,
    s.volume_sold,
    s.sales_value,
    s.recommended_retail_price,
    s.average_selling_price
from {{ ref('int_sales') }} as s
left join {{ ref('dim_books') }} as b
    on s.isbn = b.isbn
