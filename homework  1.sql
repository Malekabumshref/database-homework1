-- Name: Malek Fayez Abumeshrif  |  University ID: 202210677
--  Database Programming - Homework #1

DROP DATABASE IF EXISTS hw1;
CREATE DATABASE hw1;
USE hw1;

CREATE TABLE Customers (
    customer_id INT PRIMARY KEY,
    name VARCHAR(100),
    city VARCHAR(50)
);
CREATE TABLE Orders (
    order_id INT PRIMARY KEY,
    customer_id INT,
    order_date DATE,
    total_amount DECIMAL(10,2)
);
CREATE TABLE Order_Items (
    item_id INT PRIMARY KEY,
    order_id INT,
    product_name VARCHAR(100),
    quantity INT,
    price DECIMAL(10,2)
);

-- Sample data
INSERT INTO Customers VALUES (1,'malek','Amman'),(2,'tolen','Irbid'),(3,'hasan','Zarqa'),(4,'marah','Amman');
INSERT INTO Orders VALUES
 (101,1,'2026-01-05',100.00),(102,1,'2026-02-10',150.00),(103,1,'2026-03-01',80.00),
 (104,2,'2026-02-15',200.00),(105,2,'2026-03-20',60.00),(106,3,'2026-03-25',90.00);
INSERT INTO Order_Items VALUES (1,101,'Laptop',1,100.00),(2,102,'Phone',1,150.00);

-- Q1.1 Total orders per customer
SELECT c.customer_id, c.name, COUNT(o.order_id) AS total_orders
FROM Customers c
LEFT JOIN Orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.name;

-- Q1.2 Customers with more orders than the average
SELECT c.customer_id, c.name, COUNT(o.order_id) AS total_orders
FROM Customers c
JOIN Orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.name
HAVING COUNT(o.order_id) > (
    SELECT AVG(cnt) FROM (
        SELECT COUNT(o2.order_id) AS cnt
        FROM Customers c2
        LEFT JOIN Orders o2 ON c2.customer_id = o2.customer_id
        GROUP BY c2.customer_id
    ) AS t
);

-- Q1.3 Index on Orders.customer_id
CREATE INDEX idx_orders_customer_id ON Orders(customer_id);

-- Q1.4 Transaction with automatic rollback on failure
DROP PROCEDURE IF EXISTS add_order;
DELIMITER //
CREATE PROCEDURE add_order()
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
    END;
    START TRANSACTION;
    INSERT INTO Orders VALUES (107, 4, '2026-04-01', 250.00);
    INSERT INTO Order_Items VALUES (3, 107, 'Tablet', 1, 250.00);
    COMMIT;
END //
DELIMITER ;
CALL add_order();

SELECT * FROM Orders WHERE order_id = 107;
SELECT * FROM Order_Items WHERE order_id = 107;


-- Q1.5 ACID
-- ACID are four rules that make database transactions reliable.
-- Atomicity: a transaction is all or nothing. If one step fails, ROLLBACK
--   cancels everything, like in my add_order procedure.
-- Consistency: the database must follow its rules (like primary keys),
--   so the data stays valid before and after a transaction.
-- Isolation: transactions that run at the same time don't mix with each
--   other, each one works as if it is alone.
-- Durability: after COMMIT, the changes are saved permanently even if
--   the system crashes.


-- Q2 Cumulative sum with a window function
CREATE TABLE demand (day INT, qty INT);
INSERT INTO demand VALUES (1,10),(2,6),(3,21),(4,9),(6,12),(7,18),(8,3),(9,6),(10,23);

SELECT day, qty,
       SUM(qty) OVER (ORDER BY day ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS cumQty
FROM demand;
-- Show the data in all tables
SELECT * FROM Customers;
SELECT * FROM Orders;
SELECT * FROM Order_Items;
SELECT * FROM demand;
