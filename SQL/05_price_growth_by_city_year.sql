-- 05_price_growth_by_city_year.sql
-- Yearly price growth by city, from second-hand deals in buildings aged 2 to 15 years.
-- One row per city and year: number of deals, median price per sqm,
-- the previous year's median, and the % change between them.
-- at_least_30_deals marks cells with enough deals (threshold: 30).
-- The first year of each city has no previous year, so its change is NULL.
-- The change is kept unrounded because the model compounds it over several years.
CREATE VIEW price_growth_by_city_year as
with hetzion_table_with_prev_year as (
    with hetzion_table as (
        select city_name,
               year,
               count(*) as deals,
               percentile_cont(0.5) within group (order by price_per_sqm) as hetzion_price_sqm
        from secondhand_deals_clean
        group by city_name, year
        
    )
    select city_name,
           year,
           deals,
           hetzion_price_sqm,
           lag(hetzion_price_sqm, 1)
               over (partition by city_name order by year) as prev_year_hetzion
    from hetzion_table
    
)
select city_name,
       year,
       deals,
       hetzion_price_sqm,
       prev_year_hetzion,
       ((hetzion_price_sqm / prev_year_hetzion) - 1) * 100 as hetzion_change_percentage,
	   case
	   		when deals >= 30 then TRUE
			   else FALSE
	   end as more_than_30_deals
from hetzion_table_with_prev_year
order by city_name, year