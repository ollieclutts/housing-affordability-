-- Housing affordability analysis: England and Wales, 1997-2025
-- Source: ONS house price to workplace-based earnings ratio (tables 1a, 1b, 1c)
-- Database: SQLite (run in Navicat)
--
-- The three tables below were created by importing the cleaned CSVs:
--   median_price     (Code, Name, year, median_price)
--   median_earnings  (Code, Name, year, median_earnings)
--   ratio            (Code, Name, year, ratio)
-- Each has 290 rows: 10 areas (9 English regions + Wales) x 29 years.


-- 1. Check row counts (each should return 290)
SELECT COUNT(*) FROM median_price;
SELECT COUNT(*) FROM median_earnings;
SELECT COUNT(*) FROM ratio;


-- 2. Check the three tables join on region code and year (should return 290)
SELECT COUNT(*)
FROM median_price p
JOIN median_earnings e
  ON p.Code = e.Code AND p.year = e.year
JOIN ratio r
  ON p.Code = r.Code AND p.year = r.year;


-- 3. Validate: recalculate the ratio and compare with the ONS ratio.
--    The largest differences are listed first; all were 0.
SELECT
  p.Name,
  p.year,
  p.median_price,
  e.median_earnings,
  ROUND(p.median_price / e.median_earnings, 2) AS my_ratio,
  r.ratio AS ons_ratio,
  ROUND(p.median_price / e.median_earnings, 2) - r.ratio AS difference
FROM median_price p
JOIN median_earnings e
  ON p.Code = e.Code AND p.year = e.year
JOIN ratio r
  ON p.Code = r.Code AND p.year = r.year
ORDER BY ABS(difference) DESC
LIMIT 10;


-- 4. Create a view combining price, earnings and the calculated ratio
CREATE VIEW affordability AS
SELECT
  p.Code,
  p.Name AS region,
  p.year,
  p.median_price,
  e.median_earnings,
  ROUND(p.median_price / e.median_earnings, 2) AS price_to_earnings
FROM median_price p
JOIN median_earnings e
  ON p.Code = e.Code AND p.year = e.year;


-- 5. Check the view: 2025 ratio by region (London highest, North East lowest)
SELECT * FROM affordability
WHERE year = 2025
ORDER BY price_to_earnings DESC;


-- 6. Change in ratio, price and earnings between 2015 and 2025.
--    A positive ratio_change means a region became less affordable.
--    Multiplying by 1.0 forces decimal division, because SQLite divides
--    two integers as whole numbers.
SELECT
  a15.region,
  a15.price_to_earnings AS ratio_2015,
  a25.price_to_earnings AS ratio_2025,
  ROUND(a25.price_to_earnings - a15.price_to_earnings, 2) AS ratio_change,
  ROUND((a25.median_price * 1.0 / a15.median_price - 1) * 100, 1) AS price_growth_pct,
  ROUND((a25.median_earnings * 1.0 / a15.median_earnings - 1) * 100, 1) AS earnings_growth_pct
FROM affordability a15
JOIN affordability a25
  ON a15.Code = a25.Code
WHERE a15.year = 2015
  AND a25.year = 2025
ORDER BY ratio_change DESC;


-- 7. Ratio at key years, one column per year
SELECT
  region,
  MAX(CASE WHEN year = 2015 THEN price_to_earnings END) AS y2015,
  MAX(CASE WHEN year = 2019 THEN price_to_earnings END) AS y2019,
  MAX(CASE WHEN year = 2021 THEN price_to_earnings END) AS y2021,
  MAX(CASE WHEN year = 2023 THEN price_to_earnings END) AS y2023,
  MAX(CASE WHEN year = 2025 THEN price_to_earnings END) AS y2025
FROM affordability
WHERE year IN (2015, 2019, 2021, 2023, 2025)
GROUP BY region
ORDER BY y2025 DESC;


-- 8. Regions whose ratio fell between 2015 and 2025 (became more affordable)
SELECT
  a15.region,
  ROUND(a25.price_to_earnings - a15.price_to_earnings, 2) AS ratio_change
FROM affordability a15
JOIN affordability a25
  ON a15.Code = a25.Code
WHERE a15.year = 2015
  AND a25.year = 2025
  AND a25.price_to_earnings < a15.price_to_earnings;


-- 9. Peak year for each region
SELECT
  a.region,
  a.year AS peak_year,
  a.price_to_earnings AS peak_ratio
FROM affordability a
WHERE a.price_to_earnings = (
  SELECT MAX(price_to_earnings)
  FROM affordability
  WHERE region = a.region
)
ORDER BY a.year;


-- 10. Wales: five highest ratios (2007 and 2021 are almost level)
SELECT region, year, price_to_earnings
FROM affordability
WHERE region = 'Wales'
ORDER BY price_to_earnings DESC
LIMIT 5;
