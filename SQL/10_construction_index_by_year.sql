-- 10_construction_index_by_year.sql
-- Yearly average of the CBS construction input index (series 200010, base July 2011 = 100).
-- Used in Power BI to index each payment to the developer by the year it is paid:
-- payment = price at lottery * index(payment year) / index(lottery year).

CREATE VIEW construction_index_by_year AS
SELECT year,
       AVG(index_value) AS avg_index
FROM construction_input_index
GROUP BY year;
