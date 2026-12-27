-- 08_projects_in_analysis.sql
-- One row per mechir_lamishtaken project that enters the analysis.
-- Same rule as 04: the project's city needs at least 30 second-hand deals
-- in every year from the lottery year to 2024. Expected: 433 projects.

CREATE VIEW projects_in_analysis AS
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
SELECT project_id, city, lottery_year
FROM project_coverage
WHERE years_with_30_deals = years_needed;
