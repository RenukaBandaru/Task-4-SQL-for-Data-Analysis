-- Ecommerce Database Setup
-- Creating database and tables with sample data

CREATE DATABASE IF NOT EXISTS ecommerce_db;
USE ecommerce_db;

-- Drop tables if they exist (for clean setup)
DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS categories;
DROP TABLE IF EXISTS customers;

-- Create Categories table
CREATE TABLE categories (
    category_id INT PRIMARY KEY AUTO_INCREMENT,
    category_name VARCHAR(100) NOT NULL,
    description TEXT
);

-- Create Products table
CREATE TABLE products (
    product_id INT PRIMARY KEY AUTO_INCREMENT,
    product_name VARCHAR(200) NOT NULL,
    category_id INT,
    price DECIMAL(10,2) NOT NULL,
    stock_quantity INT DEFAULT 0,
    created_date DATE,
    FOREIGN KEY (category_id) REFERENCES categories(category_id)
);

-- Create Customers table
CREATE TABLE customers (
    customer_id INT PRIMARY KEY AUTO_INCREMENT,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    phone VARCHAR(20),
    city VARCHAR(50),
    country VARCHAR(50),
    registration_date DATE
);

-- Create Orders table
CREATE TABLE orders (
    order_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT,
    order_date DATE NOT NULL,
    total_amount DECIMAL(10,2),
    status VARCHAR(20) DEFAULT 'Pending',
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

-- Create Order Items table
CREATE TABLE order_items (
    order_item_id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT,
    product_id INT,
    quantity INT NOT NULL,
    unit_price DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

-- Insert sample data
INSERT INTO categories (category_name, description) VALUES
('Electronics', 'Electronic devices and gadgets'),
('Clothing', 'Apparel and fashion items'),
('Books', 'Books and educational materials'),
('Home & Garden', 'Home improvement and garden supplies'),
('Sports', 'Sports equipment and accessories');

INSERT INTO products (product_name, category_id, price, stock_quantity, created_date) VALUES
('Smartphone X1', 1, 699.99, 50, '2024-01-15'),
('Laptop Pro', 1, 1299.99, 25, '2024-01-20'),
('Wireless Headphones', 1, 199.99, 100, '2024-02-01'),
('Cotton T-Shirt', 2, 29.99, 200, '2024-01-10'),
('Jeans Classic', 2, 79.99, 150, '2024-01-25'),
('Programming Book', 3, 49.99, 75, '2024-02-05'),
('Garden Tools Set', 4, 89.99, 40, '2024-01-30'),
('Tennis Racket', 5, 129.99, 30, '2024-02-10'),
('Running Shoes', 5, 119.99, 80, '2024-02-15'),
('Smart Watch', 1, 299.99, 60, '2024-02-20');

INSERT INTO customers (first_name, last_name, email, phone, city, country, registration_date) VALUES
('John', 'Doe', 'john.doe@email.com', '555-0101', 'New York', 'USA', '2024-01-05'),
('Jane', 'Smith', 'jane.smith@email.com', '555-0102', 'Los Angeles', 'USA', '2024-01-10'),
('Mike', 'Johnson', 'mike.johnson@email.com', '555-0103', 'Chicago', 'USA', '2024-01-15'),
('Sarah', 'Wilson', 'sarah.wilson@email.com', '555-0104', 'Houston', 'USA', '2024-01-20'),
('David', 'Brown', 'david.brown@email.com', '555-0105', 'Phoenix', 'USA', '2024-01-25'),
('Lisa', 'Davis', 'lisa.davis@email.com', '555-0106', 'Philadelphia', 'USA', '2024-02-01'),
('Tom', 'Miller', 'tom.miller@email.com', '555-0107', 'San Antonio', 'USA', '2024-02-05'),
('Amy', 'Garcia', 'amy.garcia@email.com', '555-0108', 'San Diego', 'USA', '2024-02-10');

INSERT INTO orders (customer_id, order_date, total_amount, status) VALUES
(1, '2024-02-01', 729.98, 'Completed'),
(2, '2024-02-02', 1299.99, 'Completed'),
(3, '2024-02-03', 259.97, 'Completed'),
(4, '2024-02-04', 109.98, 'Pending'),
(5, '2024-02-05', 89.99, 'Completed'),
(1, '2024-02-06', 199.99, 'Completed'),
(6, '2024-02-07', 179.98, 'Shipped'),
(7, '2024-02-08', 299.99, 'Completed'),
(8, '2024-02-09', 249.98, 'Pending'),
(2, '2024-02-10', 449.97, 'Completed');

INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES
(1, 1, 1, 699.99), (1, 4, 1, 29.99),
(2, 2, 1, 1299.99),
(3, 3, 1, 199.99), (3, 4, 2, 29.99),
(4, 5, 1, 79.99), (4, 4, 1, 29.99),
(5, 7, 1, 89.99),
(6, 3, 1, 199.99),
(7, 6, 2, 49.99), (7, 5, 1, 79.99),
(8, 10, 1, 299.99),
(9, 8, 1, 129.99), (9, 9, 1, 119.99),
(10, 1, 1, 699.99), (10, 6, 3, 49.99), (10, 3, 1, 199.99);