SELECT VERSION();

SHOW DATABASES;

CREATE DATABASE IF NOT EXISTS supermarket_db;

USE supermarket_db;

USE supermarket_db;

-- Branch dimension
CREATE TABLE branches (
    branch_id VARCHAR(50) PRIMARY KEY,
    city VARCHAR(100) NOT NULL
);

-- Customer dimension
CREATE TABLE customer_segments (
    segment_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_type VARCHAR(30) NOT NULL,
    gender VARCHAR(20) NOT NULL,
    UNIQUE (customer_type, gender)
);

-- Product dimension
CREATE TABLE product_lines (
    product_line_id INT AUTO_INCREMENT PRIMARY KEY,
    product_line_name VARCHAR(100) NOT NULL UNIQUE
);

-- Payment dimension
CREATE TABLE payment_methods (
    payment_id INT AUTO_INCREMENT PRIMARY KEY,
    payment_name VARCHAR(50) NOT NULL UNIQUE
);

-- Sales fact table
CREATE TABLE sales (
    invoice_id VARCHAR(30) PRIMARY KEY,
    branch_id VARCHAR(50) NOT NULL,
    segment_id INT NOT NULL,
    product_line_id INT NOT NULL,
    payment_id INT NOT NULL,
    unit_price DECIMAL(12,2),
    quantity INT,
    tax DECIMAL(14,4),
    sales_amount DECIMAL(14,4),
    sale_date DATE,
    sale_time TIME,
    cogs DECIMAL(14,4),
    gross_margin_percentage DECIMAL(15,10),
    gross_income DECIMAL(14,4),
    rating DECIMAL(4,2),

    FOREIGN KEY (branch_id)
        REFERENCES branches(branch_id),

    FOREIGN KEY (segment_id)
        REFERENCES customer_segments(segment_id),

    FOREIGN KEY (product_line_id)
        REFERENCES product_lines(product_line_id),

    FOREIGN KEY (payment_id)
        REFERENCES payment_methods(payment_id)
);

CREATE TABLE sales_staging (
    invoice_id VARCHAR(100),
    branch VARCHAR(100),
    city VARCHAR(100),
    customer_type VARCHAR(100),
    gender VARCHAR(100),
    product_line VARCHAR(100),
    unit_price VARCHAR(100),
    quantity VARCHAR(100),
    tax_5 VARCHAR(100),
    sales VARCHAR(100),
    date VARCHAR(100),
    time VARCHAR(100),
    payment VARCHAR(100),
    cogs VARCHAR(100),
    gross_margin_percentage VARCHAR(100),
    gross_income VARCHAR(100),
    rating VARCHAR(100),
    month VARCHAR(100),
    day VARCHAR(100),
    hour VARCHAR(100)
);

USE supermarket_db;

SHOW TABLES;

DESCRIBE sales_staging;

SHOW GLOBAL VARIABLES LIKE 'local_infile';

SET GLOBAL local_infile = ON;

SHOW GLOBAL VARIABLES LIKE 'local_infile';

USE supermarket_db;

LOAD DATA LOCAL INFILE 'C:/Users/pc/Desktop/Supermarket-Sales-Analysis/dataset/cleaned_sales.csv'
INTO TABLE sales_staging
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(
    invoice_id,
    branch,
    city,
    customer_type,
    gender,
    product_line,
    unit_price,
    quantity,
    tax_5,
    sales,
    date,
    time,
    payment,
    cogs,
    gross_margin_percentage,
    gross_income,
    rating,
    month,
    day,
    @hour
)
SET hour = TRIM(TRAILING '\r' FROM @hour);

SHOW WARNINGS LIMIT 20;

SELECT COUNT(*) AS total_records
FROM sales_staging;

SELECT * FROM sales_staging LIMIT 10;

SELECT COUNT(DISTINCT invoice_id)
AS unique_invoices
FROM sales_staging;

USE supermarket_db;

SELECT
    (SELECT COUNT(*) FROM sales_staging) AS staging_records,
    (SELECT COUNT(*) FROM sales) AS final_records;
    
SELECT invoice_id, COUNT(*) AS occurrences
FROM sales_staging
GROUP BY invoice_id
HAVING COUNT(*) > 1;

SELECT COUNT(*) AS missing_records
FROM sales
WHERE invoice_id IS NULL
   OR branch_id IS NULL
   OR segment_id IS NULL
   OR product_line_id IS NULL
   OR payment_id IS NULL
   OR unit_price IS NULL
   OR quantity IS NULL
   OR tax IS NULL
   OR sales_amount IS NULL
   OR sale_date IS NULL
   OR sale_time IS NULL
   OR cogs IS NULL
   OR gross_income IS NULL
   OR gross_margin_percentage IS NULL
   OR rating IS NULL;
   
SELECT COUNT(*) AS invalid_records
FROM sales
WHERE unit_price <= 0
   OR quantity <= 0
   OR sales_amount <= 0
   OR tax < 0
   OR rating < 0
   OR rating > 10;
   
SELECT COUNT(*) AS incorrect_calculations
FROM sales
WHERE ABS(cogs - (unit_price * quantity)) > 0.01
   OR ABS(sales_amount - (cogs + tax)) > 0.01
   OR ABS(tax - (cogs * 0.05)) > 0.01;
   
SELECT COUNT(*) AS orphan_records
FROM sales s
LEFT JOIN branches b
    ON s.branch_id = b.branch_id
LEFT JOIN customer_segments c
    ON s.segment_id = c.segment_id
LEFT JOIN product_lines p
    ON s.product_line_id = p.product_line_id
LEFT JOIN payment_methods pm
    ON s.payment_id = pm.payment_id
WHERE b.branch_id IS NULL
   OR c.segment_id IS NULL
   OR p.product_line_id IS NULL
   OR pm.payment_id IS NULL;
   
SELECT
    COUNT(*) AS total_transactions,
    ROUND(SUM(sales_amount), 2) AS total_revenue,
    SUM(quantity) AS total_quantity,
    ROUND(SUM(gross_income), 2) AS total_gross_income,
    ROUND(AVG(sales_amount), 2) AS average_transaction,
    ROUND(AVG(rating), 2) AS average_rating
FROM sales;

SELECT
    MIN(sale_date) AS first_transaction,
    MAX(sale_date) AS last_transaction,
    COUNT(DISTINCT sale_date) AS active_days
FROM sales;

USE supermarket_db;

-- Query 1: Sample transactions

SELECT * FROM sales LIMIT 10;

-- Query 2: Business KPIs

SELECT
    COUNT(*) AS total_transactions,
    ROUND(SUM(sales_amount), 2) AS total_revenue,
    SUM(quantity) AS total_quantity,
    ROUND(SUM(gross_income), 2) AS total_gross_income,
    ROUND(AVG(sales_amount), 2) AS average_transaction,
    ROUND(AVG(rating), 2) AS average_rating
FROM sales;

-- Query 3: Product category performance

SELECT
    p.product_line_name,
    COUNT(*) AS total_transactions,
    SUM(s.quantity) AS units_sold,
    ROUND(SUM(s.sales_amount), 2) AS total_revenue,
    ROUND(SUM(s.gross_income), 2) AS gross_income
FROM sales s
JOIN product_lines p
    ON s.product_line_id = p.product_line_id
GROUP BY p.product_line_name
ORDER BY total_revenue DESC;

-- Query 4: Branch performance

SELECT
    b.branch_id AS branch,
    b.city,
    COUNT(*) AS total_transactions,
    ROUND(SUM(s.sales_amount), 2) AS total_revenue,
    ROUND(AVG(s.rating), 2) AS average_rating
FROM sales s
JOIN branches b
    ON s.branch_id = b.branch_id
GROUP BY b.branch_id, b.city
ORDER BY total_revenue DESC;

-- Query 5: Monthly revenue

SELECT
    DATE_FORMAT(sale_date, '%Y-%m') AS sales_month,
    COUNT(*) AS total_transactions,
    ROUND(SUM(sales_amount), 2) AS total_revenue,
    ROUND(SUM(gross_income), 2) AS gross_income
FROM sales
GROUP BY DATE_FORMAT(sale_date, '%Y-%m')
ORDER BY sales_month;

-- Query 6: Payment preferences

SELECT
    pm.payment_name,
    COUNT(*) AS total_transactions,
    ROUND(SUM(s.sales_amount), 2) AS total_revenue
FROM sales s
JOIN payment_methods pm
    ON s.payment_id = pm.payment_id
GROUP BY pm.payment_name
ORDER BY total_transactions DESC;

-- Query 7: Member vs normal customers

SELECT
    c.customer_type,
    COUNT(*) AS total_transactions,
    ROUND(SUM(s.sales_amount), 2) AS total_revenue,
    ROUND(AVG(s.sales_amount), 2) AS average_spending
FROM sales s
JOIN customer_segments c
    ON s.segment_id = c.segment_id
GROUP BY c.customer_type
ORDER BY total_revenue DESC;

-- Query 8: Sales by gender

SELECT
    c.gender,
    COUNT(*) AS total_transactions,
    ROUND(SUM(s.sales_amount), 2) AS total_revenue,
    ROUND(AVG(s.sales_amount), 2) AS average_spending
FROM sales s
JOIN customer_segments c
    ON s.segment_id = c.segment_id
GROUP BY c.gender
ORDER BY total_revenue DESC;

-- Query 9: Highest-value transactions

SELECT
    s.invoice_id,
    b.city,
    p.product_line_name,
    s.quantity,
    s.sales_amount
FROM sales s
JOIN branches b
    ON s.branch_id = b.branch_id
JOIN product_lines p
    ON s.product_line_id = p.product_line_id
ORDER BY s.sales_amount DESC
LIMIT 10;

-- Query 10: Hourly sales analysis

SELECT
    HOUR(sale_time) AS shopping_hour,
    COUNT(*) AS total_transactions,
    ROUND(SUM(sales_amount), 2) AS total_revenue
FROM sales
GROUP BY HOUR(sale_time)
ORDER BY total_transactions DESC;
