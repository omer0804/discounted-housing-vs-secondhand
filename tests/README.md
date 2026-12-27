# Checks and reference results

Saved model outputs and the DAX queries that produce them, used to check that a change to the model did not change the results. All files dated 2026-12-27 belong to the current model, where the resale price is the city median.

| File | Contents |
|---|---|
| `baseline_default_profile_2026-12-27.csv` | Net worth of both paths (`nw_a` discounted, `nw_b` resale) and the gap, for every city, lottery year and wait of 1 to 7 years with data (373 rows), at the dashboard's default profile: equity 400,000, monthly budget 6,000, rent 4,500 growing 4% a year, 100 sqm, 29% discount |
| `queries/` | The DAX queries. Each one states its inputs and the file with the expected result |
| `results/` | Expected results at the README profile: equity 400,000, budget 9,000, rent 4,500 or 6,500 growing 2% a year, 100 sqm |
| `historical/` | Reference results of the original model, where the resale price was derived from the project price and the discount (commit 95805dd). They should not match the current model |

## How to check

1. Open `dashboard/discount_vs_secondhand.pbix`, or open the `.pbip` in Power BI Desktop and refresh (see `SQL/README.md`).
2. Run a query from `queries/` in DAX query view.
3. Compare with the expected file. A change above 1 NIS in any row means the model changed. Blank values mean the path does not pass the financing check, and they must stay blank.

## Results of the checks (27.12.2026)

| Check | Query | Result |
|---|---|---|
| Net worth against a separate calculation from the source CSV files | `01_groups.dax` | All 373 rows of the default profile agree. Compared by wait: row and blank counts, totals and weighted totals of both paths |
| Discounted path against the original model | `01_groups.dax` | Unchanged in all 373 rows, as expected |
| Same-city findings | `02_same_city_scenarios.dax` | Matches the earlier test of this pricing method and the README tables |
| Waterfall parts add up to the gap | `02_same_city_scenarios.dax` | Largest difference below 0.000001 NIS |
| Nearby cities | `03_nearby_cities.dax` | Resale ahead in 7 of 27 groups |
| The discount does not change the resale price | `04_resale_price_vs_discount.dax` | Change of exactly 0 across 41 discounts (10% to 50%) in all 67 groups |
| Financing limits | `05_financing_check.dax` | No resale purchase above 75% loan-to-value passes. In the separate calculation, both paths pass exactly when the loan is up to 75% of the value and the monthly payment is within the budget |

In `historical/`, `expected_profiles_2026-12-16.csv` holds three of the ten example profiles from `docs/profiles_2026-12-15.md` (profiles 1, 3 and 6), and `same_city_scenarios_original_model.csv` holds the same-city findings of the original model at the README profile.
