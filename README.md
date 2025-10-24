# SQL Shop Tutorial 🛍️

A comprehensive SQLite database tutorial with practical examples for an e-commerce shop. Perfect for learning SQL queries, joins, and database operations from beginner to advanced level.

## 📚 What's Inside

This repository contains:

- **Complete SQL SELECT Guide** - Detailed markdown instruction covering all SELECT operations
- **Pre-configured SQLite Database** (`shop.db`) - Ready-to-use shop database with products
- **SQL Scripts** - Collection of practical SQL scripts for various operations
- **Security Examples** - SQL injection prevention with parameterized queries

## 🎯 Features

### Comprehensive SELECT Tutorial (`SQL_SELECT_INSTRUCTION.md`)

- ✅ Basic SELECT operations (columns, DISTINCT, aliases)
- ✅ Filtering with WHERE (comparison, logical operators, LIKE, IN)
- ✅ Sorting with ORDER BY
- ✅ Limiting results with LIMIT and OFFSET
- ✅ Aggregate functions (COUNT, SUM, AVG, MIN, MAX)
- ✅ Grouping with GROUP BY
- ✅ Filtering groups with HAVING
- ✅ Subqueries (in WHERE, SELECT, FROM)
- ✅ JOINs (INNER, LEFT, CROSS, SELF)
- ✅ Relational database design
- ✅ SQL Injection prevention
- ✅ Real-world analytics examples

### Database Schema

**Products Table:**
- id, name, price, category, sku, description

**Customers Table:**
- id, name, email, phone, created_at

**Orders Table:**
- id, customer_id, order_date, total_amount, status

**Order Items Table:**
- id, order_id, product_id, quantity, price

### Ready-to-Use SQL Scripts

| Script | Description |
|--------|-------------|
| `INSERT1_PRODUCT.sql` | Insert a single product |
| `INSERT_N_RANDOM_PRODUCTS_WITH_ID_SQLITE.sql` | Batch insert random products |
| `UPDATE_PRICE_BY_SKU.sql` | Update product price by SKU |
| `DELETE_PRODUCT_BY_ID.sql` | Delete product by ID |
| `CLEAN_PRODUCTS_TABLE.sql` | Clear products table |
| `CREATE_AND_FILL_ORDERS_TABLE.sql` | Create and populate orders |

## 🚀 Getting Started

### Prerequisites

- Python 3.x
- SQLite3 (included with Python)

### Quick Start

1. Clone the repository:
```bash
git clone https://github.com/yourusername/sql-shop-tutorial.git
cd sql-shop-tutorial
```

2. Connect to the database:
```bash
sqlite3 shop.db
```

3. Start querying:
```sql
SELECT * FROM products LIMIT 10;
```

### Using with Python

```python
import sqlite3

# Connect to database
conn = sqlite3.connect('shop.db')
cursor = conn.cursor()

# Execute query with safe parameterization
cursor.execute("SELECT * FROM products WHERE category = ?", ('Electronics',))
products = cursor.fetchall()

for product in products:
    print(product)

conn.close()
```

## 📖 Learning Path

1. **Basics** - Start with simple SELECT queries
2. **Filtering** - Master WHERE and logical operators
3. **Aggregation** - Learn GROUP BY and aggregate functions
4. **Joins** - Understand table relationships and JOIN operations
5. **Advanced** - Practice subqueries and complex analytics
6. **Security** - Always use parameterized queries!

## 🔒 Security Best Practices

Always use parameterized queries to prevent SQL injection:

```python
# ❌ UNSAFE - String concatenation
query = f"SELECT * FROM products WHERE name = '{user_input}'"

# ✅ SAFE - Parameterized query
query = "SELECT * FROM products WHERE name = ?"
cursor.execute(query, (user_input,))
```

## 📝 Documentation

- **[Complete SELECT Guide](SQL_SELECT_INSTRUCTION.md)** - Full tutorial (in Russian)
- **[INSERT Guide](SQL_INSERT_1000_PRODUCTS.md)** - Batch insert examples
- **[UPDATE Guide](SQL_UPDATE_PRODUCTS.md)** - Update operations

## 🛠️ Use Cases

- **Learning SQL** - Perfect for beginners and intermediate learners
- **Teaching** - Use as course material or workshop content
- **Reference** - Quick lookup for SQL syntax and examples
- **Practice** - Ready-to-use database for SQL exercises

## 💡 Example Queries

### Top 5 Most Expensive Products
```sql
SELECT name, price, category 
FROM products 
ORDER BY price DESC 
LIMIT 5;
```

### Products by Category
```sql
SELECT category, COUNT(*) as count, AVG(price) as avg_price
FROM products
GROUP BY category
ORDER BY count DESC;
```

### Customer Orders with Details
```sql
SELECT 
    c.name AS customer,
    o.order_date,
    p.name AS product,
    oi.quantity,
    oi.price
FROM orders o
JOIN customers c ON o.customer_id = c.id
JOIN order_items oi ON o.id = oi.order_id
JOIN products p ON oi.product_id = p.id;
```

## 🤝 Contributing

Contributions are welcome! Feel free to:
- Report bugs
- Suggest new features
- Add more example queries
- Improve documentation
- Translate guides to other languages

## 📄 License

This project is open source and available under the [MIT License](LICENSE).

## 🌟 Acknowledgments

Created as a practical learning resource for SQL database operations using SQLite.

## 📧 Contact

For questions or suggestions, please open an issue in this repository.

---

**Happy Learning! 🎓** Master SQL through hands-on practice with real-world examples.

