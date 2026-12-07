# E-commerce Sales Analysis (SQL Server)

This portfolio project analyzes synthetic e-commerce sales data using Microsoft SQL Server to evaluate revenue trends, customer purchasing behavior, and product performance.

## Dataset

The relational model contains four related tables:

- `Customers`: customer contact, signup date, and location details
- `Products`: product catalog, category, price, and stock quantity
- `Orders`: order date, status, payment method, and total amount
- `Order_Items`: item-level order details, quantity, unit price, discounts, and line totals

## SQL files

1. `01_create_database.sql` creates and selects the `EcommerceDB` database.
2. `02_create_tables.sql` creates the four tables and their primary/foreign-key relationships.
3. `03_import_data.sql` imports the CSV files using `BULK INSERT` and verifies row counts. Update the local folder path before running it on another computer.
4. `04_analysis_queries.sql` includes 13 analysis queries covering:
   - **Sales & Trends:** Monthly revenue trends, running cumulative revenue, and month-over-month (MoM) growth percentage.
   - **Customer Behavior:** Top 10 customers by spend, loyal customers (5+ orders), inactive signups with no orders, and customer segmentation (`Loyal`, `Occasional`, `No Purchase`).
   - **Product & Category Performance:** Category-wise revenue, top 10 overall products, top 3 ranked products per category, and products priced above their category average.
   - **Operations & Geography:** City-level sales performance and order status breakdown.

## Skills demonstrated

- Data definition language (DDL) with `PRIMARY KEY`, `FOREIGN KEY`, `UNIQUE`, and `DEFAULT` constraints
- CSV data loading using `BULK INSERT`
- `INNER JOIN` and `LEFT JOIN`
- Aggregations, `GROUP BY`, `HAVING`, and `COALESCE`
- Common Table Expressions (CTEs), correlated subqueries, and `CASE` statements
- Window functions: `SUM() OVER`, `RANK() OVER (PARTITION BY ...)`, and `LAG()`

## Dashboard Preview

![E-commerce Sales Dashboard](images/dashboard_preview.png)