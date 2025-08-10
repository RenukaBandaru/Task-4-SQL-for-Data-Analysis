-- Views and Query Optimization
-- Creating views for analysis and adding indexes for performance

USE ecommerce_db;

-- ========================================
-- CREATING VIEWS FOR ANALYSIS
-- ========================================

-- View 1: Customer Summary View
CREATE OR REPLACE VIEW customer_summary AS
SELECT 
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS full_name,
    c.email,
    c.city,
    c.country,
    c.registration_date,
    COUNT(o.order_id) AS total_orders,
    COALESCE(SUM(o.total_amount), 0) AS total_spent,
    COALESCE(AVG(o.total_amount), 0) AS avg_order_value,
    MAX(o.order_date) AS last_order_date,
    CASE 
        WHEN COALESCE(SUM(o.total_amount), 0) > 1000 THEN 'High Value'
        WHEN COALESCE(SUM(o.total_amount), 0) > 500 THEN 'Medium Value'
        ELSE 'Low Value'
    END AS customer_segment
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name, c.email, c.city, c.country, c.registration_date;

-- View 2: Product Performance View
CREATE OR REPLACE VIEW product_performance AS
SELECT 
    p.product_id,
    p.product_name,
    c.category_name,
    p.price,
    p.stock_quantity,
    COALESCE(SUM(oi.quantity), 0) AS total_sold,
    COALESCE(SUM(oi.quantity * oi.unit_price), 0) AS total_revenue,
    COALESCE(COUNT(DISTINCT oi.order_id), 0) AS orders_count,
    CASE 
        WHEN COALESCE(SUM(oi.quantity), 0) = 0 THEN 'No Sales'
        WHEN COALESCE(SUM(oi.quantity), 0) < 2 THEN 'Low Sales'
        WHEN COALESCE(SUM(oi.quantity), 0) < 5 THEN 'Medium Sales'
        ELSE 'High Sales'
    END AS sales_performance
FROM products p
JOIN categories c ON p.category_id = c.category_id
LEFT JOIN order_items oi ON p.product_id = oi.product_id
GROUP BY p.product_id, p.product_name, c.category_name, p.price, p.stock_quantity;

-- View 3: Sales Summary View
CREATE OR REPLACE VIEW sales_summary AS
SELECT 
    o.order_id,
    o.order_date,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    c.city,
    o.total_amount,
    o.status,
    COUNT(oi.order_item_id) AS items_count,
    SUM(oi.quantity) AS total_quantity
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
LEFT JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY o.order_id, o.order_date, c.first_name, c.last_name, c.city, o.total_amount, o.status;

-- View 4: Category Performance View
CREATE OR REPLACE VIEW category_performance AS
SELECT 
    c.category_id,
    c.category_name,
    COUNT(p.product_id) AS products_count,
    AVG(p.price) AS avg_product_price,
    COALESCE(SUM(oi.quantity), 0) AS total_items_sold,
    COALESCE(SUM(oi.quantity * oi.unit_price), 0) AS total_revenue,
    COALESCE(COUNT(DISTINCT oi.order_id), 0) AS orders_count
FROM categories c
LEFT JOIN products p ON c.category_id = p.category_id
LEFT JOIN order_items oi ON p.product_id = oi.product_id
GROUP BY c.category_id, c.category_name;

-- ========================================
-- USING VIEWS FOR ANALYSIS
-- ========================================

-- Query using Customer Summary View
SELECT * FROM customer_summary 
WHERE customer_segment = 'High Value' 
ORDER BY total_spent DESC;

-- Query using Product Performance View
SELECT * FROM product_performance 
WHERE sales_performance IN ('High Sales', 'Medium Sales')
ORDER BY total_revenue DESC;

-- Query using Sales Summary View
SELECT 
    customer_name,
    city,
    COUNT(*) as order_count,
    SUM(total_amount) as total_spent
FROM sales_summary 
WHERE order_date >= '2024-02-01'
GROUP BY customer_name, city
ORDER BY total_spent DESC;

-- Query using Category Performance View
SELECT * FROM category_performance 
ORDER BY total_revenue DESC;

-- ========================================
-- QUERY OPTIMIZATION WITH INDEXES
-- ========================================

-- Show current indexes
SHOW INDEX FROM customers;
SHOW INDEX FROM products;
SHOW INDEX FROM orders;
SHOW INDEX FROM order_items;

-- Create indexes for better performance
-- Index on customer email for faster lookups
CREATE INDEX idx_customer_email ON customers(email);

-- Index on customer city for geographic queries
CREATE INDEX idx_customer_city ON customers(city);

-- Index on product price for price-based queries
CREATE INDEX idx_product_price ON products(price);

-- Index on product category for category-based queries
CREATE INDEX idx_product_category ON products(category_id);

-- Index on order date for date-based queries
CREATE INDEX idx_order_date ON orders(order_date);

-- Index on order status for status-based queries
CREATE INDEX idx_order_status ON orders(status);

-- Composite index on order_items for join operations
CREATE INDEX idx_order_items_composite ON order_items(order_id, product_id);

-- ========================================
-- PERFORMANCE COMPARISON QUERIES
-- ========================================

-- Before and after index comparison
-- Query 1: Find customers by email (benefits from idx_customer_email)
EXPLAIN SELECT * FROM customers WHERE email = 'john.doe@email.com';

-- Query 2: Find products by price range (benefits from idx_product_price)
EXPLAIN SELECT * FROM products WHERE price BETWEEN 100 AND 500;

-- Query 3: Find orders by date range (benefits from idx_order_date)
EXPLAIN SELECT * FROM orders WHERE order_date >= '2024-02-01';

-- Query 4: Complex join query (benefits from multiple indexes)
EXPLAIN SELECT 
    c.first_name, c.last_name, o.order_date, p.product_name, oi.quantity
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
JOIN products p ON oi.product_id = p.product_id
WHERE o.order_date >= '2024-02-01' AND p.price > 100;

-- ========================================
-- ADDITIONAL OPTIMIZATION TECHNIQUES
-- ========================================

-- Query optimization example: Using LIMIT for large result sets
SELECT * FROM customer_summary 
ORDER BY total_spent DESC 
LIMIT 10;

-- Using EXISTS instead of IN for better performance
SELECT c.customer_id, c.first_name, c.last_name
FROM customers c
WHERE EXISTS (
    SELECT 1 FROM orders o 
    WHERE o.customer_id = c.customer_id 
    AND o.total_amount > 500
);

-- Using UNION for combining results efficiently
SELECT 'High Value' as segment, COUNT(*) as count
FROM customer_summary WHERE customer_segment = 'High Value'
UNION
SELECT 'Medium Value' as segment, COUNT(*) as count
FROM customer_summary WHERE customer_segment = 'Medium Value'
UNION
SELECT 'Low Value' as segment, COUNT(*) as count
FROM customer_summary WHERE customer_segment = 'Low Value';

-- ========================================
-- CLEANUP COMMANDS (Optional)
-- ========================================

-- To drop views if needed:
-- DROP VIEW IF EXISTS customer_summary;
-- DROP VIEW IF EXISTS product_performance;
-- DROP VIEW IF EXISTS sales_summary;
-- DROP VIEW IF EXISTS category_performance;

-- To drop indexes if needed:
-- DROP INDEX idx_customer_email ON customers;
-- DROP INDEX idx_customer_city ON customers;
-- DROP INDEX idx_product_price ON products;
-- DROP INDEX idx_product_category ON products;
-- DROP INDEX idx_order_date ON orders;
-- DROP INDEX idx_order_status ON orders;
-- DROP INDEX idx_order_items_composite ON order_items;