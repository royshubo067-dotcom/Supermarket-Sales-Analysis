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

