USE supermarket_db;

-- Query 11: High-value transactions

SELECT
    invoice_id,
    sales_amount,
    quantity,
    sale_date
FROM sales
WHERE sales_amount > (
    SELECT AVG(sales_amount)
    FROM sales
)
ORDER BY sales_amount DESC;

-- Query 12: Revenue contribution

SELECT
    p.product_line_name,
    ROUND(SUM(s.sales_amount), 2) AS revenue,
    ROUND(
        SUM(s.sales_amount) * 100 /
        NULLIF((SELECT SUM(sales_amount) FROM sales), 0),
        2
    ) AS revenue_percentage
FROM sales s
JOIN product_lines p
    ON s.product_line_id = p.product_line_id
GROUP BY p.product_line_name
ORDER BY revenue_percentage DESC;

-- Query 13: Category ranking

SELECT
    p.product_line_name,
    ROUND(SUM(s.sales_amount), 2) AS revenue,
    DENSE_RANK() OVER (
        ORDER BY SUM(s.sales_amount) DESC
    ) AS sales_rank
FROM sales s
JOIN product_lines p
    ON s.product_line_id = p.product_line_id
GROUP BY p.product_line_name
ORDER BY sales_rank;

-- Query 14: Transaction segmentation

SELECT
    CASE
        WHEN sales_amount >= 700 THEN 'High Value'
        WHEN sales_amount >= 300 THEN 'Medium Value'
        ELSE 'Low Value'
    END AS transaction_category,
    COUNT(*) AS total_transactions,
    ROUND(SUM(sales_amount), 2) AS total_revenue
FROM sales
GROUP BY transaction_category
ORDER BY total_revenue DESC;

-- Query 15: Monthly revenue growth

WITH monthly_sales AS (
    SELECT
        DATE_FORMAT(sale_date, '%Y-%m') AS month,
        SUM(sales_amount) AS revenue
    FROM sales
    GROUP BY DATE_FORMAT(sale_date, '%Y-%m')
),
monthly_comparison AS (
    SELECT
        month,
        revenue,
        LAG(revenue) OVER (
            ORDER BY month
        ) AS previous_revenue
    FROM monthly_sales
)
SELECT
    month,
    ROUND(revenue, 2) AS revenue,
    ROUND(previous_revenue, 2) AS previous_revenue,
    ROUND(
        (revenue - previous_revenue) * 100 /
        NULLIF(previous_revenue, 0),
        2
    ) AS growth_percentage
FROM monthly_comparison
ORDER BY month;

-- Query 16: Running total

WITH daily_sales AS (
    SELECT
        sale_date,
        SUM(sales_amount) AS daily_revenue
    FROM sales
    GROUP BY sale_date
)
SELECT
    sale_date,
    ROUND(daily_revenue, 2) AS daily_revenue,
    ROUND(
        SUM(daily_revenue) OVER (
            ORDER BY sale_date
            ROWS BETWEEN UNBOUNDED PRECEDING
            AND CURRENT ROW
        ), 2
    ) AS cumulative_revenue
FROM daily_sales
ORDER BY sale_date;

-- Query 17: Branch-wise category ranking

WITH branch_category AS (
    SELECT
        b.branch_id,
        b.city,
        p.product_line_name,
        SUM(s.sales_amount) AS revenue
    FROM sales s
    JOIN branches b
        ON s.branch_id = b.branch_id
    JOIN product_lines p
        ON s.product_line_id = p.product_line_id
    GROUP BY b.branch_id, b.city, p.product_line_name
),
ranked_categories AS (
    SELECT *,
        DENSE_RANK() OVER (
            PARTITION BY branch_id
            ORDER BY revenue DESC
        ) AS category_rank
    FROM branch_category
)
SELECT
    branch_id,
    city,
    product_line_name,
    ROUND(revenue, 2) AS revenue
FROM ranked_categories
WHERE category_rank = 1;

-- Query 18: Customer satisfaction

SELECT
    CASE
        WHEN rating >= 8 THEN 'Highly Satisfied'
        WHEN rating >= 6 THEN 'Moderately Satisfied'
        ELSE 'Low Satisfaction'
    END AS satisfaction_level,
    COUNT(*) AS total_responses,
    ROUND(AVG(rating), 2) AS average_rating
FROM sales
GROUP BY satisfaction_level
ORDER BY average_rating DESC;

-- Query 19: Business intelligence view

CREATE OR REPLACE VIEW vw_sales_analysis AS

SELECT
    s.invoice_id,
    b.branch_id AS branch,
    b.city,
    c.customer_type,
    c.gender,
    p.product_line_name AS product_line,
    pm.payment_name AS payment,
    s.unit_price,
    s.quantity,
    s.tax,
    s.sales_amount,
    s.sale_date,
    s.sale_time,
    s.cogs,
    s.gross_margin_percentage,
    s.gross_income,
    s.rating,
    MONTH(s.sale_date) AS month,
    DAY(s.sale_date) AS day,
    HOUR(s.sale_time) AS hour

FROM sales s

JOIN branches b
    ON s.branch_id = b.branch_id

JOIN customer_segments c
    ON s.segment_id = c.segment_id

JOIN product_lines p
    ON s.product_line_id = p.product_line_id

JOIN payment_methods pm
    ON s.payment_id = pm.payment_id;

-- Query 20: Verify BI view

SELECT * FROM vw_sales_analysis LIMIT 10;

SELECT COUNT(*) AS total_records
FROM vw_sales_analysis;

