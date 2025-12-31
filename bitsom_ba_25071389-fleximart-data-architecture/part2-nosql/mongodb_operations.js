// =====================================================
// MongoDB Operations for FlexiMart Products Catalog
// Purpose: Demonstrate MongoDB CRUD and Aggregation
// File: mongodb_operations.js
// =====================================================

// =====================================================
// Operation 1: Load Data into MongoDB 
// =====================================================
// Import the provided JSON file into collection 'products'
// Command to run in MongoDB shell:
// mongoimport --db fleximart --collection products --file products_catalog.json --jsonArray

// OR in Node.js with mongo driver:
// const products = require('./products_catalog.json');
// db.collection('products').insertMany(products);

// Verification - View all imported products:
db.products.find().pretty();

// Expected Result:
// Returns 6 products with all their details, specifications, and reviews
// =====================================================


// =====================================================
// Operation 2: Find Products by Category with Filters 
// =====================================================
// Business Requirement: Find all products in "Electronics" category 
// with price less than 50000, return only name, price, and stock

db.products.find(
  {
    "category": "Electronics",
    "price": { $lt: 50000 }
  },
  {
    "name": 1,
    "price": 1,
    "stock": 1,
    "_id": 0
  }
).pretty();

// Expected Output:
// {
//   "name" : "Sony WH-1000XM5 Headphones",
//   "price" : 29990,
//   "stock" : 200
// }

// Explanation:
// - find() with query conditions filters documents
// - First parameter {} contains conditions: category="Electronics", price < 50000
// - Second parameter specifies fields to return (1 = include, 0 = exclude)
// - Demonstrates: Basic query, comparison operators ($lt), projection
// =====================================================


// =====================================================
// Operation 3: Review Analysis - Products with Average Rating >= 4.0 
// =====================================================
// Business Requirement: Find all products where average rating from reviews is >= 4.0
// Use aggregation to calculate average from reviews array

db.products.aggregate([
  {
    // Stage 1: Unwind reviews array to process each review separately
    $unwind: "$reviews"
  },
  {
    // Stage 2: Group by product and calculate average rating
    $group: {
      _id: "$product_id",
      product_name: { $first: "$name" },
      category: { $first: "$category" },
      avg_rating: { $avg: "$reviews.rating" },
      review_count: { $sum: 1 }
    }
  },
  {
    // Stage 3: Filter only products with rating >= 4.0
    $match: {
      avg_rating: { $gte: 4.0 }
    }
  },
  {
    // Stage 4: Sort by rating descending
    $sort: { avg_rating: -1 }
  }
]).pretty();

// Expected Output:
// {
//   "_id" : "ELEC001",
//   "product_name" : "Samsung Galaxy S21 Ultra",
//   "category" : "Electronics",
//   "avg_rating" : 4.6666666666667,
//   "review_count" : 3
// }
// {
//   "_id" : "ELEC002",
//   "product_name" : "Apple MacBook Pro 14-inch",
//   "category" : "Electronics",
//   "avg_rating" : 5,
//   "review_count" : 2
// }

// Explanation:
// - $unwind: Deconstructs reviews array into separate documents
// - $group: Aggregates documents, calculates avg_rating using $avg operator
// - $match: Filters results where average rating >= 4.0
// - $sort: Orders by rating descending (-1)
// - Demonstrates: Advanced aggregation, array manipulation, filtering
// =====================================================


// =====================================================
// Operation 4: Update Operation - Add New Review to Product 
// =====================================================
// Business Requirement: Add a new review to product "ELEC001"
// New Review: user="U999", rating=4, comment="Good value", date=today

db.products.updateOne(
  {
    "product_id": "ELEC001"
  },
  {
    $push: {
      "reviews": {
        "user_id": "U999",
        "username": "NewUser",
        "rating": 4,
        "comment": "Good value for money",
        "date": new Date().toISOString()
      }
    }
  }
);

// Expected Result:
// { "acknowledged" : true, "modifiedCount" : 1, "upsertedId" : null }

// Verification - Show updated product with new review:
db.products.findOne(
  { "product_id": "ELEC001" },
  { "reviews": 1 }
).pretty();

// Expected Output:
// {
//   "_id" : ObjectId(...),
//   "reviews" : [
//     (existing 3 reviews),
//     {
//       "user_id" : "U999",
//       "username" : "NewUser",
//       "rating" : 4,
//       "comment" : "Good value for money",
//       "date" : "2024-01-01T..."
//     }
//   ]
// }

// Explanation:
// - updateOne(): Updates first matching document
// - $push: Adds new element to array field
// - Demonstrates: Update operations, array insertion, document manipulation
// =====================================================


// =====================================================
// Operation 5: Complex Aggregation - Category Analysis 
// =====================================================
// Business Requirement: Calculate average price by category
// Return: category, avg_price, product_count
// Sort by average price descending

db.products.aggregate([
  {
    // Stage 1: Group by category and calculate statistics
    $group: {
      _id: "$category",                           // Group key
      category_name: { $first: "$category" },     // Get category name
      avg_price: { $avg: "$price" },              // Calculate average price
      product_count: { $sum: 1 },                 // Count products
      min_price: { $min: "$price" },              // Minimum price
      max_price: { $max: "$price" },              // Maximum price
      total_stock: { $sum: "$stock" }             // Total stock across products
    }
  },
  {
    // Stage 2: Sort by average price descending
    $sort: { avg_price: -1 }
  },
  {
    // Stage 3: Project to clean up output
    $project: {
      _id: 0,
      category: "$category_name",
      avg_price: { $round: ["$avg_price", 2] },  // Round to 2 decimals
      product_count: 1,
      min_price: 1,
      max_price: 1,
      total_stock: 1
    }
  }
]).pretty();

// Expected Output:
// {
//   "category" : "Electronics",
//   "avg_price" : 53494.67,
//   "product_count" : 3,
//   "min_price" : 29990,
//   "max_price" : 189999,
//   "total_stock" : 395
// }
// {
//   "category" : "Fashion",
//   "avg_price" : 8247,
//   "product_count" : 2,
//   "min_price" : 3499,
//   "max_price" : 12995,
//   "total_stock" : 205
// }
// {
//   "category" : "Groceries",
//   "avg_price" : 450,
//   "product_count" : 1,
//   "min_price" : 450,
//   "max_price" : 450,
//   "total_stock" : 200
// }



