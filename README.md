# Discounted housing vs. second-hand apartments in Israel

**When does the financial advantage of winning a discounted apartment outweigh the cost of waiting for construction?**

A historical scenario analysis and interactive dashboard comparing Israel's *Mechir LaMishtaken* lottery program with buying second-hand on lottery day.

[עברית](README.he.md) · [Open the Power BI report (PBIX)](dashboard/discount_vs_secondhand.pbix) · [Model documentation](docs/model_spec.md)

**425 projects · 29 cities · 62,533 cleaned second-hand transactions**

**Power Query · PostgreSQL · Power BI (DAX, PBIP)**

![Power BI dashboard comparing net worth across cities, with editable assumptions](docs/images/01_cities.png)

*2017 lotteries, 4 years of waiting. Green bars show the modeled net-worth advantage of the discounted apartment. All 13 comparable cities favor waiting under the default assumptions; cities without a bar lack a valid comparison. The dashboard is in Hebrew.*

## What the analysis found

| Finding | Evidence from the model |
| --- | --- |
| **Waiting erodes the advantage** | With the default profile, waiting is ahead in 39/39 comparable city-year groups after 4 years, 33/34 after 5, and 23/25 after 6. |
| **The apparent gain is not the true advantage** | Ashkelon, 2017: a ₪400,667 paper gain versus a ₪208,960 advantage over buying second-hand after 4 years. |
| **Location changes the comparison** | Rishon LeZion, 2017: after 5 years, the discounted apartment beats buying in the same city by ₪81,246, yet a retrospective comparison with second-hand in Herzliya shows a ₪289,319 advantage for that alternative. |
| **Rent changes the break-even point** | Raising monthly rent to ₪6,500 makes waiting less favorable: 12/34 comparable groups after 5 years and 0/25 after 6 in the modeled scenarios. |

Default profile: ₪400,000 starting equity, ₪6,000 monthly housing budget, ₪4,500 rent with 4% annual growth, 100 m² apartment and 29% estimated discount. Counts include only city-year groups in which both alternatives meet the model's financing check; the comparison groups change as the waiting period increases. The cross-city example uses ₪650,000 equity, ₪9,000 budget, ₪6,500 rent and a 75 km radius.

## From data to a decision model

| Stage | My analytical work |
| --- | --- |
| **Data exploration and cleaning** | Investigated missing values, duplicates and outliers; identified that `dealnature` represents floor area and the rooms field is empty. Cleaned government transaction and lottery data in Power Query. |
| **SQL** | Built PostgreSQL views for city-year median prices, annual growth, lending rates and indexed project prices. Used CTEs, joins, window functions and a 30-transaction minimum for comparable city-years. |
| **Model design** | Defined the outcome as net worth at delivery, with equal starting equity and housing budgets. Included staged construction payments, rent, mortgage interest, purchase tax and grants. |
| **Dashboard** | Designed the interactive comparison, waiting-time sensitivity, a waterfall explaining the difference, and cross-city alternatives within a user-selected radius. |

**Data funnel:** 1,399 cleaned lottery projects → 725 program projects with a matched city → 433 meeting the transaction-coverage rule → 425 with usable indexed prices, across 29 cities. Historical market-price growth is measured through 2024.

### Why this metric?

```
Net worth at delivery = apartment value − remaining mortgage + remaining cash
Advantage of waiting  = discounted-apartment net worth − second-hand net worth
```

Repaying mortgage principal reduces cash and debt equally. In a same-city comparison, the assumed market value at delivery cancels out, leaving the discount, grant, rent, interest and tax as the drivers of the gap.

![Power BI waterfall explaining the modeled net-worth gap in Ashkelon](docs/images/02_city_waterfall.png)

*Ashkelon, 2017, 4-year wait. ₪842,601 vs. ₪633,641 net worth. The waterfall separates the benefit of the discount and grant from rent and interest.*

**Additional dashboard examples:** [Afula: the advantage turns negative at 6 years](docs/images/03_flip.png) · [Cross-city comparison: Rishon LeZion vs. nearby cities](docs/images/04_cross_city.png)

## Testing the main assumption

How large is the discount? I matched public tender parcels to transaction records, analyzed 1,848 usable matched sales, and estimated a median discount of 29% across 18 tender-year comparisons. Because market/winner classification uses price thresholds rather than verified buyer status, the estimate is uncertain; sensitivity checks produced values of approximately 23–38%. The dashboard also offers a 21% reference scenario and a custom discount (10–50%).

[Discount estimation and sensitivity](docs/true_discount_check_2026-12-15.md) · [Reproduction script](analysis/true_discount_check.ps1)

Validation includes a saved 373-row regression baseline, example profiles, and checks of the discount scenarios. See [test instructions](tests/README.md).

## Explore or reproduce

| Resource | What's inside |
| --- | --- |
| [Power BI report (.pbix)](dashboard/discount_vs_secondhand.pbix) | Interactive report; open in Power BI Desktop |
| [Power BI project (.pbip)](dashboard/discount_vs_secondhand.pbip) | Version-controlled report and semantic model |
| [SQL layer](SQL/README.md) | PostgreSQL setup, CSV loading, query sequence and Power BI refresh |
| [Clean data](data/clean/) | Cleaned transactions and lottery projects |
| [Model specification](docs/model_spec.md) · [Scenario results](docs/scenario_findings_2026-12-15.md) | Assumptions, calculations and additional results |
| [Regression baselines](tests/) | Saved outputs for model checks |

The raw transaction files are not bundled. Download them from the source below to reproduce the original cleaning and parcel-level discount calculation. [Detailed write-up](docs/archive/readme_en_2026-12-24.md).

**Data sources:** [Government real-estate transaction dataset](https://www.odata.org.il/dataset/nadlan), [Ministry of Housing lottery site](https://www.dira.moch.gov.il/), [Israel Land Authority tenders](https://apps.land.gov.il/MichrazimSite/), [Central Bureau of Statistics](https://www.cbs.gov.il/), [Bank of Israel](https://www.boi.org.il/) and [Israel Tax Authority](https://www.gov.il/he/departments/israel_tax_authority/govil-landing-page).

**Scope and limitations:** This is a historical scenario comparison, not a forecast or mortgage-eligibility calculator. Delivery time is an assumption, the financing check is simplified and construction-period liquidity, upgrades, maintenance and investment returns are not fully modeled. The transaction dataset is incomplete and the cross-city result uses hindsight. See [the detailed review](docs/review_changes_2026-12-16.md).

**Authorship:** Omer Aharonovich. I defined the question and model, cleaned the data in Power Query, wrote most SQL queries and directed the dashboard design. AI agents assisted with public data collection; Claude Code helped implement DAX and the report generator, and ChatGPT/Codex reviewed the analysis. I made the analytical decisions.
