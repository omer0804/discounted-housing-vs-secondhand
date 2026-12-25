# Discounted housing vs. second-hand apartments in Israel

**What is a housing lottery win actually worth?**

Winning a discounted apartment can look like a gain of hundreds of thousands of shekels. But the winner continues paying rent while waiting for construction. A buyer who purchases a second-hand apartment on lottery day pays full market price, but can live in it and reduce their mortgage balance during the same period.

I wanted to look beyond the discount itself: **which path would leave a household with more net worth on the delivery date, and when would waiting stop paying off?**

The retrospective analysis covers 425 projects in 29 cities and 62,533 cleaned second-hand transactions from 2016–2024.

[עברית](README.he.md) · [Power BI report](dashboard/discount_vs_secondhand.pbix) · [SQL queries](SQL/)

## 1. Making the comparison fair

I compared two alternatives for the same household, with identical starting equity and monthly housing budgets:

1. Buy the discounted apartment after winning the lottery, while renting during construction.
2. Give up the lottery win and buy a second-hand apartment immediately. To approximate the condition of a new apartment, I restricted the reference transactions to relatively recent buildings, aged 2–15 years at the time of sale.

Both paths are evaluated on the same date: the modeled delivery of the discounted apartment.

```
Net worth = apartment value − remaining mortgage + remaining cash
```

Mortgage principal repayment reduces debt, so it is not a lost cost in the way that rent or interest is. The model accounts for staged construction payments, indexation, mortgage payments, rent, purchase tax and grants.

## 2. Can the data answer the question?

I began by exploring the public real-estate transaction dataset, containing roughly 1.07 million records. Several quality issues stood out:

- About 196,000 records had a construction year of 1970, with far fewer in adjacent years. This pattern suggested that some construction years had been recorded approximately.
- The rooms field was empty. The misleadingly named `dealnature` field actually represented floor area, so I used price per square meter.
- 11.6% of rows were duplicates, and there were extreme reported prices in the billions of shekels.

Even recent annual transaction volumes seemed lower than I expected. Comparing them with published national sales totals showed that the file was incomplete (approximately 40–70% coverage of residential transactions before filtering, in the project's coverage check). I decided to use it to estimate price changes, rather than directly assigning a market value to a discounted apartment from the city median. Coverage also limits the growth estimates.

I cleaned the data in **Power Query** and used **PostgreSQL** to calculate annual median price per square meter and growth by city, with CTEs, joins and window functions. I required at least 30 transactions in buildings aged 2–15 years in every year from a project's lottery to 2024 to avoid relying on thin samples.

**Project funnel:** 1,399 cleaned projects → 725 eligible program projects with matched cities → 433 meeting the coverage rule → 425 with usable indexed prices.

[Data profile](docs/nadlan_data_profile.docx) · [SQL layer and reproduction](SQL/README.md)

## 3. Challenging the discount assumption

The discount is one of the model's most important inputs. Rather than simply using the 21% reference estimate or comparing lottery prices with the entire city, I wanted to investigate sales on the actual tender parcels.

I matched Israel Land Authority tender parcels with transaction data. Of 1,848 usable matched transactions, 18 tender-year comparisons had enough observations to estimate the difference between two price groups. Their median estimated discount was approximately 29%.

However, the same price thresholds were used to classify presumed lottery buyers and market buyers. Sensitivity testing shifted the estimate to approximately 23–38%. **29% is a scenario assumption, not an observed discount for every project.** The dashboard permits changing it to test the effect on outcomes.

[Discount estimation and threshold sensitivity](docs/true_discount_check_2026-12-15.md)

## 4. What the results revealed

The paper gain from a discounted apartment does not necessarily reflect its advantage over buying second-hand.

To illustrate, I compared two scenarios for the 2017 Ashkelon lotteries. Both use ₪400,000 in starting equity, a ₪9,000 monthly housing budget, a 100 m² apartment, an estimated 29% discount and 2% annual rent growth. The only input that changes between the scenarios is starting rent.

**Scenario 1: ₪4,500 starting monthly rent**

![Ashkelon, 2017 lotteries: ₪4,500 rent](docs/images/ashkelon_rent_4500.webp)

After four years of waiting, the paper gain is about ₪401,000. Compared with buying second-hand on the lottery date, however, the modeled net-worth advantage is about ₪216,000 (₪993,343 versus ₪777,641). The waterfall chart shows what contributes to the difference.

**Scenario 2: ₪6,500 starting monthly rent**

![Ashkelon, 2017 lotteries: ₪6,500 rent](docs/images/ashkelon_rent_6500.webp)

The paper gain remains unchanged, but the net-worth advantage falls to about ₪117,000. A ₪2,000 increase in starting monthly rent reduces the advantage by about ₪99,000 after four years.

The chart on the left also illustrates the effect of waiting time. After six years, at ₪4,500 starting rent, the discounted apartment still leads by about ₪114,000. At ₪6,500, the comparison reverses: buying second-hand would have left about ₪38,000 more in net worth.

[Additional city comparison](docs/images/01_cities.png)

## 5. Why compare only within the same city?

I wanted to test another alternative. I remembered reports about cities such as Harish, where housing price trends differed from other cities and lotteries had been held. What if the winner bought an existing apartment somewhere else instead?

In the same-city model, the assumed future value of both apartments is identical and cancels out of the difference. I extended the analysis to compare other cities within a chosen radius of the household's home city.

For a 2017 Rishon LeZion lottery and a five-year wait, waiting wins by about ₪81,000 against second-hand in the same city in the example scenario. But buying second-hand in Herzliya on lottery day would have left about ₪289,000 more than the discounted apartment, given historical prices.

![Cross-city comparisons in the Power BI dashboard](docs/images/04_cross_city.png)

*Starting equity ₪650,000, monthly budget ₪9,000, rent ₪6,500, radius 75 km and other default assumptions. This is a hindsight comparison, not a forecast or recommendation.*

## 6. Validation, limitations and the dashboard

I designed an interactive **Power BI** dashboard to let users vary equity, rent, budget, discount and waiting time and see what drives the result. Regression checks against 373 saved city-year-wait combinations confirmed that later corrections preserved the model outputs. Sensitivity scenarios and individual profiles were also examined. These checks establish computational consistency, not the validity of the assumptions.

I kept the model focused on the historical comparison rather than mortgage eligibility. Financing is simplified. The model accounts for both rent and mortgage payments but does not require their sum to stay within the housing budget each year. In both four-year Ashkelon scenarios shown above, the modeled annual housing expenses stay within budget. With a six-year wait and ₪6,500 starting rent, housing expenses in the final year exceed the monthly budget by about ₪600 even though accumulated savings from earlier years remain positive. Upgrade costs, maintenance and returns on savings are not fully modeled. Delivery timing is a scenario input, the two same-city apartments are assumed to have the same market value, and cross-city comparisons use hindsight.

**My contribution:** I defined the question and metric, performed the Power Query cleaning, wrote the vast majority of the SQL queries, and made the analytical and dashboard design decisions. AI agents assisted with public data collection, Claude Code helped implement DAX and the report, and ChatGPT and Codex helped review and check the analysis.

### Explore or reproduce

- [Power BI report (.pbix)](dashboard/discount_vs_secondhand.pbix) and [version-controlled report and semantic model (.pbip)](dashboard/discount_vs_secondhand.pbip)
- [Clean data](data/clean/) and [PostgreSQL setup and query instructions](SQL/README.md)
- [Model specification](docs/model_spec.md), [scenario findings](docs/scenario_findings_2026-12-15.md) and [regression checks](tests/README.md)
- [Detailed review and limitations](docs/review_changes_2026-12-16.md) · [Original detailed write-up](docs/archive/readme_en_2026-12-24.md)

Raw transaction files are not bundled; they are required to reproduce the original cleaning and the parcel-level discount analysis.

**Data sources:** [Government real-estate transactions](https://www.odata.org.il/dataset/nadlan), [Ministry of Housing lottery site](https://www.dira.moch.gov.il/), [Israel Land Authority tenders](https://apps.land.gov.il/MichrazimSite/), [Central Bureau of Statistics](https://www.cbs.gov.il/), [Bank of Israel](https://www.boi.org.il/) and [Israel Tax Authority](https://www.gov.il/he/departments/israel_tax_authority/govil-landing-page).
