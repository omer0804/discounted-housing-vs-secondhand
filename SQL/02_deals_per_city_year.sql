-- checking which cities had more than 30 deals for each year between 2016-2024
with deals_per_city_year as(select city_name ,year,count(*) as number_of_deals
from secondhand_deals_clean
group by city_name, year
having count(*)>=30
order by city_name, year)
select city_name, count(year) as years_with_morethan30_deals 
from deals_per_city_year
group by city_name
having count(year)>= 9 

