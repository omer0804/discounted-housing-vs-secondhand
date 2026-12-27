-- 06_create_helper_tables.sql
-- Helper tables loaded as-is from data/raw (collected 14.12.2026).
-- VAT is not loaded: it was 17% for the whole analysis period (2016-2024).

-- CBS construction input index for residential building (series 200010), monthly, base July 2011 = 100
CREATE TABLE construction_input_index (
    year         int,
    month        int,
    index_value  numeric,
    base_period  text,
    source_url   text,
    collected_at date
);

-- Bank of Israel average interest on new mortgages, monthly, by track
-- (tracks ending in _DERIVED were computed by the collecting agent, not published)
CREATE TABLE mortgage_rates (
    year         int,
    month        int,
    track        text,
    rate_pct     numeric,
    source_url   text,
    collected_at date
);

-- Purchase tax brackets for a single apartment, by validity period
-- (bracket_to_nis is NULL in the top bracket: no upper limit)
CREATE TABLE purchase_tax_brackets (
    valid_from       date,
    valid_to         date,
    bracket_from_nis numeric,
    bracket_to_nis   numeric,
    rate_pct         numeric,
    buyer_type       text,
    source_url       text,
    collected_at     date
);
