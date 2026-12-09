-- Revenue, units and number of titles per genre (known genres only).

select
    genre,
    total_revenue,
    total_books_sold,
    books_in_genre as total_books
from {{ ref('dim_genres') }}
where genre <> 'Unknown'
