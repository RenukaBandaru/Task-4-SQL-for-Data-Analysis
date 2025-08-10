-- Ecommerce Database Analysis Queries
-- Comprehensive SQL analysis covering all requirements

USE ecommerce_db;

-- ========================================
-- 1. BASIC SELECT QUERIES WITH WHERE, ORDER BY
-- ========================================

-- Query 1: All products with price > $100, ordered by price
SELECT product_id, product_name, price, stock_quantity
FROM products 
WHERE price > 100.00 
ORDER BY price DESC;

-- Query 2: Customers from specific cities
SELECT customer_id, CONCAT(first_name, ' ', last_name) AS full_name, email, city
FROM customers 
WHERE city IN ('New York', 'Los Angeles', 'Chicago')
ORDER BY city, last_name;

-- Query 3: Recent orders (last 10 days from Feb 10, 2024)
SELECT order_id, customer_id, order_date, total_amount, status
FROM orders 
WHERE order_date >= '2024-02-01'
ORDER BY order_date DESC;

-- ========================================
-- 2. GROUP BY QUERIES WITH AGGREGATE FUNCTIONS
-- ========================================

-- Query 4: Sales summary by category
SELECT 
    c.category_name,
    COUNT(oi.order_item_id) AS total_items_sold,
    SUM(oi.quantity * oi.unit_price) AS total_revenue,
    AVG(oi.unit_price) AS avg_price,
    MAX(oi.unit_price) AS max_price,
    MIN(oi.unit_price) AS min_price
FROM categories c
JOIN products p ON c.category_id = p.category_id
JOIN order_items oi ON p.product_id = oi.product_id
GROUP BY c.category_id, c.category_name
ORDER BY total_revenue DESC;

-- Query 5: Customer order statistics
SELECT 
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    COUNT(o.order_id) AS total_orders,
    SUM(o.total_amount) AS total_spent,
    AVG(o.total_amount) AS avg_order_value,
    MAX(o.order_date) AS last_order_date
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name
HAVING total_orders > 0
ORDER BY total_spent DESC;

-- Query 6: Monthly sales analysis
SELECT 
    YEAR(order_date) AS year,
    MONTH(order_date) AS month,
    COUNT(order_id) AS total_orders,
    SUM(total_amount) AS monthly_revenue,
    AVG(total_amount) AS avg_order_value
FROM orders
GROUP BY YEAR(order_date), MONTH(order_date)
ORDER BY year, month;

-- ========================================
-- 3. JOIN QUERIES (INNER, LEFT, RIGHT)
-- ========================================

-- Query 7: INNER JOIN - Products with their categories and order details
SELECT 
    p.product_name,
    c.category_name,
    p.price,
    oi.quantity,
    oi.unit_price,
    (oi.quantity * oi.unit_price) AS line_total
FROM products p
INNER JOIN categories c ON p.category_id = c.category_id
INNER JOIN order_items oi ON p.product_id = oi.product_id
ORDER BY p.product_name;

-- Query 8: LEFT JOIN - All customers with their order count (including those with no orders)
SELECT 
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    c.email,
    c.city,
    COUNT(o.order_id) AS order_count,
    COALESCE(SUM(o.total_amount), 0) AS total_spent
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name, c.email, c.city
ORDER BY order_count DESC, total_spent DESC;

-- Query 9: RIGHT JOIN - All products with order information (including unordered products)
SELECT 
    p.product_id,
    p.product_name,
    p.price,
    p.stock_quantity,
    COUNT(oi.order_item_id) AS times_ordered,
    COALESCE(SUM(oi.quantity), 0) AS total_quantity_sold
FROM order_items oi
RIGHT JOIN products p ON oi.product_id = p.product_id
GROUP BY p.product_id, p.product_name, p.price, p.stock_quantity
ORDER BY times_ordered DESC;

-- ========================================
-- 4. SUBQUERIES
-- ========================================

-- Query 10: Products with above-average prices
SELECT product_id, product_name, price
FROM products
WHERE price > (SELECT AVG(price) FROM products)
ORDER BY price DESC;

-- Query 11: Customers who spent more than average
SELECT 
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    (SELECT SUM(total_amount) FROM orders WHERE customer_id = c.customer_id) AS total_spent
FROM customers c
WHERE (SELECT SUM(total_amount) FROM orders WHERE customer_id = c.customer_id) > 
      (SELECT AVG(total_amount) FROM orders)
ORDER BY total_spent DESC;

-- Query 12: Top-selling products (correlated subquery)
SELECT 
    p.product_id,
    p.product_name,
    p.price,
    (SELECT SUM(oi.quantity) 
     FROM order_items oi 
     WHERE oi.product_id = p.product_id) AS total_sold
FROM products p
WHERE (SELECT SUM(oi.quantity) 
       FROM order_items oi 
       WHERE oi.product_id = p.product_id) >= 2
ORDER BY total_sold DESC;

-- Query 13: Categories with products above average category price
SELECT DISTINCT c.category_name
FROM categories c
WHERE EXISTS (
    SELECT 1 FROM products p 
    WHERE p.category_id = c.category_id 
    AND p.price > (
        SELECT AVG(p2.price) 
        FROM products p2 
        WHERE p2.category_id = c.category_id
    )
);

-- ========================================
-- 5. ADVANCED ANALYTICS QUERIES
-- ========================================

-- Query 14: Customer lifetime value analysis
SELECT 
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    c.registration_date,
    COUNT(o.order_id) AS total_orders,
    SUM(o.total_amount) AS lifetime_value,
    AVG(o.total_amount) AS avg_order_value,
    DATEDIFF(CURDATE(), c.registration_date) AS days_as_customer,
    CASE 
        WHEN SUM(o.total_amount) > 1000 THEN 'High Value'
        WHEN SUM(o.total_amount) > 500 THEN 'Medium Value'
        ELSE 'Low Value'
    END AS customer_segment
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name, c.registration_date
ORDER BY lifetime_value DESC;

-- Query 15: Product performance analysis
SELECT 
    p.product_id,
    p.product_name,
    c.category_name,
    p.price,
    p.stock_quantity,
    COALESCE(SUM(oi.quantity), 0) AS total_sold,
    COALESCE(SUM(oi.quantity * oi.unit_price), 0) AS total_revenue,
    CASE 
        WHEN COALESCE(SUM(oi.quantity), 0) = 0 THEN 'No Sales'
        WHEN COALESCE(SUM(oi.quantity), 0) < 2 THEN 'Low Sales'
        WHEN COALESCE(SUM(oi.quantity), 0) < 5 THEN 'Medium Sales'
        ELSE 'High Sales'
    END AS sales_performance
FROM products p
JOIN categories c ON p.category_id = c.category_id
LEFT JOIN order_items oi ON p.product_id = oi.product_id
GROUP BY p.product_id, p.product_name, c.category_name, p.price, p.stock_quantity
ORDER BY total_revenue DESC;

-- ========================================
-- 6. WINDOW FUNCTIONS (Advanced)
-- ========================================

-- Query 16: Ranking customers by total spending
SELECT 
    customer_id,
    CONCAT(first_name, ' ', last_name) AS customer_name,
    total_spent,
    RANK() OVER (ORDER BY total_spent DESC) AS spending_rank,
    DENSE_RANK() OVER (ORDER BY total_spent DESC) AS dense_rank,
    ROW_NUMBER() OVER (ORDER BY total_spent DESC) AS row_num
FROM (
    SELECT 
        c.customer_id,
        c.first_name,
        c.last_name,
        COALESCE(SUM(o.total_amount), 0) AS total_spent
    FROM customers c
    LEFT JOIN orders o ON c.customer_id = o.customer_id
    GROUP BY c.customer_id, c.first_name, c.last_name
) customer_spending
ORDER BY spending_rank;

-- Query 17: Running total of daily sales
SELECT 
    order_date,
    COUNT(order_id) AS daily_orders,
    SUM(total_amount) AS daily_revenue,
    SUM(SUM(total_amount)) OVER (ORDER BY order_date) AS running_total
FROM orders
GROUP BY order_date
ORDER BY order_date;