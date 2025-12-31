# Database Schema Documentation - FlexiMart

## 1. Entity-Relationship Description (Text Format)

### ENTITY: customers
**Purpose:** Stores customer information and contact details

**Attributes:**
- `customer_id` (INT, Primary Key, Auto-Increment): Unique identifier for each customer
- `first_name` (VARCHAR 50, NOT NULL): Customer's first name
- `last_name` (VARCHAR 50, NOT NULL): Customer's last name
- `email` (VARCHAR 100, UNIQUE, NOT NULL): Customer's email address (unique constraint ensures no duplicates)
- `phone` (VARCHAR 20): Standardized phone number in format +91-XXXXXXXXXX
- `city` (VARCHAR 50): Customer's city of residence
- `registration_date` (DATE): Date when customer registered (format YYYY-MM-DD)

**Relationships:**
- One customer can place MANY orders (1:M relationship with `orders` table via customer_id)

---

### ENTITY: products
**Purpose:** Stores product information and inventory details

**Attributes:**
- `product_id` (INT, Primary Key, Auto-Increment): Unique identifier for each product
- `product_name` (VARCHAR 100, NOT NULL): Name/description of the product
- `category` (VARCHAR 50, NOT NULL): Standardized category (e.g., Electronics, Fashion, Groceries)
- `price` (DECIMAL 10,2, NOT NULL): Product price in Indian Rupees (INR)
- `stock_quantity` (INT, Default 0): Current inventory level

**Relationships:**
- One product can appear in MANY order items (1:M relationship with `order_items` table via product_id)

---

### ENTITY: orders
**Purpose:** Stores order/transaction information

**Attributes:**
- `order_id` (INT, Primary Key, Auto-Increment): Unique identifier for each order
- `customer_id` (INT, NOT NULL, Foreign Key): References customers table - identifies which customer placed the order
- `order_date` (DATE, NOT NULL): Date of the order (format YYYY-MM-DD)
- `total_amount` (DECIMAL 10,2, NOT NULL): Total amount for the entire order
- `status` (VARCHAR 20, Default 'Pending'): Order status (Pending, Completed, Cancelled)

**Relationships:**
- Many-to-One with `customers` table (multiple orders per customer)
- One-to-Many with `order_items` table (one order contains many items)

---

### ENTITY: order_items
**Purpose:** Stores individual line items within orders (junction/bridge table)

**Attributes:**
- `order_item_id` (INT, Primary Key, Auto-Increment): Unique identifier for each line item
- `order_id` (INT, NOT NULL, Foreign Key): References orders table
- `product_id` (INT, NOT NULL, Foreign Key): References products table
- `quantity` (INT, NOT NULL): Number of units ordered
- `unit_price` (DECIMAL 10,2, NOT NULL): Price per unit at time of purchase
- `subtotal` (DECIMAL 10,2, NOT NULL): Quantity × Unit Price (calculated field)

**Relationships:**
- Many-to-One with `orders` table (multiple items per order)
- Many-to-One with `products` table (same product can appear in multiple orders)

---

## 2. Normalization Explanation (3NF Justification - 200-250 words)

### Why This Design is in 3NF (Third Normal Form)

Third Normal Form (3NF) is a database design principle that ensures data integrity, minimizes redundancy, and eliminates anomalies. Our FlexiMart database achieves 3NF through careful separation of concerns and elimination of transitive dependencies.

**Functional Dependencies Analysis:**
1. In `customers` table: customer_id → {first_name, last_name, email, phone, city, registration_date}. All non-key attributes depend directly on customer_id (the primary key) with no intermediate dependencies.

2. In `products` table: product_id → {product_name, category, price, stock_quantity}. All attributes are atomic and depend only on product_id. Category does not determine price or other attributes.

3. In `orders` table: order_id → {customer_id, order_date, total_amount, status}. While customer_id is a foreign key, it is not a non-key attribute dependency; it is a legitimate foreign key reference.

4. In `order_items` table: order_item_id → {order_id, product_id, quantity, unit_price, subtotal}. Foreign keys (order_id, product_id) are allowed in 3NF; subtotal is calculated from quantity and unit_price.

**Elimination of Anomalies:**

1. **Insert Anomaly Prevention:** We can insert a new customer without requiring an order. We can insert a product without needing to sell it immediately. No NULL values are required for mandatory fields.

2. **Update Anomaly Prevention:** If a customer's email changes, we update only one record in the customers table. There is no data duplication, so inconsistencies cannot occur. Changes cascade appropriately through foreign key relationships.

3. **Delete Anomaly Prevention:** Deleting an order does not delete customer or product information. Referential integrity is maintained through foreign key constraints. Deleting a customer only affects their orders, not the products table.

**Benefits of This 3NF Design:**
- Eliminates data redundancy
- Ensures consistency across the database
- Simplifies maintenance and updates
- Supports efficient querying
- Maintains referential integrity

---

## 3. Sample Data Representation (2-3 Sample Records from Each Table)

### CUSTOMERS Table Sample Data

| customer_id | first_name | last_name | email                      | phone         | city       | registration_date |
|-------------|-----------|-----------|---------------------------|---------------|------------|-------------------|
| 1           | Rahul     | Sharma    | rahul.sharma@gmail.com    | +91-9876543210 | Bangalore  | 2023-01-15       |
| 2           | Priya     | Patel     | priya.patel@yahoo.com     | +91-9988776655 | Mumbai     | 2023-02-20       |
| 3           | Amit      | Kumar     | customer3@fleximart.com   | +91-9765432109 | Delhi      | 2023-03-10       |

---

### PRODUCTS Table Sample Data

| product_id | product_name           | category    | price    | stock_quantity |
|------------|------------------------|-------------|----------|----------------|
| 1          | Samsung Galaxy S21     | Electronics | 45999.00 | 150            |
| 2          | Nike Running Shoes     | Fashion     | 3499.00  | 80             |
| 3          | Organic Almonds        | Groceries   | 899.00   | 0              |

---

### ORDERS Table Sample Data

| order_id | customer_id | order_date | total_amount | status    |
|----------|------------|------------|-------------|-----------|
| 1        | 1          | 2024-01-15 | 45999.00    | Completed |
| 2        | 2          | 2024-01-16 | 5998.00     | Completed |
| 3        | 3          | 2024-01-18 | 52999.00    | Pending   |

---

### ORDER_ITEMS Table Sample Data

| order_item_id | order_id | product_id | quantity | unit_price | subtotal  |
|---------------|----------|-----------|----------|-----------|-----------|
| 1             | 1        | 1         | 1        | 45999.00  | 45999.00  |
| 2             | 2        | 2         | 2        | 2999.00   | 5998.00   |
| 3             | 3        | 1         | 1        | 45999.00  | 45999.00  |

---

## Entity Relationship Diagram (ER Diagram Text Format) 

CUSTOMERS │
├─────────────────────────┤
│ PK: customer_id (INT) │
│ first_name (VARCHAR) │
│ last_name (VARCHAR) │
│ email (VARCHAR) │
│ phone (VARCHAR) │
│ city (VARCHAR) │
│ registration_date │
└────────────┬────────────┘
│ 1
│ (customer_id)
│
│ M
┌────┴──────────┐
│ ORDERS │
├───────────────┤
│ PK: order_id │
│ FK: customer_id
│ order_date │
│ total_amount │
│ status │
└────────┬──────┘
│ 1
│ (order_id)
│
│ M
┌────────┴──────────────┐
│ ORDER_ITEMS │
├───────────────────────┤
│ PK: order_item_id │
│ FK: order_id │
│ FK: product_id ◄──┐ │
│ quantity │ │
│ unit_price │ │
│ subtotal │ │
└───────────────────┼───┘
│
│ M
│ (product_id)
│
│ 1
┌───────────────────┐
│ PRODUCTS │
├───────────────────┤
│ PK: product_id │
│ product_name │
│ category │
│ price │
│ stock_quantity │
└───────────────────┘

---

## Database Design Summary

**Tables:** 4 (customers, products, orders, order_items)
**Primary Keys:** 4 (one per table)
**Foreign Keys:** 3 (orders.customer_id, order_items.order_id, order_items.product_id)
**Normalization Level:** 3NF
**Key Constraints:** UNIQUE on email, NOT NULL on critical fields, DEFAULT values on status and stock

This design supports the complete e-commerce workflow while maintaining data integrity and preventing anomalies.

