# E-commerce Customer Analytics

An end-to-end e-commerce customer analytics project built with Python, Pandas, PostgreSQL, and Power BI. The project analyzes Online Retail transaction data to identify revenue performance, customer purchasing behaviour, and RFM-based customer segments.

The dashboard helps answer business questions related to revenue, orders, customers, country performance, repeat purchasing, and customer value.

## Project Overview

This project follows a complete analytics workflow:

1. Data cleaning and exploratory data analysis using Python and Pandas
2. Data loading and analysis using PostgreSQL
3. RFM customer segmentation
4. Interactive dashboard development in Power BI
5. Business insights and recommendations

The analysis uses the UCI Online Retail dataset, which contains transaction-level e-commerce data.

## Business Questions

The project answers the following questions:

- What is the total purchase revenue, order count, and customer count?
- Which countries generate the highest revenue and order volume?
- What is the average order value?
- Which customers are most valuable based on RFM analysis?
- What proportion of identified customers are repeat customers?
- Which customers require closer review due to unusual purchase and cancellation behaviour?
- How do customer segments differ in recency, frequency, and monetary value?

## Dataset

The dataset used in this project is the UCI Online Retail dataset.

- **Source:** UCI Machine Learning Repository
- **Dataset:** Online Retail
- **Download link:** https://archive.ics.uci.edu/dataset/352/online+retail
- **Period:** December 2010 to December 2011
- **Level:** Transaction-level invoice data

Place the downloaded dataset in the `data/` folder before running the notebooks.

## Tools Used

| Tool | Purpose |
|---|---|
| Python | Data cleaning, transformation, EDA, and RFM analysis |
| Pandas | Data manipulation and analysis |
| Matplotlib | Data visualization |
| PostgreSQL | Database storage and SQL analysis |
| Power BI | Interactive dashboard and DAX measures |
| Jupyter Notebook | Analysis documentation and reproducibility |
| Git and GitHub | Version control and project sharing |

## Project Workflow

### 1. Data Audit and Cleaning

The raw dataset was audited for missing values, invalid quantities, incorrect prices, duplicate records, cancelled transactions, and missing customer IDs.

Key cleaning steps included:

- Removed records with missing `CustomerID`
- Removed non-positive quantities and non-positive unit prices
- Removed duplicate transaction records
- Separated cancelled transactions from valid purchase transactions
- Created calculated fields for revenue and purchase analysis
- Standardized date fields for analysis

### 2. Exploratory Data Analysis

Python was used to analyze:

- Revenue trends by month
- Revenue by country
- Top products by revenue
- Order and customer behaviour
- Purchase and cancellation patterns
- Customer purchase distribution

Charts were generated during the data audit and cleaning process to validate data quality and identify major patterns.

### 3. SQL Analysis

The cleaned data was loaded into a PostgreSQL database.

Database details:

- Database: `ecommerce_analytics`
- Schema: `analytics`
- Main fact table: `analytics.v_purchase_detail`
- Customer table: `analytics.customers`

SQL was used to calculate:

- Total purchase revenue
- Purchase orders
- Identified purchasing customers
- Average order value
- Country-level revenue and orders
- RFM metrics
- Customer segmentation counts
- Repeat customer rate

### 4. RFM Analysis

RFM analysis was performed using a fixed snapshot date of **10 December 2011**.

RFM metrics:

| Metric | Definition |
|---|---|
| Recency | Days since the customer’s last purchase |
| Frequency | Number of purchase orders |
| Monetary | Total purchase value |

Customers were scored and segmented into groups such as:

- Champions
- Loyal Customers
- Potential Loyalists
- At Risk
- Hibernating
- Lost

The RFM snapshot date does not change with transaction date or country slicers in Power BI. This ensures that customer segments remain consistent and comparable.

## Data Model

The Power BI data model uses the following tables:

| Power BI Table | Source Object | Description |
|---|---|---|
| `FactPurchases` | `analytics.v_purchase_detail` | Transaction-level purchase data |
| `DimCustomer` | `analytics.customers` | Customer-level information |

The model supports purchase analysis, customer analysis, RFM segmentation, and country-level reporting.

## Dashboard Pages

### Home

The Home page provides project navigation and introduces the dashboard.

It includes:

- Project title
- Business Overview navigation button
- RFM Analysis navigation button
- Key terminology and metric definitions
- Important analysis notes

### Business Overview

The Business Overview page presents overall business performance.

It includes:

- Total purchase revenue
- Purchase orders
- Identified purchasing customers
- Average order value
- Revenue trend
- Country performance
- Top products
- Purchase and cancellation insights

### RFM Analysis

The RFM Analysis page focuses on customer segmentation and customer value.

It includes:

- RFM segment distribution
- Customer count by segment
- Monetary value by segment
- Champions analysis
- Repeat customer rate
- Customers requiring review
- RFM metric definitions

## Key Findings

- The dataset contains **524,878 purchase detail rows**.
- Total purchase revenue is **£10,642,110.80**.
- The business recorded **19,960 purchase orders**.
- **4,338 identified customers** made purchases.
- Average order value is **£533.17**.
- The United Kingdom is the largest revenue-generating country.
- **2,845 identified customers** are repeat customers, representing a repeat-customer rate of **65.58%**.
- **754 customers** are classified as Champions.
- Champions contribute **£5,621,222.61** in purchase monetary value.
- **40 customers** were flagged for review due to unusual purchase and cancellation behaviour.
- Germany generated **£228,678.40** in revenue from **457 orders** and **94 customers**.

## Important Notes

- The analysis is purchase-based. Monetary values are not adjusted for cancellations or refunds.
- Duplicate removal is applied as a documented data-cleaning assumption.
- RFM analysis uses a fixed snapshot date of 10 December 2011.
- Customers with missing `CustomerID` are excluded from RFM analysis.
- The review flag identifies unusual purchase and cancellation behaviour. It should not be interpreted as fraud or customer churn.
- December 2011 contains transactions only through 9 December 2011.
- RFM monetary value is calculated from eligible positive purchase transactions.

## How to Reproduce

### 1. Clone the repository

```bash
git clone [https://github.com/abhay-raghav5/ecommerce-customer-analytics.git](https://github.com/abhay-raghav5/ecommerce-customer-analytics.git)
cd ecommerce-customer-analytics
```

### 2. Install Python dependencies

```bash
pip install -r requirements.txt
```

### 3. Download the dataset

Download the UCI Online Retail dataset and place it in the `data/` folder.

Dataset link:

https://archive.ics.uci.edu/dataset/352/online+retail

### 4. Run the notebooks

Run the notebooks in the following order:

```text
data_audit_and_cleaning.ipynb
```

### 5. Set up PostgreSQL

Create the database:

```text
ecommerce_analytics
```

Run the SQL scripts in the `sql/` folder to create the schema, load the data, and perform analysis.

### 6. Open the Power BI dashboard

Open:

```text
Dashboards/Ecommerce Customer and RFM Analysis.pbix
```

Update the PostgreSQL connection details if required, then refresh the data model.

## Screenshots

### Home Page

![Home Page](Home_page.png)

### Business Overview

![Business Overview](Overview_page.png)

### RFM Analysis

![RFM Analysis](RFM_Analysis.png)

## Future Improvements

- Add cohort retention analysis
- Add product-level profitability analysis
- Add customer lifetime value analysis
- Build automated data-quality checks
- Add a scheduled data-refresh workflow
- Expand dashboard interactivity with drill-through pages

## License

This project is licensed under the MIT License.
