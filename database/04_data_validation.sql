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