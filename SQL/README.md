# SQL layer (PostgreSQL)

Database `real_estate` on localhost. Power BI reads the views below (Projects, PriceGrowth, Rates, ConstructionIndex) and the table `purchase_tax_brackets`.

## Run order

| Step | File | Creates |
|---|---|---|
| 1 | `01_create_tables.sql` | `secondhand_deals_clean`, `discounted_projects_clean` |
| 2 | load the clean CSVs (below) | |
| 3 | `06_create_helper_tables.sql` | `construction_input_index`, `mortgage_rates`, `purchase_tax_brackets` |
| 4 | load the helper CSVs (below) | |
| 5 | `05_price_growth_by_city_year.sql` | view `price_growth_by_city_year` |
| 6 | `07_mortgage_rates_by_year.sql` | view `annual_rates` |
| 7 | `08_projects_in_analysis.sql` | view `projects_in_analysis` (expected: 433 projects, 31 cities) |
| 8 | `09_project_purchase_price.sql` | view `project_purchase_price` (expected: 425 projects, 29 cities) |
| 9 | `10_construction_index_by_year.sql` | view `construction_index_by_year` |

`02`, `03` and `04` are exploration queries (counts per city and year, coverage per city); they create nothing.

## Loading the CSVs (psql, from the repository root)

The CSV headers must match the table columns. The clean deals file has `Year`; rename the header or list the columns in `\copy`.

```
\copy secondhand_deals_clean (keyvalue, city_name, year, price_per_sqm, buildingyear, area_sqm, price) FROM 'data/clean/secondhand_deals_clean.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy discounted_projects_clean FROM 'data/clean/discounted_projects_clean.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy construction_input_index FROM 'data/raw/construction_input_index_2026-12-14.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy mortgage_rates FROM 'data/raw/mortgage_rates_2026-12-14.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy purchase_tax_brackets FROM 'data/raw/purchase_tax_brackets_2026-12-14.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
```

Check after loading: 62,533 deals, 1,399 projects, 154 index months (one row per year and month).

## Opening the dashboard

1. Open `dashboard/discount_vs_secondhand.pbip` in Power BI Desktop.
2. In Transform data → Edit parameters, set `ProjectFolder` to the folder where you cloned the repository. The city coordinates table reads `data/raw/city_coordinates_2026-12-15.csv` from there.
3. Point the PostgreSQL source to your server (database `real_estate`) and refresh.

To check the results after a change, see `tests/README.md`.
