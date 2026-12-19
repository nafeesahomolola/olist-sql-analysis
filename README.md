# olist-sql-analysis
# Olist E-commerce Analysis (SQL)

## Business Question
How is a Brazilian online marketplace performing, and what affects customer satisfaction and loyalty?

## Data 
Olist Brazilian E-commerce dataset (Kaggle): 99,441 orders, with customers, products, sellers, payments, and reviews across 9 linked tables.

## Tools
MySQL (Workbench): JOINs, GROUP BY, CASE WHEN, CTEs, window functions (LAG, SUM OVER).

## Data Cleaning 
- Converted date columns from text to DATETIME
- Blank dates set to NULL
- Fixed hidden character in the category-translation file's first column name
- The reviews file had multi-line comments that broke the import(only 279 rows loaded). I removed the unused comment columns     and re-imported 99,224 rows
- Excluded 2016 from the trend(almost no orders) and included only delivered orders

## Key Insights
1. ** Demand is concentrated. ** São Paulo accounts for about 42% of orders, and the top 3 states (SP, RJ, MG) account for about 67%.
2. **Two routes to revenue.** Health & Beauty leads at $1.26M. Watches & Gifts is second 
3. **Fast growth, then a plateau.** Monthly revenue grew about 6x during 2017 and peaked at $988k in November 2017 (likely Black Friday). From early 2018, it stayed at about $826k and $978k a month.
4. **Late delivery hurts satisfaction.** About 8% of delivered orders arrived late. They average a review score of 2.57, against 4.29 for on-time orders.
5. ** Customers rarely return.**97% of customers placed only one order.

## Recommendations
- Prioritise delivery reliability in demand-concentrated areas
- Investigate why late deliveries happen and set better delivery estimates
- Build a retention plan to lift the 3% repeat rate

## Limitations 
- About 600 products were skipped by the import tool
- Only item price is used as Revenue (shipping excluded)
- Data covers one marketplace over a limited time window 

## SQL scripts
See `olist_analysis.sql`.
