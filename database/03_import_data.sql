USE supermarket_db;

LOAD DATA LOCAL INFILE 'YOUR_CSV_PATH.csv'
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

USE supermarket_db;

-- Populate branches
INSERT INTO branches (branch_id, city)
SELECT DISTINCT branch, city
FROM sales_staging;

-- Populate customer segments
INSERT INTO customer_segments (customer_type, gender)
SELECT DISTINCT customer_type, gender
FROM sales_staging;

-- Populate product lines
INSERT INTO product_lines (product_line_name)
SELECT DISTINCT product_line
FROM sales_staging;

-- Populate payment methods
INSERT INTO payment_methods (payment_name)
SELECT DISTINCT payment
FROM sales_staging;

SELECT * FROM branches;
SELECT * FROM customer_segments;
SELECT * FROM product_lines;
SELECT * FROM payment_methods;

INSERT INTO sales (
    invoice_id,
    branch_id,
    segment_id,
    product_line_id,
    payment_id,
    unit_price,
    quantity,
    tax,
    sales_amount,
    sale_date,
    sale_time,
    cogs,
    gross_margin_percentage,
    gross_income,
    rating
)
SELECT
    s.invoice_id,
    b.branch_id,
    c.segment_id,
    p.product_line_id,
    pm.payment_id,
    CAST(s.unit_price AS DECIMAL(12,2)),
    CAST(s.quantity AS UNSIGNED),
    CAST(s.tax_5 AS DECIMAL(14,4)),
    CAST(s.sales AS DECIMAL(14,4)),
    STR_TO_DATE(s.date, '%Y-%m-%d'),
    CAST(s.time AS TIME),
    CAST(s.cogs AS DECIMAL(14,4)),
    CAST(s.gross_margin_percentage AS DECIMAL(15,10)),
    CAST(s.gross_income AS DECIMAL(14,4)),
    CAST(s.rating AS DECIMAL(4,2))

FROM sales_staging s

JOIN branches b
    ON s.branch = b.branch_id

JOIN customer_segments c
    ON s.customer_type = c.customer_type
    AND s.gender = c.gender

JOIN product_lines p
    ON s.product_line = p.product_line_name

JOIN payment_methods pm
    ON s.payment = pm.payment_name;


SELECT 'sales_staging' AS table_name,
COUNT(*) AS total_records FROM sales_staging

UNION ALL

SELECT 'branches', COUNT(*) FROM branches

UNION ALL

SELECT 'customer_segments', COUNT(*) FROM customer_segments

UNION ALL

SELECT 'product_lines', COUNT(*) FROM product_lines

UNION ALL

SELECT 'payment_methods', COUNT(*) FROM payment_methods

UNION ALL

SELECT 'sales', COUNT(*) FROM sales;