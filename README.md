# Won a discounted apartment: wait for it, or buy second-hand now?

*[עברית](README.he.md) (full write-up, with more detail on every decision)*

A self-contained data analysis project, built in two days for my Junior Data Analyst portfolio. It shows how I take a question from people's lives to a model, the data behind it, and an interactive dashboard.

**Tools:** Power Query · PostgreSQL · Power BI (DAX, PBIP) · PowerShell · Claude Code

## The question

Israel's *Mechir LaMishtaken* ("price for the resident") program sells new apartments to first-time buyers by lottery, below market price. The catch is that the apartment has not been built yet. The winner waits several years for the keys and keeps paying rent in the meantime.

The alternative is to give up the win and buy a second-hand apartment today, at full market price.

**Which one leaves the buyer better off, and for how many years of waiting does the discount still pay?** I compare both paths by **net worth on the delivery day**: the apartment's value, minus the remaining mortgage, plus the cash left over (equity not spent on the purchase, and savings from the monthly housing budget). Both paths start with the same equity and the same budget, so the gap between them comes down to the apartment's value and the money that is gone for good: rent, interest and purchase tax. Repaying mortgage principal is not a cost, because it reduces the debt by the same amount.

**Scope:** 425 real lottery projects in 29 cities, mostly from 2016–2020 lotteries. Price growth is measured from 62,533 second-hand deals up to 2024. This is a retrospective analysis of what would have paid off, not a forecast.

![City comparison page](docs/images/01_cities.png)

*City comparison page (the dashboard is in Hebrew). 2017 lotteries, 4 years of waiting, default profile. Each bar is a city: net worth on delivery day with the discounted apartment minus second-hand bought on lottery day. Green means waiting paid off, orange means second-hand did. At 4 years waiting paid off in all 13 comparable cities, by 63K NIS (Afula) to 267K NIS (Modi'in). Cities with no bar lack a comparison: one path fails the financing check, or there is not enough data. Inputs are on the right.*

## Key findings

*Default profile: 400K NIS equity, a 6,000 NIS monthly housing budget, rent of 4,500 NIS growing 4% a year, a 100 sqm apartment, a 29% discount.*

1. **Waiting time decides, and rent is its price.** With 4 years of waiting, the discounted apartment comes out ahead in all 39 city-year groups where both paths pass the financing check, and after 6 years still in 23 of 25. Higher rent changes this fast: at 6,500 NIS rent it wins in only 12 of 34 groups after 5 years, and in none after 6.
2. **"Which city" can matter more than "whether to wait".** A Rishon LeZion winner (2017, 5 years, high rent) still beats second-hand in Rishon by about 81K NIS. But second-hand in Herzliya, 23 km away, would have left about 289K NIS more.
3. **The "paper gain" is misleading.** An Ashkelon 2017 winner sees a gain of about 400K NIS on paper (value on delivery minus what was paid). The real advantage over buying second-hand is about 209K NIS.
4. **With low equity, second-hand doesn't pass the 75% financing limit.** For those buyers, the discounted apartment is the path that passes the model's check, since its price is paid in installments during construction.

**An insight from the model.** Within the same city, both apartments start at the same market value and grow at the same rate. So the value on delivery cancels out of the gap. Fast price growth raises both paths' net worth, but not the advantage of either one. The gap comes from the discount, the grant, purchase tax, rent and interest, and the dashboard's waterfall chart shows that split. Comparing against another city is different: there, each city's growth rate enters the decision.

### Three stories from the dashboard

**Where the gap comes from: Ashkelon, 2017, 4 years of waiting (default profile)**

![One city page, Ashkelon](docs/images/02_city_waterfall.png)

*Net worth on delivery day: 842,601 NIS with the discounted apartment against 633,641 NIS with second-hand, a gap of 208,960 NIS. The waterfall (middle) splits the gap: +330K from the discount, +40K from the periphery grant, −229K of rent paid while waiting, +68K of interest saved. "Value on delivery" is 0, because in the same city both apartments grow at the same rate. On the left, the gap by years of waiting: it shrinks every year, from 347K NIS after 1 year to 209K NIS after 4, but stays positive.*

**When waiting stops paying: Afula, 2017, 6 years of waiting (default profile)**

![One city page, Afula](docs/images/03_flip.png)

*The same page for Afula. Waiting pays off up to 4 years (+63K), is about even at 5, and at 6 years second-hand comes out ahead by 57,739 NIS. Six years of rent (−358K) outweigh the discount. Construction delays are exactly the risk this shows.*

**Maybe buy somewhere else: won in Rishon LeZion, 2017**

![Second-hand in another city page](docs/images/04_cross_city.png)

*Profile: 650K NIS equity, a 9,000 NIS monthly budget, rent of 6,500 NIS, 5 years of waiting, cities up to 75 km away (air distance). The win still beats second-hand in Rishon itself. But in 12 of the 33 cities within reach, second-hand on lottery day would have left more. Herzliya, 23 km away, would have left 289,319 NIS more. In hindsight: past growth picks the winner, and it may not repeat.*

## How I built it

| Step | What I did | A problem I solved |
|---|---|---|
| **EDA** | Profiled the government real-estate deals file: columns, missing values, distributions, outliers | The "rooms" column is empty, and `dealnature` is actually the floor area, so I compared prices per sqm |
| **Power Query** | Cleaned 62,533 second-hand deals and 1,399 lottery projects: deduplication, residential types only, plausible area and price | 11.6% of rows were duplicates, and some deals were recorded at billions of NIS |
| **PostgreSQL** | Views for yearly price growth by city, mortgage rates, the projects in scope and the indexed purchase price | Requiring 30 deals in *every* year dropped cities missing one year before their lotteries. Checking only from the lottery year on brought back 4 cities and 20 projects |
| **Power BI** | A DAX model that simulates both paths year by year, and 4 report pages generated by a script (PBIP) | The model suggested that a Nahariya winner buy in Eilat, so I added a maximum distance from where the user lives |

**Data funnel:** 1,399 clean projects → 725 *Mechir LaMishtaken* projects with a matched city → 433 in cities with at least 30 qualifying deals in every year from the lottery to 2024 → 425 in 29 cities with a price on the lottery site (403 of them from 2016–2020).

## Method in brief

- **Contract price:** the lottery-site price per sqm, plus 17% VAT, indexed to the construction input index up to the lottery date.
- **Market value:** contract price / (1 − discount). The periphery grant (40K or 60K NIS in some towns) is not part of this calculation. It reduces the winner's first payment, so it enters net worth directly. Both apartments then grow at the city's median second-hand price growth (buildings 2–15 years old).
- **Construction payments:** 27% at signing, 63% in equal yearly payments, 10% on delivery. They come from equity first, then from the mortgage.
- **Mortgage:** the Bank of Israel average unindexed rate for each year, over 30 years. The financing check is a 75% limit and a monthly payment within the budget.
- **Same budget for both paths:** whatever is not spent on housing is saved.

**The discount.** The Knesset Research Center cites 21% on average. I matched 1,848 deals on the program's own parcels, using Israel Land Authority tender data, and compared winners' prices with free-market sales in the same buildings and year: about 29%. Because the split into winners and market buyers uses price itself, and there are only 18 comparisons, this is a research estimate. Other thresholds move it, mostly upward. The dashboard also offers 21% and a custom discount from 10% to 50%. The check is reproducible: [analysis/true_discount_check.ps1](analysis/true_discount_check.ps1).

## Limitations, and which way they push

- **Waiting time is a user input**, because there is no public source for delivery dates. Construction delays add rent and shrink the discounted apartment's advantage.
- **No cash-flow check during construction.** When rent plus mortgage payments exceed the budget, savings go negative at no financing cost, which flatters the discounted path for tight budgets. No grace period is modelled either; one would push the other way.
- **The financing check is an approximation.** Real lending also involves appraisal, minimum equity and payment-to-income tests.
- **Costs that are not included:** upgrades, maintenance, insurance, fees, and return on savings. Program apartments come with a basic finish, so upgrades reduce their edge.
- **Data coverage:** the deals file covers about 40%–70% of transactions. The 30-deal threshold leaves out many periphery towns. Discounted projects are often on the city edge and may appreciate differently.
- **Hindsight:** in the cross-city comparison, the winning city is picked using past prices, and its edge may not repeat.

Full list with explanations: [docs/review_changes_2026-12-16.md](docs/review_changes_2026-12-16.md).

## Working with AI

- **What I did:** I set the question, the metric, the analytic decisions and the scope. I did the cleaning in Power Query and wrote most of the SQL.
- **What Claude Code did:** collected public data with agents, wrote the DAX measures and the report generator, and ran checks.
- **What ChatGPT and Codex did:** an independent review. They opened issues on the repo, re-derived numbers and challenged assumptions.

**Recommendations I rejected or changed:**
- **Mortgage track:** Claude suggested the fixed unindexed track. I chose the official average of all unindexed mortgages, because few borrowers took the fixed track in those years.
- **Coverage of the deals file:** the plan assumed the file has every deal. I questioned it, and it turned out to cover only about 40%–70%, so it is used only for price growth.
- **Cross-city comparison:** this was my idea, and it led to the project's most interesting finding.
- **Model scope:** after the review, an extended model was built, with a cash-flow check, detailed Bank of Israel financing rules and rate sensitivity. I kept the simpler model. The extensions turned it into a mortgage-eligibility check, which is not my question, and added assumptions that public sources can't support. They are documented as limitations instead.

## Repository

```
data/raw      raw data as collected (the ~200 MB deals files are not included)
data/clean    cleaned tables
SQL           10 queries; run order and loading in SQL/README.md
analysis      reproducible discount check
dashboard     Power BI report (PBIP); dashboard/build_report.ps1 regenerates the pages
docs          model spec, discount check, profiles, scenarios, review notes
tests         baseline results for regression checks
```

**Sources:** [real-estate deals database](https://www.odata.org.il/dataset/nadlan) (Tax Authority deal reports, on odata.org.il), [Ministry of Housing lottery site](https://www.dira.moch.gov.il/), [Israel Land Authority tenders](https://apps.land.gov.il/MichrazimSite/), [Central Bureau of Statistics](https://www.cbs.gov.il/) (construction input index, localities file), [Bank of Israel](https://www.boi.org.il/) (mortgage rates) and the [Israel Tax Authority](https://www.gov.il/he/departments/israel_tax_authority/govil-landing-page) (purchase tax). The raw deals files (~200 MB) are not included in the repository.
