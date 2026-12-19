-- Project 1: Canadian retail sales. Sales are in thousands of dollars,
-- so dividing by 1,000,000 gives billions.
sqlite3 -header -column project1-retail/retail.db < project1-retail/queries.sql

-- Q1: Canada total retail sales by full year
SELECT year, ROUND(SUM(sales_thousands) / 1000000.0, 1) AS total_billion
FROM sales
WHERE geo = 'Canada' AND industry_level = 'Total' AND measure = 'Total retail sales'
GROUP BY year
HAVING COUNT(*) = 12
ORDER BY year;

-- Q2: sales by province over the last 12 months
SELECT geo, ROUND(SUM(sales_thousands) / 1000000.0, 1) AS sales_12m_billion
FROM sales
WHERE geo_level = 'Province' AND industry_level = 'Total' AND measure = 'Total retail sales'
  AND month > (SELECT date(MAX(month), '-12 months') FROM sales)
GROUP BY geo
ORDER BY sales_12m_billion DESC;

-- Q3: which calendar month is strongest, average of 2021 to 2025
SELECT month_num, ROUND(AVG(sales_thousands) / 1000000.0, 2) AS avg_billion
FROM sales
WHERE geo = 'Canada' AND industry_level = 'Total' AND measure = 'Total retail sales'
  AND year BETWEEN 2021 AND 2025
GROUP BY month_num
ORDER BY month_num;

-- Q4: year-over-year growth (window function)
WITH yearly AS (
  SELECT year, SUM(sales_thousands) AS total
  FROM sales
  WHERE geo = 'Canada' AND industry_level = 'Total' AND measure = 'Total retail sales'
    AND year < 2026
  GROUP BY year
)
SELECT year, ROUND(total / 1000000.0, 1) AS total_billion,
       ROUND(100.0 * (total - LAG(total) OVER (ORDER BY year)) / LAG(total) OVER (ORDER BY year), 1) AS growth_pct
FROM yearly
ORDER BY year;

-- Q5: e-commerce share of total retail sales
SELECT year,
       ROUND(100.0 * SUM(CASE WHEN measure = 'Retail e-commerce sales' THEN sales_thousands END)
                   / SUM(CASE WHEN measure = 'Total retail sales' THEN sales_thousands END), 1) AS ecommerce_share_pct
FROM sales
WHERE geo = 'Canada' AND industry_level = 'Total'
GROUP BY year
ORDER BY year;

-- Q6: which retail categories grew fastest, 2019 to 2025 (CTEs and a join)
WITH a AS (
  SELECT industry, SUM(sales_thousands) AS s2019 FROM sales
  WHERE geo = 'Canada' AND industry_level = 'Category' AND measure = 'Total retail sales' AND year = 2019
  GROUP BY industry),
b AS (
  SELECT industry, SUM(sales_thousands) AS s2025 FROM sales
  WHERE geo = 'Canada' AND industry_level = 'Category' AND measure = 'Total retail sales' AND year = 2025
  GROUP BY industry)
SELECT a.industry, ROUND(a.s2019 / 1000000.0, 1) AS billion_2019, ROUND(b.s2025 / 1000000.0, 1) AS billion_2025,
       ROUND(100.0 * (b.s2025 - a.s2019) / a.s2019, 1) AS growth_pct
FROM a JOIN b ON a.industry = b.industry
ORDER BY growth_pct DESC;
