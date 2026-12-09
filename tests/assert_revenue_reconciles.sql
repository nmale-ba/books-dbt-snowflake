-- Singular test: revenue in the final yearly mart must equal revenue in staging.
-- The test fails if this query returns any rows.

with staged as (
    select sales_year, sum(sales_value) as revenue
    from {{ ref('stg_books_sales') }}
    group by sales_year
),

mart as (
    select sales_year, total_revenue as revenue
    from {{ ref('yearly_sales_trends') }}
)

select s.sales_year, s.revenue as staged_revenue, m.revenue as mart_revenue
from staged as s
left join mart as m
    on s.sales_year = m.sales_year
where m.revenue is null
   or abs(s.revenue - m.revenue) > 0.01
