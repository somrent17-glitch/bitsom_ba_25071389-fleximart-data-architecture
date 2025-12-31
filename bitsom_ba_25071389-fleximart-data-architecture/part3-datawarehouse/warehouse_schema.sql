-- =====================================================
-- FlexiMart Data Warehouse Schema
-- Purpose: Star schema for analytical reporting
-- Database: fleximart_dw
-- =====================================================

-- Create database if not exists
CREATE DATABASE IF NOT EXISTS fleximart_dw;
USE fleximart_dw;

-- =====================================================
-- DIMENSION TABLE: dim_date
-- =====================================================
-- Purpose: Time dimension for temporal analysis
-- Rows: ~1000 (30 months of data)

CREATE TABLE dim_date (
    date_key INT PRIMARY KEY,
    full_date DATE NOT NULL,
    day_of_week VARCHAR(10),
    day_of_month INT,
    month INT,
    month_name VARCHAR(10),
    quarter VARCHAR(2),
    year INT,
    is_weekend BOOLEAN DEFAULT 0,
    is_holiday BOOLEAN DEFAULT 0,
    week_number INT,
    UNIQUE KEY uk_full_date (full_date)
);

-- Create index for date range queries
CREATE INDEX idx_date_year_month ON dim_date(year, month);

-- =====================================================
-- DIMENSION TABLE: dim_product
-- =====================================================
-- Purpose: Product dimension for product analysis
-- Rows: ~15-20 products

CREATE TABLE dim_product (
    product_key INT PRIMARY KEY AUTO_INCREMENT,
    product_id VARCHAR(20) NOT NULL,
    product_name VARCHAR(100) NOT NULL,
    category VARCHAR(50) NOT NULL,
    subcategory VARCHAR(50),
    unit_price DECIMAL(10, 2),
    is_active BOOLEAN DEFAULT 1,
    effective_date DATE,
    end_date DATE DEFAULT NULL,
    UNIQUE KEY uk_product_id (product_id)
);

-- Create index for category analysis
CREATE INDEX idx_product_category ON dim_product(category);

-- =====================================================
-- DIMENSION TABLE: dim_customer
-- =====================================================
-- Purpose: Customer dimension for customer analysis
-- Rows: ~12-25 customers

CREATE TABLE dim_customer (
    customer_key INT PRIMARY KEY AUTO_INCREMENT,
    customer_id VARCHAR(20) NOT NULL,
    customer_name VARCHAR(100) NOT NULL,
    email VARCHAR(100),
    phone VARCHAR(20),
    city VARCHAR(50),
    state VARCHAR(50),
    country VARCHAR(50) DEFAULT 'India',
    customer_segment VARCHAR(20),
    registration_date DATE,
    lifetime_value DECIMAL(12, 2) DEFAULT 0,
    UNIQUE KEY uk_customer_id (customer_id)
);

-- Create index for city and segment analysis
CREATE INDEX idx_customer_city ON dim_customer(city);
CREATE INDEX idx_customer_segment ON dim_customer(customer_segment);

-- =====================================================
-- FACT TABLE: fact_sales
-- =====================================================
-- Purpose: Core facts for sales analysis
-- Grain: One row per product per order line item
-- Rows: ~40 transaction line items

CREATE TABLE fact_sales (
    sale_key INT PRIMARY KEY AUTO_INCREMENT,
    date_key INT NOT NULL,
    product_key INT NOT NULL,
    customer_key INT NOT NULL,
    order_id INT,
    quantity_sold INT NOT NULL,
    unit_price DECIMAL(10, 2) NOT NULL,
    discount_amount DECIMAL(10, 2) DEFAULT 0,
    total_amount DECIMAL(10, 2) NOT NULL,
    
    -- Foreign Keys
    FOREIGN KEY (date_key) REFERENCES dim_date(date_key),
    FOREIGN KEY (product_key) REFERENCES dim_product(product_key),
    FOREIGN KEY (customer_key) REFERENCES dim_customer(customer_key)
);

-- Create indexes for fact table queries (crucial for performance)
-- Fact table indexes on foreign keys and frequently filtered columns
CREATE INDEX idx_fact_date_key ON fact_sales(date_key);
CREATE INDEX idx_fact_product_key ON fact_sales(product_key);
CREATE INDEX idx_fact_customer_key ON fact_sales(customer_key);
CREATE INDEX idx_fact_date_product ON fact_sales(date_key, product_key);
CREATE INDEX idx_fact_customer_date ON fact_sales(customer_key, date_key);

-- =====================================================
-- TABLE DESCRIPTIONS
-- =====================================================

/*
DIMENSION: dim_date
- Supports: Time-based drill-down (year → quarter → month → day)
- Enables: Seasonal analysis, holiday effects, day-of-week patterns
- Example: "Sales by month in Q1 2024"

DIMENSION: dim_product
- Supports: Product and category analysis
- Enables: Top sellers, category trends, inventory tracking
- Example: "Electronics revenue vs Fashion revenue"

DIMENSION: dim_customer
- Supports: Customer segmentation and behavior analysis
- Enables: High-value customer identification, geographic patterns
- Example: "Revenue from High Value customers in Mumbai"

FACT TABLE: fact_sales
- Grain: One row per order line item (product ordered)
- Measures: quantity, price, discount, total amount
- Enables: Revenue analysis, unit sales, discount impact
- Example: "Total revenue by customer segment and category"
*/

-- =====================================================
-- VERIFICATION QUERIES
-- =====================================================

-- Check all tables created successfully
SHOW TABLES;

-- Check table structures
DESCRIBE dim_date;
DESCRIBE dim_product;
DESCRIBE dim_customer;
DESCRIBE fact_sales;

END****
