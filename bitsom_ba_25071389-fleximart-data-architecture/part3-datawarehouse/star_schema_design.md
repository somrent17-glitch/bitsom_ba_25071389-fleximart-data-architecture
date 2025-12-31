# Star Schema Design Documentation - FlexiMart Data Warehouse

## Section 1: Schema Overview \

### Star Schema Architecture

The star schema consists of one central fact table surrounded by multiple dimension tables, 
creating a star-like structure that optimizes analytical queries.

---

### FACT TABLE: fact_sales

**Grain:** One row per product per order line item
**Business Process:** Sales transactions
**Frequency:** Real-time as orders are placed

**Measures (Numeric Facts - Aggregatable):**
- `quantity_sold` (INT): Number of units sold in this transaction
- `unit_price` (DECIMAL 10,2): Price per unit at time of sale
- `discount_amount` (DECIMAL 10,2): Discount applied to this item
- `total_amount` (DECIMAL 10,2): Final amount = (quantity × unit_price) - discount

**Degenerate Dimensions (Order Reference):**
- `order_id`: Reference to original order

**Foreign Keys (Links to Dimensions):**
- `date_key` → dim_date (when the order was placed)
- `product_key` → dim_product (which product was ordered)
- `customer_key` → dim_customer (who placed the order)

**Sample Structure:**
fact_sales (
sale_key (PK),
date_key (FK),
product_key (FK),
customer_key (FK),
order_id,
quantity_sold,
unit_price,
discount_amount,
total_amount
)

---

### DIMENSION TABLE: dim_date

**Purpose:** Enables time-based analysis and temporal drill-down
**Type:** Conformed Dimension (shared across multiple fact tables)
**Cardinality:** ~1,000-3,000 rows (depends on date range)

**Attributes:**
- `date_key` (INT, PK): Surrogate key in format YYYYMMDD (e.g., 20240115 for Jan 15, 2024)
- `full_date` (DATE): Actual calendar date
- `day_of_week` (VARCHAR 10): Monday, Tuesday, ..., Sunday
- `day_of_month` (INT): 1-31
- `month` (INT): 1-12
- `month_name` (VARCHAR 10): January, February, ..., December
- `quarter` (VARCHAR 2): Q1, Q2, Q3, Q4
- `year` (INT): 2023, 2024, 2025, etc.
- `is_weekend` (BOOLEAN): TRUE if Saturday or Sunday, FALSE otherwise
- `is_holiday` (BOOLEAN): TRUE if national holiday
- `week_number` (INT): Week of year (1-53)

**Sample Data:**
date_key=20240115, full_date=2024-01-15, day_of_week=Monday, month=1, month_name=January,
quarter=Q1, year=2024, is_weekend=0

---

### DIMENSION TABLE: dim_product

**Purpose:** Product-level analysis and categorization
**Type:** Type II Slowly Changing Dimension (tracks historical changes)
**Cardinality:** ~50-100 rows (grows with product catalog)

**Attributes:**
- `product_key` (INT, PK): Surrogate key (auto-increment)
- `product_id` (VARCHAR 20): Business key from source system
- `product_name` (VARCHAR 100): Product description
- `category` (VARCHAR 50): Main category (Electronics, Fashion, Groceries)
- `subcategory` (VARCHAR 50): Detailed category
- `unit_price` (DECIMAL 10,2): Current price
- `is_active` (BOOLEAN): Whether product is currently available
- `effective_date` (DATE): When this version became active
- `end_date` (DATE): When this version ended (NULL for current)

**Sample Data:**
product_key=1, product_id=P001, product_name=Samsung Galaxy S21,
category=Electronics, subcategory=Smartphones, unit_price=45999.00, is_active=1

---

### DIMENSION TABLE: dim_customer

**Purpose:** Customer segmentation and demographic analysis
**Type:** Type I Slowly Changing Dimension (overwrites historical data)
**Cardinality:** ~1,000-10,000 rows

**Attributes:**
- `customer_key` (INT, PK): Surrogate key (auto-increment)
- `customer_id` (VARCHAR 20): Business key from source
- `customer_name` (VARCHAR 100): Full name
- `email` (VARCHAR 100): Email address
- `phone` (VARCHAR 20): Phone number
- `city` (VARCHAR 50): Current city
- `state` (VARCHAR 50): State/Province
- `country` (VARCHAR 50): Country
- `customer_segment` (VARCHAR 20): Segment (High, Medium, Low Value)
- `registration_date` (DATE): When customer joined
- `lifetime_value` (DECIMAL 12,2): Total spending to date

**Sample Data:**
customer_key=1, customer_id=C001, customer_name=Rahul Sharma,
city=Bangalore, customer_segment=High Value

---

## Section 2: Design Decisions 

### Why This Granularity?

**Transaction Line-Item Level Grain:**
We chose one row per order line item (product per order) rather than one row per order because:

1. **Flexibility:** Allows analysis by product AND by customer AND by time
2. **Aggregation:** Can sum quantities and amounts at any level (product, customer, date, category)
3. **Cross-dimensional Analysis:** Can answer "Which products sold best on weekends?" or "Top-selling categories by region?"

If we used one row per order, we'd need to split amounts across products, losing detail.

---

### Why Surrogate Keys?

**Surrogate Keys vs Natural Keys:**
- **Surrogate keys (date_key, product_key, customer_key):** Integer auto-increments
- **Advantages:** 
  - Smaller storage (4 bytes vs 20+ bytes for business keys)
  - Faster joins (integer comparison faster than string matching)
  - Independence from source system changes
  - Supports slowly changing dimensions (Type II)

Business keys are stored as reference attributes but not used for joins.

---

### How This Supports Drill-Down and Roll-Up?

**Drill-Down Example:** Start broad, go specific
Sales by Year (2024: 5M)
→ Sales by Quarter (Q1: 1.2M, Q2: 1.3M, ...)
→ Sales by Month (Jan: 450K, Feb: 380K, ...)
→ Sales by Day (specific dates)

**Roll-Up Example:** Start specific, aggregate upward
Individual transactions
→ Aggregate by product
→ Aggregate by category
→ Aggregate by customer segment

Dimension attributes (year, quarter, month, day_of_week) enable this pivot-table style analysis.

---

## Section 3: Sample Data Flow 

### How Data Flows from OLTP to Data Warehouse

**Source Transaction (OLTP Database):**
Order #101
├─ Customer: "Rahul Sharma" (C001)
├─ Order Date: 2024-01-15
├─ Order Items:
│ └─ Product: "Samsung Galaxy S21" (P001)
│ Quantity: 1
│ Unit Price: 45,999
│ Total: 45,999
└─ Status: Completed

---

**Data Warehouse Representation:**

**1. dim_date insert:**
date_key: 20240115
full_date: 2024-01-15
day_of_week: Monday
month: 1
month_name: January
quarter: Q1
year: 2024
is_weekend: 0

**2. dim_product (already exists or insert if new):**
product_key: 1
product_id: P001
product_name: Samsung Galaxy S21
category: Electronics
subcategory: Smartphones
unit_price: 45999.00
is_active: 1

**3. dim_customer (already exists or insert if new):**
customer_key: 1
customer_id: C001
customer_name: Rahul Sharma
email: rahul.sharma@gmail.com
city: Bangalore
customer_segment: High Value

**4. fact_sales insert:**
sale_key: 1 (auto-increment)
date_key: 20240115 (foreign key)
product_key: 1 (foreign key)
customer_key: 1 (foreign key)
order_id: 101
quantity_sold: 1
unit_price: 45999.00
discount_amount: 0.00
total_amount: 45999.00

---

**BI Tool Query (Aggregates Multiple Fact Rows):**
SELECT
d.month_name,
p.category,
SUM(f.quantity_sold) as total_units,
SUM(f.total_amount) as revenue
FROM fact_sales f
JOIN dim_date d ON f.date_key = d.date_key
JOIN dim_product p ON f.product_key = p.product_key
WHERE d.year = 2024
GROUP BY d.month_name, p.category
ORDER BY d.month, revenue DESC;

This is how dimensional modeling transforms operational data into business insights.

---

## Star Schema Diagram 

┌──────────────────┐
│ dim_date │
├──────────────────┤
│ PK: date_key │
│ full_date │
│ day_of_week │
│ month_name │
│ quarter │
│ year │
│ is_weekend │
└────────┬─────────┘
│ 1
│ (date_key)
│
│ M
┌────┴──────────────┐
│ fact_sales │
├───────────────────┤
│ PK: sale_key │
│ FK: date_key ◄────┘
│ FK: product_key ◄──┐
│ FK: customer_key ◄─┤─┐
│ order_id │ │ │
│ quantity_sold │ │ │
│ unit_price │ │ │
│ total_amount │ │ │
└───────────────────┘ │ │
│ │
┌────────────────┘ │
│ 1 │
│ (product_key) │
│ │
│ M │
┌────┴─────────────┐ │
│ dim_product │ │
├──────────────────┤ │
│ PK: product_key │ │
│ product_id │ │
│ product_name │ │
│ category │ │
│ unit_price │ │
└──────────────────┘ │
│
┌─────────────────┘
│ 1
│ (customer_key)
│
│ M
┌────┴──────────────┐
│ dim_customer │
├───────────────────┤
│ PK: customer_key │
│ customer_id │
│ customer_name │
│ email │
│ city │
│ customer_... │
└───────────────────┘