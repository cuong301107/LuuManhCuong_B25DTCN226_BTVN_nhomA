-- phan D - btvn nhom A - luu manh cuong 

CREATE DATABASE homework;
USE homewwork;

-- D1  tạo bảng 
CREATE TABLE Users (
    user_id      INT PRIMARY KEY AUTO_INCREMENT,
    full_name    VARCHAR(100) NOT NULL,
    email        VARCHAR(100) NOT NULL UNIQUE,
    phone        VARCHAR(20),
    created_at   DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE User_Addresses (
    address_id   INT PRIMARY KEY AUTO_INCREMENT,
    user_id      INT NOT NULL,
    address_line VARCHAR(255) NOT NULL,
    city         VARCHAR(100),
    country      VARCHAR(100),
    is_default   BOOLEAN DEFAULT FALSE,
    created_at   DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES Users(user_id)
);

CREATE TABLE Categories (
    category_id   INT PRIMARY KEY AUTO_INCREMENT,
    category_name VARCHAR(100) NOT NULL,
    parent_id     INT,
    FOREIGN KEY (parent_id) REFERENCES Categories(category_id)
);

CREATE TABLE Products (
    product_id     INT PRIMARY KEY AUTO_INCREMENT,
    product_name   VARCHAR(150) NOT NULL,
    category_id    INT NOT NULL,
    sku            VARCHAR(50) UNIQUE,
    current_price  DECIMAL(12,2) NOT NULL,
    stock_quantity INT NOT NULL DEFAULT 0,
    is_active      BOOLEAN DEFAULT TRUE,
    created_at     DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at     DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (category_id) REFERENCES Categories(category_id)
);

CREATE TABLE Orders (
    order_id            INT PRIMARY KEY AUTO_INCREMENT,
    user_id             INT NOT NULL,
    order_date          DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    status              ENUM('Pending','Paid','Cancelled') NOT NULL DEFAULT 'Pending',
    shipping_full_name  VARCHAR(100) NOT NULL,
    shipping_address    VARCHAR(255) NOT NULL,
    shipping_phone      VARCHAR(20),
    total_money         DECIMAL(14,2) NOT NULL DEFAULT 0,
    created_at          DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES Users(user_id)
);

CREATE TABLE Order_Details (
    order_detail_id INT PRIMARY KEY AUTO_INCREMENT,
    order_id        INT NOT NULL,
    product_id      INT NOT NULL,
    product_name    VARCHAR(150) NOT NULL,
    unit_price      DECIMAL(12,2) NOT NULL,
    quantity        INT NOT NULL,
    line_total      DECIMAL(14,2) NOT NULL,
    FOREIGN KEY (order_id) REFERENCES Orders(order_id),
    FOREIGN KEY (product_id) REFERENCES Products(product_id)
);

CREATE TABLE Inventory_Transactions (
    inventory_txn_id INT PRIMARY KEY AUTO_INCREMENT,
    product_id       INT NOT NULL,
    change_qty       INT NOT NULL,
    reason           VARCHAR(50) NOT NULL,
    order_detail_id  INT,
    created_at       DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (product_id) REFERENCES Products(product_id),
    FOREIGN KEY (order_detail_id) REFERENCES Order_Details(order_detail_id)
);

CREATE TABLE Vouchers (
    voucher_id      INT PRIMARY KEY AUTO_INCREMENT,
    code            VARCHAR(50) NOT NULL UNIQUE,
    discount_type   ENUM('PERCENT','AMOUNT') NOT NULL,
    discount_value  DECIMAL(12,2) NOT NULL,
    min_order_value DECIMAL(12,2) DEFAULT 0,
    max_uses        INT DEFAULT 0,
    start_at        DATETIME NOT NULL,
    end_at          DATETIME NOT NULL,
    created_at      DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE Voucher_Usages (
    voucher_usage_id INT PRIMARY KEY AUTO_INCREMENT,
    voucher_id       INT NOT NULL,
    order_id         INT NOT NULL,
    user_id          INT NOT NULL,
    discount_amount  DECIMAL(12,2) NOT NULL,
    used_at          DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (voucher_id) REFERENCES Vouchers(voucher_id),
    FOREIGN KEY (order_id) REFERENCES Orders(order_id),
    FOREIGN KEY (user_id) REFERENCES Users(user_id)
);

-- D2 Dữ liệu mẫu
-- Users
INSERT INTO Users (full_name, email, phone) VALUES
('Nguyen Van A', 'a@example.com', '0900000001'),
('Tran Thi B', 'b@example.com', '0900000002'),
('Le Van C',   'c@example.com', '0900000003'),
('Pham Thi D', 'd@example.com', '0900000004'),
('Hoang Van E','e@example.com', '0900000005');

-- Categories
INSERT INTO Categories (category_name) VALUES
('Electronics'),
('Books'),
('Fashion');

-- Products
INSERT INTO Products (product_name, category_id, sku, current_price, stock_quantity) VALUES
('Smartphone X', 1, 'SPX-001', 10000000, 100),
('Laptop Y',     1, 'LPY-001', 20000000, 50),
('Headphone Z',  1, 'HPZ-001',  2000000, 200),
('Novel ABC',    2, 'BOK-001',   150000, 300),
('T-Shirt Blue', 3, 'TSB-001',   250000, 150);

-- Orders (giả sử snapshot shipping giống tên user, địa chỉ đơn giản)
INSERT INTO Orders (user_id, order_date, status, shipping_full_name, shipping_address, shipping_phone, total_money)
VALUES
(1, NOW(), 'Paid',      'Nguyen Van A', 'Hanoi', '0900000001', 0),
(2, NOW(), 'Paid',      'Tran Thi B',   'Hanoi', '0900000002', 0),
(3, NOW(), 'Pending',   'Le Van C',     'HCM',   '0900000003', 0),
(1, NOW(), 'Paid',      'Nguyen Van A', 'Hanoi', '0900000001', 0),
(4, NOW(), 'Cancelled', 'Pham Thi D',   'Danang','0900000004', 0);

-- Order_Details (giả sử dùng giá hiện tại làm snapshot)
-- Order 1
INSERT INTO Order_Details (order_id, product_id, product_name, unit_price, quantity, line_total) VALUES
(1, 1, 'Smartphone X', 10000000, 1, 10000000),
(1, 3, 'Headphone Z',   2000000, 2,  4000000);

-- Order 2
INSERT INTO Order_Details (order_id, product_id, product_name, unit_price, quantity, line_total) VALUES
(2, 2, 'Laptop Y',     20000000, 1, 20000000);

-- Order 3
INSERT INTO Order_Details (order_id, product_id, product_name, unit_price, quantity, line_total) VALUES
(3, 4, 'Novel ABC',      150000, 3,   450000),
(3, 5, 'T-Shirt Blue',   250000, 1,   250000);

-- Order 4
INSERT INTO Order_Details (order_id, product_id, product_name, unit_price, quantity, line_total) VALUES
(4, 1, 'Smartphone X', 10000000, 1, 10000000);

-- Order 5 (Cancelled)
INSERT INTO Order_Details (order_id, product_id, product_name, unit_price, quantity, line_total) VALUES
(5, 3, 'Headphone Z',   2000000, 1,  2000000);

-- Cập nhật total_money cho Orders
UPDATE Orders o
JOIN (
    SELECT order_id, SUM(line_total) AS total
    FROM Order_Details
    GROUP BY order_id
) t ON o.order_id = t.order_id
SET o.total_money = t.total;

-- D3 Truy vấn
-- Q1
SELECT
    o.order_id,
    o.order_date,
    u.full_name,
    o.total_money
FROM Orders o
JOIN Users u ON o.user_id = u.user_id;
-- Q2
SELECT p.*
FROM Products p
JOIN Categories c ON p.category_id = c.category_id
WHERE c.category_name = 'Electronics';
-- Q3
SELECT
    user_id,
    full_name,
    email
FROM Users;
-- Q4
SELECT
    SUM(total_money) AS total_revenue
FROM Orders;
-- Q5
SELECT
    p.product_id,
    p.product_name,
    SUM(od.quantity) AS total_quantity
FROM Products p
LEFT JOIN Order_Details od ON p.product_id = od.product_id
GROUP BY p.product_id, p.product_name;
-- Q6
SELECT
    p.product_id,
    p.product_name,
    SUM(od.quantity) AS total_quantity
FROM Products p
JOIN Order_Details od ON p.product_id = od.product_id
GROUP BY p.product_id, p.product_name
ORDER BY total_quantity DESC
LIMIT 1;
-- Q7
SELECT
    o.order_id,
    u.full_name,
    o.total_money,
    SUM(od.quantity) AS total_items
FROM Orders o
JOIN Users u ON o.user_id = u.user_id
JOIN Order_Details od ON o.order_id = od.order_id
GROUP BY o.order_id, u.full_name, o.total_money;
-- Q8 
SELECT
    p.product_id,
    p.product_name
FROM Products p
LEFT JOIN Order_Details od ON p.product_id = od.product_id
WHERE od.product_id IS NULL;
-- Q9
SELECT
    u.user_id,
    u.full_name,
    COUNT(DISTINCT o.order_id) AS order_count
FROM Users u
JOIN Orders o ON u.user_id = o.user_id
GROUP BY u.user_id, u.full_name;
-- Q10
SELECT
    p.product_id,
    p.product_name,
    p.current_price
FROM Products p
WHERE p.current_price > (
    SELECT AVG(current_price) FROM Products
);
-- Q11
SELECT
    u.user_id,
    u.full_name,
    SUM(o.total_money) AS total_spent
FROM Users u
JOIN Orders o ON u.user_id = o.user_id
GROUP BY u.user_id, u.full_name
HAVING total_spent > (
    SELECT AVG(user_total) FROM (
        SELECT SUM(o2.total_money) AS user_total
        FROM Users u2
        JOIN Orders o2 ON u2.user_id = o2.user_id
        GROUP BY u2.user_id
    ) t
);
-- Q12
SELECT
    o.*
FROM Orders o
ORDER BY o.total_money DESC
LIMIT 1;
-- Q13
SELECT
    c.category_id,
    c.category_name,
    SUM(od.line_total) AS total_revenue
FROM Categories c
JOIN Products p ON c.category_id = p.category_id
JOIN Order_Details od ON p.product_id = od.product_id
JOIN Orders o ON od.order_id = o.order_id
GROUP BY c.category_id, c.category_name
ORDER BY total_revenue DESC
LIMIT 1;
-- Q15
SELECT
    u.user_id,
    u.full_name,
    u.email
FROM Users u
LEFT JOIN Orders o ON u.user_id = o.user_id
WHERE o.order_id IS NULL;

