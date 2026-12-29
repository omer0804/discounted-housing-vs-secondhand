# Waiting for a discounted apartment or buying a resale home now?

### A comparison based on residential property transactions in Israel

[עברית](README.he.md)

**Power Query · PostgreSQL · Power BI · DAX · Claude Code**

**[Explore the interactive web dashboard](https://omer0804.github.io/discounted-housing-vs-secondhand/demo/)** — no Power BI login required.

## Research question

How long is a below-market price worth waiting for? Winners of Israel’s *Mehir LaMishtaken* housing lottery can spend years paying rent while construction costs rise. Buying a resale apartment immediately gives them a place to live and a stake in the housing market from day one.

I built a financial model and an interactive dashboard to compare two choices available on the lottery date.

- Accept the discounted apartment and wait for handover.
- Buy a resale apartment immediately.

Both households start with the same savings and monthly housing budget. I compare their **net worth on the day the discounted apartment is handed over**.

![Harish, 2018: buying a resale apartment comes out ahead after a five-year wait at ₪6,500 starting monthly rent](docs/images/harish_2018_wait_5_rent_6500.webp)

*Example: in Harish (2018 lottery), the model estimates a ₪25,570 advantage for buying immediately rather than waiting five years while paying ₪6,500 in starting monthly rent. A gap of this size should be interpreted cautiously given the model's assumptions and omitted costs.*

## Project scope

| Measure | Count |
|---|---:|
| Records in the original transaction dataset | 1,072,778 |
| Resale transactions after cleaning and filtering | 62,533 |
| Mehir LaMishtaken projects in the model | 425 |
| Cities | 29 |
| Distinct combinations of city and lottery year | 67 |

## Key findings

I grouped projects by city and lottery year. Each group counts once, regardless of the number of apartments. I then varied the wait, starting rent and location of the resale home.

### Scenario assumptions

| Input | Value |
|---|---:|
| Initial savings | ₪400,000 |
| Monthly housing budget | ₪9,000 |
| Starting monthly rent | ₪4,500 or ₪6,500 |
| Annual rent increase | 2% |
| Apartment size | 100 m² |
| Estimated discount to market value | 29% |
| Wait until handover | 1–6 years |

### 1. Rent and waiting time can reverse the decision

With starting rent of ₪4,500, waiting produced higher net worth in every comparable group for waits of up to five years. At ₪6,500 and a six-year wait, **buying immediately came out ahead in 20 of 22 groups (90.9%)**.

Each row includes only city and lottery-year groups where both options passed the financing check. The gap is net worth at handover for the discounted apartment minus net worth for a resale apartment in the same city.

| Years to handover | Groups passing both checks | Waiting ahead at ₪4,500 rent | Waiting ahead at ₪6,500 rent | Median gap at ₪4,500 rent | Median gap at ₪6,500 rent |
|---:|---:|---:|---:|---:|---:|
| 1 | 33 | 100% | 100% | ₪309,426 | ₪285,426 |
| 2 | 33 | 100% | 100% | ₪267,396 | ₪218,916 |
| 3 | 32 | 100% | 100% | ₪211,835 | ₪138,385 |
| 4 | 31 | 100% | 83.9% | ₪158,319 | ₪59,401 |
| 5 | 28 | 100% | 32.1% | ₪92,208 | −₪32,689 |
| 6 | 22 | 77.3% | 9.1% | ₪41,040 | −₪110,354 |

An extra ₪2,000 in starting monthly rent reduced the advantage of waiting by about ₪151,000 over six years.

**Does the changing sample explain the result?** Fewer groups have enough historical data for long waits. I repeated the comparison using the same 22 groups across all six waiting periods. The pattern held.

**What drives this result?** Both homes follow the same local price trend, but they start from different values. The gap reflects the difference in purchase price, the grant, purchase tax, rent paid while waiting, mortgage interest and the difference in home value at handover. The dashboard’s waterfall chart shows each part.

**Sensitivity to the estimated discount.** I repeated the analysis using a 21% rather than 29% discount, holding the resale price and all other inputs fixed. The sources of both estimates and how they were calculated are described below in [Estimating the discount](#3-estimating-the-discount).

For a four-year wait at ₪4,500 starting rent, the share of comparable groups favouring the discounted apartment fell from 100% to 67.7%. At ₪6,500 rent, it fell from 83.9% to 3.2%. This illustrates how sensitive the results are to the discount estimate.

[Full sensitivity results](tests/results/02_same_city_scenarios_2026-12-27.csv)

### 2. Looking beyond the lottery city can change the outcome

The same-city comparison cannot show what a household gains or loses by entering a different housing market. In a comparison between cities, each city’s price level and price trend directly affect the result.

I expanded the resale search to a 30 km radius around the lottery city, assuming the household already lived there. I used a four-year wait and starting rent of ₪4,500.

In 27 city and lottery-year groups, the household could finance the discounted apartment, a local resale home and at least one resale home outside the city. In **7 of those 27 groups (25.9%)**, a nearby resale option produced higher net worth than the discounted apartment.

| Lottery city | Lottery year | Best alternative | Resale advantage |
|---|---:|---|---:|
| Harish | 2018 | Tzur Yitzhak | ₪126,120 |
| Nahariya | 2019 | Haifa | ₪112,137 |
| Kiryat Gat | 2018 | Beit Shemesh | ₪97,515 |
| Ashkelon | 2017 | Kiryat Malakhi | ₪47,692 |
| Afula | 2017 | Tiberias | ₪34,050 |
| Hadera | 2018 | Tzur Yitzhak | ₪31,218 |
| Nahariya | 2018 | Haifa | ₪413 |

Even a substantial discount to market value does not guarantee a financial advantage. In some cases, differences in price levels and appreciation between cities can offset the discount entirely and leave a household with considerably more net worth from buying a resale apartment in a nearby city.

### 3. Financing limits the available choices

With ₪400,000 in savings, a ₪9,000 monthly housing budget and a four-year wait, buying a local resale apartment did not meet the model's financing criteria in nearly half the city and lottery-year groups (29 of 60).

Financial attractiveness and affordability are different: an option may produce greater net worth but remain out of reach because of savings or mortgage repayment constraints.

## Interactive dashboard

I built an interactive Power BI dashboard to turn the analysis into a decision-support tool. Users can compare both purchase options using their own household profile, explore what drives the gap in net worth, and see how waiting time changes the outcome.

They can also compare resale alternatives in nearby cities within a radius of their choice.

### Ashkelon, 2017 lottery

With a four-year wait and starting rent of ₪4,500, the discounted apartment comes out ahead.

| Option | Net worth at handover |
|---|---:|
| Discounted apartment | ₪993,343 |
| Resale apartment | ₪774,544 |
| Advantage of waiting | **₪218,799** |

![Ashkelon in 2017 with starting rent of ₪4,500 and a four-year wait](docs/images/ashkelon_rent_4500.webp)

### Ashkelon at higher rent

Raising only the starting rent to ₪6,500 leaves the household waiting for the apartment with ₪894,425 after four years. The resale buyer still has ₪774,544. The gap falls to **₪119,880**. By year six, buying immediately wins.

![Ashkelon at ₪6,500 rent with the gap turning negative in year six](docs/images/ashkelon_rent_6500.webp)

### Harish, 2018 lottery

For a four-year wait, increasing starting monthly rent from ₪4,500 to ₪6,500 reduces the advantage of the discounted apartment over a local resale home from about ₪148,000 to ₪49,000.

| Option | ₪4,500 rent | ₪6,500 rent |
|---:|---:|---:|
| Discounted apartment net worth | ₪1,198,229 | ₪1,099,311 |
| Resale apartment net worth | ₪1,050,288 | ₪1,050,288 |
| Advantage of waiting | ₪147,942 | ₪49,023 |

Expanding the search to 30 km identifies four nearby cities with a higher net worth from resale in both rent scenarios.

| Alternative location | Resale advantage at ₪4,500 rent | Resale advantage at ₪6,500 rent |
|---|---:|---:|
| Tzur Yitzhak | ₪126,120 | ₪225,038 |
| Kfar Yona | ₪87,866 | ₪186,785 |
| Pardes Hanna-Karkur | ₪83,448 | ₪182,366 |
| Hadera | ₪16,695 | ₪115,613 |

At the higher rent, buying in Tzur Yitzhak would have left the household with about ₪225,000 more net worth, despite a 29% estimated discount and a four-year wait. Raising the starting rent adds about ₪98,919 to the cost of waiting over four years, holding other inputs fixed.

![Harish in 2018 with four resale alternatives ahead at ₪4,500 starting rent](docs/images/harish_cross_city_rent_4500.webp)

![Harish in 2018 with four resale alternatives ahead at ₪6,500 starting rent](docs/images/harish_cross_city_rent_6500.webp)

## How I built the analysis

### 1. Data collection

I combined Israeli property transactions, lottery and project records, and economic data on mortgage rates, purchase tax and construction costs. AI tools and agents helped locate sources, collect records and fill gaps in project information.

### 2. Cleaning and exploratory analysis

In Power Query, I combined three transaction files, removed duplicates, checked missing values and outliers, and standardized data types. I checked the retained property types and applied limits on price, size, sale year and building age.

- The cleaned data contains apartments in multi-storey buildings, general apartments, garden apartments, rooftop apartments, rooftop penthouses, mini-penthouses and duplexes.
- The price filter allowed ₪2,000 to ₪80,000 per square metre.
- Floor area had to be between 25 and 300 m².
- The analysis starts in 2016 and covers transactions through 2024.
- Buildings had to be 2–15 years old at the sale date.

The lower age limit reduces the number of developer sales. The upper limit reduces price differences attributable to age and condition.

I found an unusual concentration of records dated 1970 and fewer recent sales than expected. Published transaction volumes confirmed gaps in coverage. I therefore used the transaction data for median prices per square metre and their yearly change in each city, not for market volumes, and required at least 30 transactions per city and year to reduce variability in estimates of median prices and price changes caused by small samples.

### 3. Estimating the discount

My starting point was a 21% estimate from a [February 2017 Knesset Research and Information Center study](https://main.knesset.gov.il/activity/info/research/pages/incident.aspx?docid=d73b2638-2cc5-e611-80ca-00155d020699&ver=2). Section 2.1 covers 77 projects from 2015–2016 using June 2015 appraisals. The authors noted that subsequent price increases may have led them to understate the discount. They also deducted the purchase grant, which my model treats separately. The estimates therefore use different definitions.

The initial results showed a smaller benefit than I expected. To investigate, I matched Israel Land Authority tenders to transactions by cadastral block and parcel. After cleaning, 1,848 transactions remained on program sites. Within each tender and transaction year, I compared sales classified as lottery purchases with those classified as open-market sales.

The median estimated discount across 18 comparisons was **about 29%**. The small sample and the use of price itself to classify transactions make this estimate sensitive to the classification rules. Users can choose 21%, 29% or a custom rate in the dashboard. The rate sets the estimated market value of the discounted apartment and does not affect the resale price.

[Discount analysis and sensitivity checks](docs/true_discount_check_2026-12-15.md)

### 4. SQL processing

I used PostgreSQL to join sources, group transactions by city and year, and calculate median prices per square metre and annual price changes. A project was included only if its city had at least 30 transactions in each year from the lottery through 2024.

[SQL queries and setup instructions](SQL/README.md)

### 5. Financial model

**Net worth at handover = home value − outstanding mortgage + remaining cash and accumulated savings**

The discounted path includes indexed developer payments, grants, purchase tax, rent, phased mortgage drawdowns and the home's value at handover. The resale path includes purchase price, purchase tax, mortgage payments and appreciation. The shared housing budget enters both savings calculations and cancels out of their difference, but affects financing feasibility.

**Resale purchase price = median price per square metre in the city of purchase in the lottery year × apartment size**

I tested two pricing methods: the estimated market value of the discounted home and the observed city median. I chose the latter because it is based directly on transactions and better represents the alternative in my research question. The central patterns held under both methods, although some scenario results differed.

[Model specification](docs/model_spec.md) · [Original pricing model results](tests/historical/same_city_scenarios_original_model.csv)

### 6. Dashboard and validation

I implemented the model in Power BI with DAX measures and interactive parameters. A separate source-data calculation matched the grouped checks for 373 reference records. The checks also verify that the resale price is independent of the discount, that waterfall components sum to the net worth gap, and that financing limits are applied.

[Queries, results and reference values](tests/README.md)

## Use of AI

I cleaned the transactions in Power Query and wrote most of the SQL myself. AI tools, including Claude Code, assisted with data collection, model and DAX development, dashboard generation and calculation checks. I defined the research question, made the methodological decisions and interpreted the findings.

## Limitations

- The analysis uses historical prices, including selection of nearby alternatives in hindsight. Waiting periods are scenarios, not actual handover dates.
- Incomplete data and the 30-transaction threshold limit coverage of smaller communities. Groups are equally weighted; reported success rates include only groups passing both financing checks.
- The discounted home's value depends on an estimated discount. The resale price is a city median, not a property-specific valuation; the homes may differ in size, location and specification.
- Financing checks approximate loan limits and repayments, not income, bank approval or the ability to cover rent and mortgage payments simultaneously. Negative savings incur no additional financing cost.
- Upgrades, maintenance, insurance, fees and returns on savings are excluded.

This is a historical scenario comparison, not a forecast or a substitute for an individual financial assessment.

## Conclusion

The initial discount is only part of the decision. Rent, waiting time, financing constraints and prices in nearby markets can erode or even eliminate its advantage.

## Files and sources

- [Cleaned data](data/clean)
- [Source data](data/raw)
- [SQL and setup instructions](SQL)
- [Power BI project](dashboard/discount_vs_secondhand.pbip)
- [Power BI report as a single file](dashboard/discount_vs_secondhand.pbix)
- [PowerShell discount analysis](analysis/true_discount_check.ps1)
- [Reference results](tests)
- [Documentation and methodology](docs)
- [Real estate transactions](https://www.odata.org.il/dataset/nadlan)
- [Ministry of Construction and Housing lotteries](https://www.dira.moch.gov.il/)
- [Israel Land Authority tenders](https://apps.land.gov.il/MichrazimSite/)
- [Central Bureau of Statistics](https://www.cbs.gov.il/)
- [Bank of Israel](https://www.boi.org.il/)
- [Israel Tax Authority](https://www.gov.il/he/departments/israel_tax_authority/govil-landing-page)

The raw property transaction exports are excluded from the repository due to their size.

The Central Bureau of Statistics files in `data/raw` (average rent by locality, retrieved 14 December 2026) are copied and distributed as is under the [CBS open licence](https://www.cbs.gov.il/he/Pages/%D7%A8%D7%99%D7%A9%D7%99%D7%95%D7%9F-%D7%A9%D7%99%D7%9E%D7%95%D7%A9.aspx).
