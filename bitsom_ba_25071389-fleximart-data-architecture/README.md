# FlexiMart Data Architecture Project

## Student Information
**Student Name:** [SOMREN TRIPATHY]  
**Student ID:** 25071389  
**Email:** [somrent17@gmail.com]  
**Date:** January 3, 2026

---

## Project Overview

This project implements a complete data architecture for FlexiMart, an e-commerce company. 
It demonstrates:

1. **Part 1 :** ETL Pipeline, Database Design, and SQL Queries
   - Extracts messy raw data from 3 CSV files
   - Transforms and cleans data (removes duplicates, standardizes formats)
   - Loads into SQLite database with normalized schema
   - Writes 3 business analysis queries

2. **Part 2 :** NoSQL Database Analysis
   - Analyzes why MongoDB is better for flexible product catalogs
   - Implements 5 MongoDB operations (CRUD + Aggregation)
   - Shows advantages and trade-offs

3. **Part 3 :** Data Warehouse and Analytics
   - Designs star schema for dimensional analysis
   - Creates fact and dimension tables
   - Writes 3 OLAP queries for business intelligence

---

## Repository Structure
bitsom_ba_25071389-fleximart-data-architecture/
├── README.md # This file
├── data/ # Raw CSV files
│ ├── customers_raw.csv
│ ├── products_raw.csv
│ └── sales_raw.csv
├── part1-database-etl/ # Part 1: ETL & Database
│ ├── etl_pipeline.py # Python script
│ ├── schema_documentation.md # Database design
│ └── business_queries.sql # SQL queries
├── part2-nosql/ # Part 2: NoSQL Analysis
│ ├── nosql_analysis.md # Theory report
│ ├── mongodb_operations.js # MongoDB operations
│ └── products_catalog.json # Sample data
└── part3-datawarehouse/ # Part 3: Data Warehouse
├── star_schema_design.md # Design documentation
├── warehouse_schema.sql # Create tables
├── warehouse_data.sql # Insert data
└── analytics_queries.sql # Analytics queries

---

## Technologies Used

- **Python 3** - Data processing (pandas, sqlite3)
- **SQLite** - Relational database
- **SQL** - Queries and analysis
- **MongoDB** - NoSQL operations
- **Git** - Version control

---

## Setup & Running

### Part 1: ETL Pipeline
```bash
cd part1-database-etl
python etl_pipeline.py


### Part 3: Data Warehouse
cd part3-datawarehouse
sqlite3 fleximart_dw.db < warehouse_schema.sql
sqlite3 fleximart_dw.db < warehouse_data.sql
sqlite3 fleximart_dw.db < analytics_queries.sql

### Key Learnings
Data Quality: Real-world data has duplicates, missing values, inconsistent formats

Database Design: Normalization prevents anomalies and ensures consistency

ETL Process: Extract → Transform → Load is fundamental in data engineering

Dimensional Modeling: Star schema enables fast analytical queries

SQL Analytics: Aggregations, joins, and window functions for business insights


