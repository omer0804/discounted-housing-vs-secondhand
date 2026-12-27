Create view annual_rates as(
select year, AVG(rate_pct) as average_rate
from mortgage_rates
where track = 'unindexed_all'
group by year
)