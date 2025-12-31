# NoSQL Database Analysis - FlexiMart

## Problem Statement
FlexiMart wants to expand its product catalog to include highly diverse products with varying attributes. 
Current relational database struggles with products having different specifications. This analysis 
evaluates whether MongoDB (NoSQL) would be a better choice.

---

## Section A: Limitations of RDBMS 

### Why Relational Database Struggles with Diverse Products

The current MySQL relational database design assumes a fixed schema where all products have identical attributes. 
This becomes problematic as FlexiMart expands:

**1. Schema Rigidity:**
In our current products table, we have fixed columns: product_name, category, price, stock_quantity. 
A laptop product needs attributes like RAM, processor, storage, screen_size. A shoe product needs size, 
color, material. A smartphone needs camera specs, battery, processor. With RDBMS, we cannot add different 
attributes per product type without:
- Creating separate tables for each product type (laptops, shoes, phones)
- Using NULL values for irrelevant attributes (wasteful storage)
- Creating a complex EAV (Entity-Attribute-Value) model (difficult to query)

**2. Frequent Schema Changes:**
Every time FlexiMart adds a new product type with unique specifications, we must ALTER TABLE, migrate data, 
and update application code. This is expensive and causes downtime.

**3. Nested Data Problems:**
Customer reviews with nested comments, ratings, dates are difficult to store in relational tables. 
We'd need separate review tables with complex joins.

**4. Scalability Issues:**
As product types multiply, the schema becomes increasingly complex. Joins become expensive, 
and querying performance degrades.

**Conclusion:** Traditional RDBMS requires predefined schemas and struggles with unstructured, 
diverse data. For a rapidly evolving e-commerce catalog, this rigidity is a limitation.

---

## Section B: NoSQL (MongoDB) Benefits 

### How MongoDB Solves FlexiMart's Product Catalog Challenge

**1. Flexible Schema (Document Model):**
MongoDB stores data as JSON documents. Each product can have different attributes:

{
"product_id": "ELEC001",
"name": "Samsung Galaxy S21",
"category": "Electronics",
"price": 79999,
"specifications": {
"ram": "12GB",
"storage": "256GB",
"processor": "Exynos 2100",
"camera": "108MP + 12MP + 10MP",
"battery": "5000mAh"
}
}

{
"product_id": "FASH001",
"name": "Levi's Jeans",
"category": "Fashion",
"price": 3499,
"specifications": {
"size": "32",
"material": "98% Cotton, 2% Elastane",
"color": "Dark Blue",
"fit": "Slim"
}
}

Each document can have different structure. No schema migrations needed.

**2. Embedded Documents:**
Reviews, ratings, comments are embedded directly within products:

"reviews": [
{
"user": "U001",
"rating": 5,
"comment": "Excellent phone!",
"date": "2024-01-15"
}
]

No complex joins required for related data.

**3. Horizontal Scalability:**
MongoDB scales easily across multiple servers. Perfect for growing catalogs.

**4. Fast Queries:**
Retrieving a complete product with all specifications and reviews is a single document fetch, 
not multiple joins.

**Conclusion:** MongoDB's flexible schema, embedded documents, and scalability make it ideal 
for diverse product catalogs where attributes vary significantly.

---

## Section C: Trade-offs - MongoDB Disadvantages 

### Two Key Disadvantages of MongoDB vs MySQL

**1. No ACID Transactions (Traditional):**
While MongoDB now supports transactions, traditional MongoDB lacked guaranteed transaction support 
across multiple documents. This matters for e-commerce when we need to ensure:
- Inventory decreases when order is placed
- Payment is processed atomically with order creation
- No partial orders are created

If these operations fail partway, data inconsistency can occur. MySQL's ACID guarantees prevent this.

**2. No Referential Integrity:**
MongoDB doesn't enforce foreign key constraints automatically. In our relational database, 
if we delete a customer, the database prevents orphaned orders. In MongoDB, we must manually 
handle this in application code, which is error-prone and requires careful development practices.

These trade-offs are acceptable for product catalogs but important for transactional data.

---

## Conclusion

**When to Use MongoDB:** Flexible schemas, diverse attributes, embedded documents, rapid prototyping
**When to Use MySQL:** Strict data consistency, ACID transactions, complex joins, established schema

**For FlexiMart:** 
- Use **MongoDB** for the product catalog (diverse products, different specs)
- Keep **MySQL** for orders/customers/transactions (need consistency)
