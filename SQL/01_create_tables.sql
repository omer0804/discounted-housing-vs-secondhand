CREATE TABLE secondhand_deals_clean (
    keyvalue       bigint PRIMARY KEY,
    city_name      text,
    year           int,
    price_per_sqm  numeric,
    buildingyear   int,
    area_sqm       numeric,
    price          bigint
);
CREATE TABLE discounted_projects_clean (
    project_id              int PRIMARY KEY,
    program                 text,
    source_track            text,
    city                    text,
    project_name            text,
    developer               text,
    lottery_date            date,
    lottery_year            int,
    price_per_sqm_site      numeric,
    price_before_discount   numeric,
    price_base_date         date,
    price_base_date_imputed int,
    units_lottery           int,
    units_project_total     int,
    land_delivery_date      date,
    permit_status           text,
    rmi_tender              text,
    neighborhood            text,
    source_url              text,
    grant_nis               int
);