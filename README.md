# Online Retail Data Engineering Capstone Project

## Project Update

This repository contains the original project submission.

The completed project has since been merged into the official fork of the starter repository to align with the required repository structure.

**Updated project repository:** https://github.com/Ze-yane/dsa_DE_capstone_project

Please use the updated repository link above to view the completed project and its files.

## Project Overview

This project develops an end-to-end data engineering solution for an online retail business. It uses PostgreSQL, Python, SQL, and Power BI to transform raw retail data into a structured data warehouse and generate business insights.

## Technologies Used

* PostgreSQL
* Python
* SQL
* Power BI
* pgAdmin 4
* Visual Studio Code

## Project Structure

* `data_profiling/` – Data profiling SQL and profiling report.
* `sql/` – Data warehouse design and creation scripts.
* `etl/` – Python ETL pipeline and requirements.
* `analysis/` – SQL analysis queries and sales analysis report.
* `dashboard/` – Power BI dashboard and exported report.
* `documentation/` – Project documentation.

## Source Dataset

The project uses seven retail tables:

* Customers
* Addresses
* Categories
* Products
* Orders
* Order Items
* Payments

## Data Warehouse

A PostgreSQL star-schema-style warehouse was developed with five dimension tables and two fact tables:

### Dimension tables

* `dim_customer`
* `dim_product`
* `dim_date`
* `dim_address`
* `dim_order`

### Fact tables

* `fact_sales`
* `fact_payments`

## ETL Process

A Python ETL pipeline extracts data from the source database, transforms it, and loads it into the local PostgreSQL data warehouse.

The source database was not modified.

## Analysis and Dashboard

SQL queries were used to analyse:

* Product sales and revenue
* Category performance
* Monthly sales trends
* Customer purchasing behaviour
* Order statuses
* Payment methods and success rates

A Power BI dashboard was developed to visualise key performance indicators and sales trends.

## Data Quality

Data profiling identified missing values, inconsistent order statuses, negative quantities, unusual order totals, and other data-quality issues. These were documented for investigation rather than silently removed.

## Project Outcome

The project demonstrates data profiling, warehouse design, ETL development, SQL analysis, and business intelligence reporting.


## Additional Documentation

- [Warehouse Design and ERD](docs/warehouse_erd.md)
- [Pipeline Execution Report](docs/pipeline_execution.md)
- [Data Quality Report](docs/data_quality.md)
- [Business Questions and SQL Analysis](docs/business_questions.md)

