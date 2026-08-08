# E-Commerce Customer Analytics & Machine Learning Churn Pipeline

An end-to-end data engineering, machine learning, and business intelligence solution. This project ingests raw online retail transaction data, cleans and structures it in PostgreSQL, performs RFM customer segmentation via SQL, predicts customer churn risk using a Python Random Forest model, and delivers an executive dashboard in Power BI.

---

## Executive Dashboard Preview

![Dashboard Preview](docs/dashboard_preview.png)

---

## Key Metrics & Business Impact

* Total Revenue Analyzed: $8.91M
* Total Orders Processed: 19,000+ distinct orders across 500k+ transaction records
* Predictive Performance: Random Forest Classifier achieved a 0.7987 ROC-AUC score
* Actionable Churn Targets: Identified 121 High-Risk Customers for targeted retention campaigns

---

## Architecture & End-to-End Workflow

1. PostgreSQL Database: Ingestion & Cleaning (fact_sales_clean)
2. SQL Data Warehouse: RFM Customer Segmentation (dim_customer_rfm)
3. Python ML Pipeline: Random Forest Churn Model (dim_customer_churn_predictions)
4. Power BI Dashboard: Executive KPIs, Trends, & Retention Action Table

### Step 1: Data Ingestion & SQL Cleaning (PostgreSQL)
* Created raw staging schema to ingest transactional data.
* Handled missing customer_id values and removed cancelled orders (invoices starting with 'C').
* Excluded zero/negative unit prices and quantities to preserve financial integrity.
* Built the cleaned relational fact table public.fact_sales_clean.

### Step 2: RFM Customer Segmentation (SQL Engineering)
* Calculated Recency (days since last purchase), Frequency (total distinct orders), and Monetary (total spend) per customer.
* Binned metrics using NTILE(5) window functions to establish R, F, and M scores (1–5).
* Categorized customers into key segments: Champions, Loyal Customers, At-Risk High Value, Promising / Recent, and Lost / Inactive.

### Step 3: Predictive Churn Modeling (Python & Scikit-Learn)
* Connected to PostgreSQL using SQLAlchemy and Pandas.
* Derived behavioral features per customer (recency days, order frequency, total spend, average order value, average units per order).
* Trained a Random Forest Classifier to predict churn probability.
* Saved predictions and risk categories (High Risk, Medium Risk, Low Risk) directly back to PostgreSQL (dim_customer_churn_predictions).

### Step 4: Executive Business Intelligence (Power BI)
* Connected Power BI directly to PostgreSQL using Direct Import.
* Built DAX measures for core KPIs (Total Revenue, Total Orders, High Risk Customers).
* Designed dynamic visuals with interactive cross-filtering:
  - Line Chart: Yearly/Monthly Total Revenue trend.
  - Bar Chart: Customer count breakdown by RFM segment.
  - Table Visual: Live actionable table of High-Risk customers for retention targeting.

---

## Repository Structure

ecommerce-churn-analytics/
├── .gitignore
├── README.md
├── requirements.txt
├── churn_model.py
├── Ecommerce_Analytics_Dashboard.pbix
├── docs/
│   └── dashboard_preview.png
├── sql/
│   ├── 01_schema_setup.sql
│   ├── 02_data_cleaning.sql
│   └── 03_rfm_segmentation.sql
└── data/
    └── sample_data.csv

---

## How to Run Locally

### Prerequisites
* Database: PostgreSQL
* Language: Python 3.9+
* BI Platform: Power BI Desktop (Windows)

### 1. Execute Database Scripts
Run the SQL scripts in order in PostgreSQL:
* sql/01_schema_setup.sql — Set up raw staging table
* sql/02_data_cleaning.sql — Clean data and create fact_sales_clean
* sql/03_rfm_segmentation.sql — Compute RFM metrics and customer segments

### 2. Run the Machine Learning Pipeline
Install dependencies and run the Python churn script:
pip install -r requirements.txt
python churn_model.py

### 3. Open Dashboard
Open Ecommerce_Analytics_Dashboard.pbix in Power BI Desktop to inspect visuals and test cross-filtering interaction.

---

## Tech Stack
* Database & SQL: PostgreSQL, SQL, DAX
* Machine Learning & Engineering: Python, Pandas, NumPy, Scikit-Learn, SQLAlchemy, Psycopg2
* Visualization & BI: Power BI Desktop