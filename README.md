# SQL Data Warehouse Project (MySQL)

## Project Overview

This project demonstrates the development of a data warehouse using **MySQL**, integrating data from CRM and ERP source systems to create a structured, analytics-ready data model.

The project follows a Medallion Architecture with Bronze, Silver, and Gold layers.

## Data Architecture

![Data Flow Diagram](docs/dateflow.png)

### Data Layers

- **Bronze:** Stores raw data loaded from CSV files.
- **Silver:** Cleans, standardizes, and transforms the raw data.
- **Gold:** Provides business-ready views for analytical reporting.

## Data Model

![Data Model](docs/data_model.png)

The Gold layer contains three analytical views:

| View | Description |
|---|---|
| `dim_customers` | Customer details enriched with demographic and location information. |
| `dim_products` | Current product details enriched with category information. |
| `fact_sales` | Sales transaction data connected to customer and product dimensions. |

## Tools & Technologies

- MySQL Workbench 8.0
- SQL
- Draw.io
- GitHub

## Key SQL Concepts

- Data Definition Language (DDL)
- Data Manipulation Language (DML)
- Joins and Subqueries
- Common Table Expressions (CTEs)
- Window Functions
- Stored Procedures
- Data Cleaning and Transformation
- Data Quality Checks

## Project Structure

```text
sql-data-warehouse-project/
│
├── datasets/
│
├── docs/
│   ├── data_model.png
│   ├── dateflow.png
│   └── data_catalog.md
│
├── scripts/
│   ├── init_database.sql
│   ├── bronze/
│   ├── silver/
│   └── gold/
│
├── tests/
│
└── README.md
```

## Implementation Steps

1. Created separate Bronze, Silver, and Gold databases.
2. Loaded raw CRM and ERP CSV datasets into Bronze.
3. Created Silver tables and implemented data cleaning and standardization.
4. Developed a stored procedure to load the Silver layer.
5. Created Gold views for customer, product, and sales data.
6. Validated row counts, duplicates, missing values, and dimension lookups.

## Documentation

- [Data Catalog](docs/data_catalog.md)
- [Data Model](docs/data_model.png)
- [Data Flow](docs/dateflow.png)

## Project Objective

To build a structured SQL data warehouse that integrates multiple source systems, improves data quality, and provides a foundation for business analysis and reporting.
