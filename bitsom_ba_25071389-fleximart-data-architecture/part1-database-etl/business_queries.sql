-- ===================================================================
-- Business Queries for FlexiMart
-- Purpose: Answer specific business questions using SQL
-- ===================================================================

-- ===================================================================
-- Query 1: Customer Purchase History 
-- ===================================================================
-- Business Question: Generate a detailed report showing each customer's 
-- name, email, total number of orders placed, and total amount spent.

SELECT 
    c.customer_id,
    c.first_name || ' ' || c.last_name AS customer_name,
    c.email,
    COUNT(DISTINCT oi.order_id) AS total_orders,
    ROUND(SUM(oi.subtotal), 2) AS total_spent,
    ROUND(AVG(oi.subtotal), 2) AS avg_order_value
FROM customers c
LEFT JOIN order_items oi ON c.customer_id = oi.order_id
GROUP BY c.customer_id, c.first_name, c.last_name, c.email
HAVING COUNT(DISTINCT oi.order_id) > 0
ORDER BY total_spent DESC;

-- Expected Output Columns:
-- customer_id | customer_name | email | total_orders | total_spent | avg_order_value


-- ===================================================================
-- Query 2: Product Sales Analysis 
-- ===================================================================
-- Business Question: For each product category, show the category name,
-- number of different products sold, total quantity sold, and total revenue.

SELECT 
    p.category,
    COUNT(DISTINCT p.product_id) AS num_products,
    SUM(oi.quantity) AS total_quantity_sold,
    ROUND(SUM(oi.subtotal), 2) AS total_revenue,
    ROUND(SUM(oi.subtotal) / SUM(oi.quantity), 2) AS avg_price_per_unit
FROM products p
INNER JOIN order_items oi ON p.product_id = oi.product_id
GROUP BY p.category
ORDER BY total_revenue DESC;

-- Expected Output Columns:
-- category | num_products | total_quantity_sold | total_revenue | avg_price_per_unit


-- ===================================================================
-- Query 3: Monthly Sales Trend 
-- ===================================================================
-- Business Question: Show monthly sales trends for 2024. For each month,
-- display the month name, total number of orders, monthly revenue, 
-- and cumulative revenue (running total)

SELECT 
    strftime('%Y-%m', o.order_date) AS month_year,
    strftime('%B', o.order_date) AS month_name,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(o.total_amount), 2) AS monthly_revenue,
    ROUND(SUM(SUM(o.total_amount)) OVER (
        ORDER BY strftime('%Y-%m', o.order_date)
    ), 2) AS cumulative_revenue
FROM orders o
WHERE strftime('%Y', o.order_date) = '2024'
GROUP BY strftime('%Y-%m', o.order_date), strftime('%B', o.order_date)
ORDER BY month_year ASC;

-- Expected Output Columns:
-- month_year | month_name | total_orders | monthly_revenue | cumulative_revenue


-- ===================================================================
-- Additional Analytical Queries
-- ===================================================================

-- Top 10 Products by Revenue
SELECT 
    p.product_id,
    p.product_name,
    p.category,
    COUNT(oi.order_item_id) AS times_ordered,
    SUM(oi.quantity) AS units_sold,
    ROUND(SUM(oi.subtotal), 2) AS total_revenue
FROM products p
INNER JOIN order_items oi ON p.product_id = oi.product_id
GROUP BY p.product_id, p.product_name, p.category
ORDER BY total_revenue DESC
LIMIT 10;

-- Category Performance Summary
SELECT 
    p.category,
    COUNT(DISTINCT p.product_id) AS product_count,
    ROUND(AVG(p.price), 2) AS avg_price,
    SUM(p.stock_quantity) AS total_stock,
    COUNT(DISTINCT oi.order_item_id) AS total_sales
FROM products p
LEFT JOIN order_items oi ON p.product_id = oi.product_id
GROUP BY p.category
ORDER BY total_sales DESC;
