-- 09_project_purchase_price.sql
-- Purchase price per sqm on the lottery date, for each project in the analysis (view from 08).
-- purchase price per sqm = site price * 1.17 (VAT) * (index in lottery month / index in base month)
--   site price: price per sqm on the lottery site, before VAT and before indexation
--   index: CBS construction input index for residential building (series 200010)
-- VAT is 17% for the whole period (1.10.2015 to the end of 2024), so it is a constant here.
-- Indexation runs only to the lottery date; payments during construction are indexed further (caveat).
-- Not computed here, because they depend on dashboard inputs:
--   market value (purchase price / (1 - discount %)) and the grant per sqm (grant_nis / apartment size).
-- Projects without a site price are left out.

CREATE VIEW project_purchase_price AS
SELECT p.project_id,
       p.city,
       p.lottery_date,
       p.lottery_year,
       p.units_lottery,
       p.price_per_sqm_site,
       p.price_base_date,
       p.price_base_date_imputed,
       base_ix.index_value                                    AS index_at_base,
       lottery_ix.index_value                                 AS index_at_lottery,
       lottery_ix.index_value / base_ix.index_value           AS indexation_factor,
       p.price_per_sqm_site * 1.17
           * lottery_ix.index_value / base_ix.index_value     AS purchase_price_per_sqm,
       p.grant_nis
FROM discounted_projects_clean p
JOIN projects_in_analysis a
  ON a.project_id = p.project_id
JOIN construction_input_index base_ix
  ON base_ix.year  = EXTRACT(YEAR  FROM p.price_base_date)
 AND base_ix.month = EXTRACT(MONTH FROM p.price_base_date)
JOIN construction_input_index lottery_ix
  ON lottery_ix.year  = EXTRACT(YEAR  FROM p.lottery_date)
 AND lottery_ix.month = EXTRACT(MONTH FROM p.lottery_date)
WHERE p.price_per_sqm_site IS NOT NULL;
