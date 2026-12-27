-- adding the number of projects and lottery units in each city above 30 deals
with deals_per_city_year as(select city_name ,year,count(*) as number_of_deals
from secondhand_deals_clean
group by city_name, year
having count(*)>=30
order by city_name, year) , discount_cities_projects_counts as(
select City, count(*) as projects, sum(units_lottery) as units
from discounted_projects_clean
where program = 'mechir_lamishtaken'
group by City
)
select city_name, count(year) as years_with_morethan30_deals , projects, units
from deals_per_city_year
join discount_cities_projects_counts as discount_projects
ON discount_projects.City = deals_per_city_year.city_name
group by city_name, projects, units
having count(year)>= 9 ;