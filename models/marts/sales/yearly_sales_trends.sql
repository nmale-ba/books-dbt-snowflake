-- Revenue, units and number of distinct titles per year, with year-over-year revenue growth.

with yearly as (

    select
        sales_year,
        sum(sales_value)        as total_revenue,
        sum(volume_sold)        as total_books_sold,
        count(distinct isbn)    as unique_books_sold
    from {{ ref('fct_sales') }}
    group by sales_year

)

select
    *,
    round(
        100 * (total_revenue - lag(total_revenue) over (order by sales_year))
            / nullif(lag(total_revenue) over (order by sales_year), 0),
        1
    ) as revenue_growth_pct
from yearly
