-- =====================================================
-- FlexiMart Data Warehouse - Sample Data
-- Purpose: Populate dimension and fact tables
-- Database: fleximart_dw
-- =====================================================

USE fleximart_dw;

-- =====================================================
-- INSERT DIM_DATE DATA (30 dates: Jan-Feb 2024)
-- =====================================================

INSERT INTO dim_date VALUES
-- JANUARY 2024 (20 days sample: weekdays + weekends)
(20240101, '2024-01-01', 'Monday', 1, 1, 'January', 'Q1', 2024, 0, 0, 1),
(20240102, '2024-01-02', 'Tuesday', 2, 1, 'January', 'Q1', 2024, 0, 0, 1),
(20240103, '2024-01-03', 'Wednesday', 3, 1, 'January', 'Q1', 2024, 0, 0, 1),
(20240104, '2024-01-04', 'Thursday', 4, 1, 'January', 'Q1', 2024, 0, 0, 1),
(20240105, '2024-01-05', 'Friday', 5, 1, 'January', 'Q1', 2024, 0, 0, 1),
(20240106, '2024-01-06', 'Saturday', 6, 1, 'January', 'Q1', 2024, 1, 0, 1),
(20240107, '2024-01-07', 'Sunday', 7, 1, 'January', 'Q1', 2024, 1, 0, 1),
(20240108, '2024-01-08', 'Monday', 8, 1, 'January', 'Q1', 2024, 0, 0, 2),
(20240109, '2024-01-09', 'Tuesday', 9, 1, 'January', 'Q1', 2024, 0, 0, 2),
(20240110, '2024-01-10', 'Wednesday', 10, 1, 'January', 'Q1', 2024, 0, 0, 2),
(20240111, '2024-01-11', 'Thursday', 11, 1, 'January', 'Q1', 2024, 0, 0, 2),
(20240112, '2024-01-12', 'Friday', 12, 1, 'January', 'Q1', 2024, 0, 0, 2),
(20240113, '2024-01-13', 'Saturday', 13, 1, 'January', 'Q1', 2024, 1, 0, 2),
(20240114, '2024-01-14', 'Sunday', 14, 1, 'January', 'Q1', 2024, 1, 0, 2),
(20240115, '2024-01-15', 'Monday', 15, 1, 'January', 'Q1', 2024, 0, 0, 3),
(20240116, '2024-01-16', 'Tuesday', 16, 1, 'January', 'Q1', 2024, 0, 0, 3),
(20240120, '2024-01-20', 'Saturday', 20, 1, 'January', 'Q1', 2024, 1, 0, 3),
(20240121, '2024-01-21', 'Sunday', 21, 1, 'January', 'Q1', 2024, 1, 0, 3),
(20240125, '2024-01-25', 'Thursday', 25, 1, 'January', 'Q1', 2024, 0, 0, 4),
(20240126, '2024-01-26', 'Friday', 26, 1, 'January', 'Q1', 2024, 0, 0, 4),

-- FEBRUARY 2024 (10 days sample: weekdays + weekends)
(20240201, '2024-02-01', 'Thursday', 1, 2, 'February', 'Q1', 2024, 0, 0, 5),
(20240202, '2024-02-02', 'Friday', 2, 2, 'February', 'Q1', 2024, 0, 0, 5),
(20240203, '2024-02-03', 'Saturday', 3, 2, 'February', 'Q1', 2024, 1, 0, 5),
(20240204, '2024-02-04', 'Sunday', 4, 2, 'February', 'Q1', 2024, 1, 0, 5),
(20240205, '2024-02-05', 'Monday', 5, 2, 'February', 'Q1', 2024, 0, 0, 6),
(20240210, '2024-02-10', 'Saturday', 10, 2, 'February', 'Q1', 2024, 1, 0, 6),
(20240212, '2024-02-12', 'Monday', 12, 2, 'February', 'Q1', 2024, 0, 0, 7),
(20240215, '2024-02-15', 'Thursday', 15, 2, 'February', 'Q1', 2024, 0, 0, 7),
(20240220, '2024-02-20', 'Tuesday', 20, 2, 'February', 'Q1', 2024, 0, 0, 8),
(20240225, '2024-02-25', 'Sunday', 25, 2, 'February', 'Q1', 2024, 1, 0, 8);

-- =====================================================
-- INSERT DIM_PRODUCT DATA (15 products across 3 categories)
-- =====================================================

INSERT INTO dim_product (product_id, product_name, category, subcategory, unit_price, is_active, effective_date) VALUES
-- ELECTRONICS (5 products, varied prices)
('P001', 'Samsung Galaxy S21', 'Electronics', 'Smartphones', 45999.00, 1, '2024-01-01'),
('P002', 'Apple MacBook Pro 14', 'Electronics', 'Laptops', 189999.00, 1, '2024-01-01'),
('P003', 'Sony WH-1000XM5', 'Electronics', 'Audio', 29990.00, 1, '2024-01-01'),
('P004', 'Dell 27-inch 4K Monitor', 'Electronics', 'Monitors', 32999.00, 1, '2024-01-01'),
('P005', 'OnePlus Nord CE 3', 'Electronics', 'Smartphones', 26999.00, 1, '2024-01-01'),

-- FASHION (5 products, mid-range prices)
('P006', 'Levi''s 511 Jeans', 'Fashion', 'Clothing', 3499.00, 1, '2024-01-01'),
('P007', 'Nike Air Max 270', 'Fashion', 'Footwear', 12995.00, 1, '2024-01-01'),
('P008', 'Adidas Originals T-Shirt', 'Fashion', 'Clothing', 1499.00, 1, '2024-01-01'),
('P009', 'Puma RS-X Sneakers', 'Fashion', 'Footwear', 8999.00, 1, '2024-01-01'),
('P010', 'H&M Formal Shirt', 'Fashion', 'Clothing', 1999.00, 1, '2024-01-01'),

-- GROCERIES (5 products, budget prices)
('P011', 'Organic Honey 500g', 'Groceries', 'Food', 450.00, 1, '2024-01-01'),
('P012', 'Basmati Rice 5kg', 'Groceries', 'Food', 650.00, 1, '2024-01-01'),
('P013', 'Organic Almonds', 'Groceries', 'Nuts', 899.00, 1, '2024-01-01'),
('P014', 'Masoor Dal 1kg', 'Groceries', 'Pulses', 120.00, 1, '2024-01-01'),
('P015', 'Green Tea 100 Bags', 'Groceries', 'Beverages', 299.00, 1, '2024-01-01');

-- =====================================================
-- INSERT DIM_CUSTOMER DATA (12 customers across 4 cities)
-- =====================================================

INSERT INTO dim_customer (customer_id, customer_name, email, phone, city, state, customer_segment, registration_date, lifetime_value) VALUES
-- BANGALORE (3 customers)
('C001', 'Rahul Sharma', 'rahul.sharma@gmail.com', '9876543210', 'Bangalore', 'Karnataka', 'High Value', '2023-01-15', 250000.00),
('C002', 'Priya Patel', 'priya.patel@yahoo.com', '9988776655', 'Bangalore', 'Karnataka', 'Medium Value', '2023-02-20', 85000.00),
('C003', 'Amit Kumar', 'amit.kumar@gmail.com', '9765432109', 'Bangalore', 'Karnataka', 'Low Value', '2023-03-10', 15000.00),

-- MUMBAI (3 customers)
('C004', 'Sneha Reddy', 'sneha.reddy@gmail.com', '9123456789', 'Mumbai', 'Maharashtra', 'High Value', '2023-04-05', 280000.00),
('C005', 'Vikram Singh', 'vikram.singh@outlook.com', '9988112233', 'Mumbai', 'Maharashtra', 'Medium Value', '2023-05-22', 120000.00),
('C006', 'Anjali Mehta', 'anjali.mehta@gmail.com', '9876543210', 'Mumbai', 'Maharashtra', 'Low Value', '2023-06-18', 45000.00),

-- DELHI (3 customers)
('C007', 'Ravi Verma', 'ravi.verma@gmail.com', '9876501234', 'Delhi', 'Delhi', 'High Value', '2023-07-25', 220000.00),
('C008', 'Pooja Iyer', 'pooja.iyer@gmail.com', '9123456780', 'Delhi', 'Delhi', 'Medium Value', '2023-08-15', 95000.00),
('C009', 'Karthik Nair', 'karthik.nair@yahoo.com', '9988776644', 'Delhi', 'Delhi', 'Low Value', '2023-09-30', 32000.00),

-- HYDERABAD (3 customers)
('C010', 'Deepa Gupta', 'deepa.gupta@gmail.com', '9871234567', 'Hyderabad', 'Telangana', 'High Value', '2023-10-12', 195000.00),
('C011', 'Arjun Rao', 'arjun.rao@gmail.com', '9876509876', 'Hyderabad', 'Telangana', 'Medium Value', '2023-11-05', 110000.00),
('C012', 'Lakshmi Krishnan', 'lakshmi.krishnan@gmail.com', '9988001122', 'Hyderabad', 'Telangana', 'Low Value', '2023-12-01', 28000.00);

-- =====================================================
-- INSERT FACT_SALES DATA (40 transactions)
-- =====================================================
-- Realistic pattern: Higher sales on weekends, varied quantities, all required fields

INSERT INTO fact_sales (date_key, product_key, customer_key, order_id, quantity_sold, unit_price, discount_amount, total_amount) VALUES
-- JANUARY Sales (20 transactions)
(20240101, 1, 1, 1001, 1, 45999.00, 0, 45999.00),           -- Electronics, High Value Customer
(20240102, 6, 2, 1002, 2, 3499.00, 0, 6998.00),             -- Fashion, Medium Value
(20240103, 12, 3, 1003, 5, 650.00, 0, 3250.00),             -- Groceries, Low Value
(20240106, 7, 4, 1004, 1, 12995.00, 500, 12495.00),         -- Weekend: Fashion with discount
(20240107, 13, 5, 1005, 3, 899.00, 0, 2697.00),             -- Weekend: Groceries
(20240108, 3, 1, 1006, 1, 29990.00, 0, 29990.00),           -- Electronics
(20240110, 11, 6, 1007, 2, 450.00, 0, 900.00),              -- Groceries
(20240112, 9, 7, 1008, 2, 8999.00, 300, 17698.00),          -- Fashion, Discount
(20240113, 4, 8, 1009, 1, 32999.00, 0, 32999.00),           -- Weekend: Electronics
(20240114, 15, 9, 1010, 10, 299.00, 0, 2990.00),            -- Weekend: Groceries, bulk
(20240115, 2, 10, 1011, 1, 189999.00, 5000, 184999.00),     -- High ticket electronics
(20240116, 8, 11, 1012, 3, 1499.00, 0, 4497.00),            -- Fashion
(20240120, 14, 12, 1013, 4, 120.00, 0, 480.00),             -- Weekend: Groceries
(20240121, 5, 1, 1014, 1, 26999.00, 0, 26999.00),           -- Weekend: Electronics
(20240125, 10, 2, 1015, 2, 1999.00, 100, 3898.00),          -- Fashion with discount
(20240126, 11, 3, 1016, 5, 450.00, 0, 2250.00),             -- Groceries
(20240126, 3, 4, 1017, 2, 29990.00, 1000, 58980.00),        -- Weekend: Audio
(20240126, 7, 5, 1018, 1, 12995.00, 0, 12995.00),           
