# Regression baselines

Saved model outputs, used to check that a change to the DAX did not change the results.

| File | Contents |
|---|---|
| `baseline_default_profile_2026-12-16.csv` | Net worth of both paths (`nw_a`, `nw_b`) and the gap, for every city, lottery year and wait of 1 to 7 years with data (373 rows), at the default profile: equity 400,000, monthly budget 6,000, rent 4,500 growing 4% a year, 100 sqm, 29% discount |
| `expected_profiles_2026-12-16.csv` | The ten example profiles from `docs/profiles_2026-12-15.md`, with their inputs and expected results |

## How to check

1. Open `dashboard/discount_vs_secondhand.pbip` in Power BI Desktop and refresh (see `SQL/README.md`).
2. In DAX query view, run the query below for the default profile, and export the result.
3. The query should return 373 rows (city, lottery year and wait years with price data). Compare `nw_a` and `nw_b` with the baseline row by row. A change above 1 NIS in any row means the model changed. Blank values mean the path does not pass the financing check, and they must stay blank.

```
EVALUATE
CALCULATETABLE (
    FILTER (
        ADDCOLUMNS (
            CROSSJOIN ( VALUES ( Projects[city] ), VALUES ( Projects[lottery_year] ), VALUES ( WaitAxis[Wait Years] ) ),
            "nw_a", [NW A],
            "nw_b", [NW B],
            "gap", [Gap A minus B],
            "ok", [Data OK]
        ),
        [ok]
    ),
    TREATAS ( { 400000 }, Equity[Equity] ),
    TREATAS ( { 6000 }, MonthlyPayment[MonthlyPayment] ),
    TREATAS ( { 4500 }, Rent[Rent] )
)
```

For a single profile, set the dashboard's slicers to the inputs in `expected_profiles_2026-12-16.csv` and compare the net worth cards.

The checks run on 17.12.2026 are listed in `docs/review_changes_2026-12-16.md`.
