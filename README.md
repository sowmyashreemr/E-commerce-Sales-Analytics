# E-commerce Sales Analytics (SQL, Python, Excel, Power BI)

End-to-end analysis of 99,000+ Brazilian e-commerce orders to find what drives sales and why customers leave bad reviews.

## Dataset
Olist Brazilian E-Commerce dataset (Kaggle): https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce
The raw data is not included in this repo. Download it from the link above.

## Tools
SQL (SQLite), Python (pandas, matplotlib), Excel (PivotTables), Power BI (cards, charts)

## Key insights
1. Delivered orders: 96,478, with total product sales of about R$12.35M.
2. Monthly sales grew strongly through 2017 and flattened in 2018.
3. Top categories: health_beauty, watches_gifts, bed_bath_table.
4. Late deliveries (about 8% of orders) get an average review of 2.57 stars, against 4.29 for on-time orders.
5. Only 3.12% of customers order again, so retention is a big opportunity.
6. Sao Paulo (SP) has the most customers (40,302). Credit card is the main payment method (73.9%).

## What I did
- Wrote 10 SQL queries (joins, CTEs, window functions) in queries.sql
- Cleaned and explored the data in Python (analytics.ipynb)
- Built PivotTables and charts in Excel
- Built a Power BI dashboard with 4 KPI cards and 2 charts

## Dashboard
![Dashboard](screenshots/dashboard.png)

## How to run
1. Download the dataset and put the CSV files in this folder
2. pip install pandas matplotlib
3. python load_data.py
4. Open analytics.ipynb and click Run All

## Next steps
- Add an AI assistant that answers questions about the data in plain English
- Study why repeat purchase is so low