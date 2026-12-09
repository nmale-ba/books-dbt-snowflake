# UK Bestselling Books — dbt + Snowflake

An end-to-end analytics engineering project: 10 years of UK bestseller data (top 5,000 titles per year, 2014–2023, 50,000 rows) loaded into Snowflake, modelled with dbt into a tested star schema, and served through a Streamlit dashboard running inside Snowflake.

## Architecture

```
CSV files (10) ──► Snowflake RAW.BOOKS (1 table per year)
                         │
                   dbt  ▼
   staging       stg_books_sales            union of all years, typed and cleaned
   intermediate  int_books · int_sales · int_goodreads · int_google_books · int_authors
   marts/core    dim_books · dim_authors · dim_genres · fct_sales      (star schema)
   marts/sales   revenue_by_author · revenue_by_publisher · sales_by_genre ·
                 top_selling_authors · top_selling_publishers ·
                 top_selling_books_by_year · yearly_sales_trends
   snapshots     books_snapshot             SCD Type 2 history of book attributes
                         │
                         ▼
               Streamlit in Snowflake dashboard
```

## What it demonstrates

- **Sources and Jinja**: one staging model unions 10 yearly source tables with a `for` loop instead of 10 copy-pasted blocks.
- **Macros**: `parse_date` (text → DATE) and `clean_genre` (`"['Cooking']"` → `Cooking`).
- **Layered modelling**: staging → intermediate → marts, with materialisations set per folder.
- **Surrogate keys** with `dbt_utils.generate_surrogate_key`.
- **Data tests (56)**: unique, not_null, accepted_values, relationships, `dbt_utils` range and composite-key tests, plus singular tests, including a revenue reconciliation from staging to mart.
- **Snapshot** (SCD Type 2) on book attributes.
- **Documentation and lineage** via `dbt docs`.

## Data quality decisions

| Issue in raw data | Handling |
|---|---|
| 4,150 rows have a Goodreads rating of 0 | Treated as missing (NULL) so averages are not dragged down |
| Google genres stored as list text, e.g. `['Fiction', 'Humor']` | First genre kept, brackets and quotes removed |
| Goodreads author `Na` | Converted to NULL |
| Publish date as `DD/MM/YYYY` text | Parsed to DATE |
| One book with no title | Falls back to the Goodreads / Google Books title |
| ~16% of rows have no author (annuals, reference titles) | Kept in sales totals; excluded from author rankings |

## Run it

```bash
dbt deps
dbt debug
dbt build        # runs models, tests and the snapshot in dependency order
dbt docs generate && dbt docs serve
```

Snowflake setup scripts are in `setup/`. Connection settings go in `~/.dbt/profiles.yml` (see `profiles.example.yml`).

## Key findings

- Revenue grew from £296M (2014) to £402M (2023) across the top 5,000 titles.
- 2020 revenue fell 24.7%, the only large drop in the period (bookshop closures), and recovered 16.4% in 2021.
- Cooking is the highest-revenue genre, followed by Biography & Autobiography.
