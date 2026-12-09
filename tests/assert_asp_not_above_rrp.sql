-- Singular test: average selling price should not be wildly above the recommended retail price.
-- Flags rows where ASP is more than double the RRP. Set to warn so it reports without blocking the build.
{{ config(severity='warn') }}

select isbn, sales_year, recommended_retail_price, average_selling_price
from {{ ref('int_sales') }}
where recommended_retail_price > 0
  and average_selling_price > 2 * recommended_retail_price
