# Canada Retail Sales Analysis (2017-2025)

## Question
How has Canadian retail spending grown since 2017, which provinces and store types drive it, and how fast is online (e-commerce) retail growing?

## Data
Statistics Canada, Table 20-10-0056-01, Monthly retail trade sales by province and territory and industry. Values are in thousands of dollars. I used unadjusted data, kept 2017-2025 for annual comparisons and excluded 2026 because it is a partial year.

## Tools
- Python (pandas): cleaning, adding geography and industry-level columns to avoid double counting
- SQL (SQLite): six analysis queries using window functions and CTEs
- Excel: pivot tables, growth formulas, charts
- Power BI: three-chart dashboard

## Method
1. clean.py loads the raw file, keeps unadjusted rows, tags each row as Canada, Province or City and as Total, Category or Detail industry level, and writes retail_clean.csv and a SQLite database.
2. queries.sql answers six questions. Results are saved in sql_results.
3. Excel pivots reproduce the national and provincial totals, and they match the SQL results.
4. The Power BI dashboard shows annual sales, sales by province and e-commerce sales.

Double-counting traps handled: seasonally adjusted vs unadjusted rows, e-commerce vs total sales in the same column, and overlapping Canada/province/city/industry rows.

## Findings
- Canadian retail sales grew from about $612B in 2017 to about $844B in 2025, roughly 4% a year.
- Sales fell 0.9% in 2020, then jumped 11.9% in 2021.
- Ontario ($320B) and Quebec ($187B) together make up about 60% of 2025 sales.
- E-commerce rose from about 2.6% of retail sales in 2017 to about 7.0% in 2025.
- General merchandise retailers grew fastest between 2019 and 2025, at about +62%.

## Dashboard
<img width="1112" height="626" alt="Dashboard" src="https://github.com/user-attachments/assets/a6db2484-b880-4665-b39d-cab9a321f05d" />

## Next steps
Add inflation adjustment, compare against population growth, and test seasonality by province.

## Files
clean.py, queries.sql, sql_results/, retail_analysis.xlsx, dashboard.png
