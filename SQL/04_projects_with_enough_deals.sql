-- 04_projects_with_enough_deals.sql
-- Which mechir_lamishtaken projects have enough second-hand deals to measure price growth?
-- Rule: the project's city needs at least 30 deals in EVERY year from the lottery year to 2024.
-- (Years before the lottery are not used for that project, so they are not required.)
-- 2024 is the last year in the deals file; delivery dates are unknown, so we require all years up to it.

WITH deals_per_city_year AS (
    -- number of deals in each city and year
    SELECT city_name, year, COUNT(*) AS number_of_deals
    FROM secondhand_deals_clean
    GROUP BY city_name, year
),
mls_projects AS (
    -- mechir_lamishtaken projects with a matched city
    SELECT project_id, city, lottery_year, units_lottery
    FROM discounted_projects_clean
    WHERE program = 'mechir_lamishtaken'
      AND city IS NOT NULL
),
project_coverage AS (
    -- for each project: how many years it needs, and in how many of them the city had 30+ deals
    SELECT p.project_id,
           p.city,
           p.lottery_year,
           p.units_lottery,
           2024 - p.lottery_year + 1 AS years_needed,
           COUNT(d.year)             AS years_with_30_deals
    FROM mls_projects p
    LEFT JOIN deals_per_city_year d
           ON d.city_name = p.city
          AND d.year >= p.lottery_year
          AND d.number_of_deals >= 30
    GROUP BY p.project_id, p.city, p.lottery_year, p.units_lottery
)
-- one row per city: all its projects and lottery units, and how many of them pass the rule
SELECT city,
       COUNT(*)                                                             AS projects_total,
       COUNT(*) FILTER (WHERE years_with_30_deals = years_needed)           AS projects_with_enough_deals,
       SUM(units_lottery)                                                   AS units_total,
       SUM(units_lottery) FILTER (WHERE years_with_30_deals = years_needed) AS units_with_enough_deals
FROM project_coverage
GROUP BY city
ORDER BY projects_with_enough_deals DESC, projects_total DESC;
