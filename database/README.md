# Supermarket Sales — MySQL Database

## Overview

This module implements a relational database for
supermarket sales analysis using MySQL 8.0.

## Database Architecture

- Database: supermarket_db
- Architecture: Star Schema
- Fact Tables: 1
- Dimension Tables: 4
- Staging Tables: 1
- Business Intelligence Views: 1

## Database Tables

| Table | Description |
|---|---|
| branches | Branch and city information |
| customer_segments | Customer type and gender |
| product_lines | Product categories |
| payment_methods | Payment methods |
| sales | Main transaction records |
| sales_staging | Raw CSV import records |

## SQL Concepts Implemented

- Primary and Foreign Keys
- DDL and DML
- Aggregate Functions
- Joins
- Subqueries
- Common Table Expressions
- Window Functions
- CASE Statements
- Views
- Data Integrity Validation

## Project Files

| File | Purpose |
|---|---|
| 01_create_database.sql | Database creation |
| 02_create_tables.sql | Table creation |
| 03_import_data.sql | CSV import and data population |
| 04_data_validation.sql | Data integrity validation |
| 05_basic_queries.sql | Basic business analysis |
| 06_advanced_queries.sql | Advanced business analysis |
| supermarket_model.mwb | Editable database model |
| ER_Diagram.png | Entity Relationship Diagram |
| supermarket_db_backup.sql | Complete database backup |

## Database Restoration

1. Open MySQL Workbench.
2. Connect to MySQL Server.
3. Navigate to Server > Data Import.
4. Select Import from Self-Contained File.
5. Choose supermarket_db_backup.sql.
6. Import Structure and Data.
7. Click Start Import.
8. Refresh the schemas.

Restore into a fresh database environment to avoid
overwriting existing data.

## Power BI Integration

The vw_sales_analysis view combines all five
relational tables into an analytics-ready dataset
for business intelligence visualization.

## Conclusion

The database provides structured data storage,
relational integrity and SQL-based business
analysis to support data-driven decision-making.
