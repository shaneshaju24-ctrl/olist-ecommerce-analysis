# olist-ecommerce-analysis
Python + MySQL + Power BI analysis of the Olist Brazilian e-commerce dataset


# Olist E-Commerce Analysis

Python + MySQL + Power BI analysis of the Olist Brazilian e-commerce dataset.

## Dataset
[Brazilian E-Commerce Public Dataset by Olist (Kaggle)](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)
Download the CSV files and place them in a `data/` folder next to `load_data.py`.

## Project Files
| File | Purpose |
|------|---------|
| `load_data.py` | Connects Python to MySQL, cleans the data with pandas and loads 7 tables into `olist_db` |
| `olist.sql` | SQL queries and the `vw_sales_summary` view |
| `olist_dashboard.pbix` | Power BI dashboard built on the MySQL data |
| `Olist_Brazilian_Ecommerce.pptx` | Presentation of the dataset |

## Data Cleaning (pandas)
- Converted date columns to datetime
- Calculated `delivery_days` and an `is_late` flag
- Filled missing product categories as "unknown"
- Removed duplicate reviews

## Tools
Python, pandas, SQLAlchemy, MySQL, Power BI

## How to Run
1. `pip install pandas sqlalchemy mysql-connector-python`
2. Create the database: `CREATE DATABASE olist_db;`
3. Put your MySQL password in `load_data.py`
4. Run: `python load_data.py`
5. Open `olist_dashboard.pbix` in Power BI Desktop

## Author
Shane Shaju
