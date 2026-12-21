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