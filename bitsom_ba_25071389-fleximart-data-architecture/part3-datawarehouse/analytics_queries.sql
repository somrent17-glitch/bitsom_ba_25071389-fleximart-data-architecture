-- =====================================================
-- OLAP Analytics Queries for FlexiMart Data Warehouse
-- Purpose: Business Intelligence and Analytical Reporting
-- Database: fleximart_dw
-- =====================================================

USE fleximart_dw;

-- =====================================================
-- Query 1: Monthly Sales Drill-Down Analysis 
-- =====================================================
-- Business Scenario: 
-- "The CEO wants to see sales performance broken down by time periods. 
-- Start with yearly total, then drill into quarterly, then monthly details 
-- for 2024 to identify seasonal trends."

-- Requirements:
-- - Show: year, quarter, month, total_sales, total_quantity
-- - Group by year, quarter, month
-- - Order chronologically
-- - Demonstrates: Drill-down (Year → Quarter → Month)

SELECT 
    d.year,
    d.quarter,
    d.month_name,
    COUNT(DISTINCT fs.order_id) AS number_of_orders,
    SUM(fs.quantity_sold) AS total_quantity,
    ROUND(SUM(fs.total_amount), 2) AS monthly_revenue,
    ROUND(AVG(fs.total_amount), 2) AS avg_order_value
FROM fact_sales fs
JOIN dim_date d ON fs.date_key = d.date_key
WHERE d.year = 2024
GROUP BY d.year, d.quarter, d.month, d.month_name
ORDER BY d.month ASC;


-- Business Insight:
-- This query enables drill-down analysis - executives can start with yearly view,
-- then zoom into quarters, and finally monthly patterns to identify:
-- - Best performing months
-- - Seasonal trends
-- - Quarter-over-quarter performance
-- =====================================================


-- =====================================================
-- Query 2: Product Performance Analysis 
-- =====================================================
-- Business Scenario:
-- "The product manager needs to identify top-performing products. 
-- Show the top 10 products by revenue, their category, units sold, 
-- revenue, and what percentage of total revenue they contribute."

-- Requirements:
-- - Join fact_sales with dim_product
-- - Calculate: total revenue, total quantity per product
-- - Calculate: percentage of total revenue (each product's revenue / overall revenue × 100)
-- - Order by revenue descending
-- - Limit to top 10

SELECT 
    p.product_name,
    p.category,
    COUNT(DISTINCT fs.order_id) AS times_ordered,
    SUM(fs.quantity_sold) AS units_sold,
    ROUND(SUM(fs.total_amount), 2) AS total_revenue,
    ROUND(
        (SUM(fs.total_amount) / (SELECT SUM(total_amount) FROM fact_sales)) * 100,
        2
    ) AS revenue_percentage,
    ROUND(AVG(fs.unit_price), 2) AS avg_unit_price
FROM fact_sales fs
JOIN dim_product p ON fs.product_key = p.product_key
GROUP BY 
    p.product_key,
    p.product_name,
    p.category
ORDER BY total_revenue DESC
LIMIT 10;


-- Business Insight:
-- This query reveals:
-- - Which products drive revenue (concentration analysis)
-- - Product mix (how many products needed to achieve target)
-- - If 80/20 rule applies (80% revenue from 20% of products)
-- - ROI per product for inventory decisions
-- =====================================================


-- =====================================================
-- Query 3: Customer Segmentation Analysis 
-- =====================================================
-- Business Scenario:
-- "Marketing wants to target high-value customers. Segment customers into 
-- 'High Value' (>₹50,000 spent), 'Medium Value' (₹10,000-₹50,000), 
-- 'Low Value' (<₹10,000) and show their characteristics."

-- Requirements:
-- - Calculate total spending per customer
-- - Use CASE statement to create segments
-- - Group by segment
-- - Show: segment, customer_count, total_revenue, avg_revenue_per_customer
-- - Additional metrics for business value

WITH customer_spending AS (
    SELECT 
        c.customer_key,
        c.customer_id,
        c.customer_name,
        c.city,
        c.registration_date,
        SUM(fs.total_amount) AS total_spent,
        COUNT(DISTINCT fs.order_id) AS order_count,
        AVG(fs.total_amount) AS avg_order_value,
        CASE 
            WHEN SUM(fs.total_amount) > 50000 THEN 'High Value'
            WHEN SUM(fs.total_amount) >= 10000 THEN 'Medium Value'
            ELSE 'Low Value'
        END AS customer_segment
    FROM fact_sales fs
    JOIN dim_customer c ON fs.customer_key = c.customer_key
    GROUP BY 
        c.customer_key,
        c.customer_id,
        c.customer_name,
        c.city,
        c.registration_date
)
SELECT 
    customer_segment,
    COUNT(DISTINCT customer_key) AS customer_count,
    ROUND(SUM(total_spent), 2) AS segment_total_revenue,
    ROUND(AVG(total_spent), 2) AS avg_revenue_per_customer,
    ROUND(AVG(order_count), 2) AS avg_orders_per_customer,
    ROUND(AVG(avg_order_value), 2) AS avg_order_value,
    GROUP_CONCAT(DISTINCT city) AS cities_represented
FROM customer_spending
GROUP BY customer_segment
ORDER BY segment_total_revenue DESC;


-- Business Insight:
-- This query enables:
-- - Customer Lifetime Value (CLV) estimation
-- - Targeted marketing campaigns (spend on High Value customers)
-- - Retention strategies (prevent Low Value → Medium Value churn)
-- - Geographic expansion opportunities (cities with High Value customers)
-- - Loyalty program design (thresholds for segments)
-- =====================================================

