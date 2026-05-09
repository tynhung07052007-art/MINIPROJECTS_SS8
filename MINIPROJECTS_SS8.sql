CREATE DATABASE SalesManagements;
USE SalesManagements;

CREATE TABLE Customer (
    CustomerID INT PRIMARY KEY AUTO_INCREMENT,
    FullName VARCHAR(100) NOT NULL,
    Gender CHAR(1) NOT NULL CHECK (Gender IN ('M','F')),
    Email VARCHAR(100) UNIQUE,
    BirthDate DATE NOT NULL
);

CREATE TABLE Category (
    CategoryID INT PRIMARY KEY AUTO_INCREMENT,
    CategoryName VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE Product (
    ProductID INT PRIMARY KEY AUTO_INCREMENT,
    ProductName VARCHAR(100) NOT NULL,
    Price DECIMAL(10,2) NOT NULL CHECK (Price > 0),
    CategoryID INT NOT NULL,
    FOREIGN KEY (CategoryID) REFERENCES Category(CategoryID)
);

CREATE TABLE `Order` (
    OrderID INT PRIMARY KEY AUTO_INCREMENT,
    CustomerID INT NOT NULL,
    OrderDate DATE NOT NULL,
    Status VARCHAR(20) DEFAULT 'Pending',
    FOREIGN KEY (CustomerID) REFERENCES Customer(CustomerID)
);

CREATE TABLE Order_Detail (
    OrderDetailID INT PRIMARY KEY AUTO_INCREMENT,
    OrderID INT NOT NULL,
    ProductID INT NOT NULL,
    Quantity INT NOT NULL CHECK (Quantity > 0),
    FOREIGN KEY (OrderID) REFERENCES `Order`(OrderID),
    FOREIGN KEY (ProductID) REFERENCES Product(ProductID)
);

-- Nhập dữ liệu mẫu
INSERT INTO Customer (FullName, Gender, Email, BirthDate)
VALUES ('Nguyen Van A','M','a@gmail.com','1995-05-10'),
       ('Tran Thi B','F','b@gmail.com','2000-03-20'),
       ('Le Van C','M','c@gmail.com','1998-07-15'),
       ('Pham Thi D','F','d@gmail.com','1992-11-01'),
       ('Hoang Van E','M','e@gmail.com','1989-01-25');

INSERT INTO Category (CategoryName)
VALUES ('Điện tử'),('Thời trang'),('Gia dụng'),('Thực phẩm'),('Sách');

INSERT INTO Product (ProductName, Price, CategoryID)
VALUES ('Laptop',15000000,1),
       ('Smartphone',10000000,1),
       ('Áo sơ mi',300000,2),
       ('Nồi cơm điện',1200000,3),
       ('Tiểu thuyết',150000,5);

INSERT INTO `Order` (CustomerID, OrderDate, Status)
VALUES (1,'2024-01-10','Completed'),
       (2,'2024-02-15','Completed'),
       (3,'2024-03-20','Pending'),
       (4,'2024-04-05','Cancelled'),
       (5,'2024-05-12','Completed');

INSERT INTO Order_Detail (OrderID, ProductID, Quantity)
VALUES (1,1,1),(1,3,2),(2,2,1),(3,4,1),(5,5,3);

-- Cập nhật dữ liệu
UPDATE Product SET Price = 16000000 WHERE ProductID = 1;
UPDATE Customer SET Email = 'new_email@gmail.com' WHERE CustomerID = 2;

-- Xóa dữ liệu
DELETE FROM Order_Detail WHERE OrderDetailID = 10;
DELETE FROM `Order` WHERE OrderID = 4 AND Status = 'Cancelled';

-- Truy vấn dữ liệu nâng cao
SELECT FullName AS HoTen,
       Email,
       CASE Gender WHEN 'M' THEN 'Nam' ELSE 'Nữ' END AS GioiTinh
FROM Customer;

SELECT FullName, YEAR(NOW()) - YEAR(BirthDate) AS Tuoi
FROM Customer
ORDER BY Tuoi ASC
LIMIT 3;

SELECT o.OrderID, o.OrderDate, c.FullName
FROM `Order` o
INNER JOIN Customer c ON o.CustomerID = c.CustomerID;

SELECT c.CategoryName, COUNT(p.ProductID) AS SoLuongSP
FROM Product p
JOIN Category c ON p.CategoryID = c.CategoryID
GROUP BY c.CategoryName
HAVING COUNT(p.ProductID) >= 2;

SELECT ProductName, Price
FROM Product
WHERE Price > (SELECT AVG(Price) FROM Product);

SELECT FullName, Email
FROM Customer
WHERE CustomerID NOT IN (SELECT CustomerID FROM `Order`);

SELECT c.CategoryName, SUM(od.Quantity * p.Price) AS DoanhThu
FROM Order_Detail od
JOIN Product p ON od.ProductID = p.ProductID
JOIN Category c ON p.CategoryID = c.CategoryID
GROUP BY c.CategoryName
HAVING SUM(od.Quantity * p.Price) >
       1.2 * (SELECT AVG(TongDT) 
              FROM (SELECT SUM(od2.Quantity * p2.Price) AS TongDT
                    FROM Order_Detail od2
                    JOIN Product p2 ON od2.ProductID = p2.ProductID
                    GROUP BY p2.CategoryID) AS Sub);

SELECT p.ProductName, p.Price, c.CategoryName
FROM Product p
WHERE p.Price = (SELECT MAX(p2.Price)
                 FROM Product p2
                 WHERE p2.CategoryID = p.CategoryID);

SELECT FullName
FROM Customer
WHERE CustomerID IN (
    SELECT o.CustomerID
    FROM `Order` o
    WHERE o.OrderID IN (
        SELECT od.OrderID
        FROM Order_Detail od
        WHERE od.ProductID IN (
            SELECT p.ProductID
            FROM Product p
            JOIN Category c ON p.CategoryID = c.CategoryID
            WHERE c.CategoryName = 'Điện tử'
        )
    )
);
