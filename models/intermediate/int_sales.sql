-- One row per book per sales year, with a stable surrogate key.

select
    {{ dbt_utils.generate_surrogate_key(['isbn', 'sales_year']) }} as sales_id,
    isbn,
    sales_year,
    chart_position,
    volume_sold,
    sales_value,
    recommended_retail_price,
    average_selling_price
from {{ ref('stg_books_sales') }}
