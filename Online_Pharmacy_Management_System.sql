-- Online Pharmacy Management System
-- MySQL 8.0+
-- Based on the 11-table relational design in the project report (Phase 2).
-- Run this script in MySQL Workbench or the MySQL command line.

CREATE DATABASE IF NOT EXISTS Online_Pharmacy_Management_System;
USE Online_Pharmacy_Management_System;

-- Drop child tables first so the script can be re-run.
DROP VIEW IF EXISTS Order_Item_Details;
DROP TABLE IF EXISTS Payment;
DROP TABLE IF EXISTS Order_Prescription;
DROP TABLE IF EXISTS Prescription;
DROP TABLE IF EXISTS Order_Item;
DROP TABLE IF EXISTS Orders;
DROP TABLE IF EXISTS Supplier_Medicine;
DROP TABLE IF EXISTS Medicine;
DROP TABLE IF EXISTS Pharmacy;
DROP TABLE IF EXISTS Supplier;
DROP TABLE IF EXISTS Category;
DROP TABLE IF EXISTS Customer;

-- 1. Customer
CREATE TABLE Customer (
    Customer_ID INT PRIMARY KEY AUTO_INCREMENT,
    Customer_Name VARCHAR(100) NOT NULL,
    Email VARCHAR(100) NOT NULL UNIQUE,
    Phone VARCHAR(15) NOT NULL,
    Address VARCHAR(255) NOT NULL
) ENGINE=InnoDB;

-- 2. Category
CREATE TABLE Category (
    Category_ID INT PRIMARY KEY AUTO_INCREMENT,
    Category_Name VARCHAR(100) NOT NULL UNIQUE,
    Description VARCHAR(255)
) ENGINE=InnoDB;

-- 3. Supplier
CREATE TABLE Supplier (
    Supplier_ID INT PRIMARY KEY AUTO_INCREMENT,
    Supplier_Name VARCHAR(100) NOT NULL,
    Contact_Number VARCHAR(15) NOT NULL,
    Email VARCHAR(100) UNIQUE,
    Address VARCHAR(255)
) ENGINE=InnoDB;

-- 4. Pharmacy
CREATE TABLE Pharmacy (
    Pharmacy_ID INT PRIMARY KEY AUTO_INCREMENT,
    Pharmacy_Name VARCHAR(100) NOT NULL,
    Phone VARCHAR(15) NOT NULL,
    Email VARCHAR(100) NOT NULL UNIQUE,
    Address VARCHAR(255) NOT NULL,
    Operating_Hours VARCHAR(50)
) ENGINE=InnoDB;

-- 5. Medicine
CREATE TABLE Medicine (
    Medicine_ID INT PRIMARY KEY AUTO_INCREMENT,
    Medicine_Name VARCHAR(150) NOT NULL,
    Manufacturer VARCHAR(100) NOT NULL,
    Description VARCHAR(255),
    Dosage VARCHAR(50),
    Price DECIMAL(10,2) NOT NULL,
    Prescription_Required BOOLEAN NOT NULL DEFAULT FALSE,
    Category_ID INT NOT NULL,
    CONSTRAINT chk_medicine_price CHECK (Price > 0),
    CONSTRAINT fk_medicine_category
        FOREIGN KEY (Category_ID) REFERENCES Category(Category_ID)
) ENGINE=InnoDB;

-- 6. Supplier_Medicine: resolves Supplier-Medicine M:N relationship
CREATE TABLE Supplier_Medicine (
    Supplier_ID INT NOT NULL,
    Medicine_ID INT NOT NULL,
    Supply_Date DATE NOT NULL,
    Supply_Price DECIMAL(10,2) NOT NULL,
    Quantity_Supplied INT NOT NULL,
    PRIMARY KEY (Supplier_ID, Medicine_ID, Supply_Date),
    CONSTRAINT chk_supply_price CHECK (Supply_Price >= 0),
    CONSTRAINT chk_quantity_supplied CHECK (Quantity_Supplied > 0),
    CONSTRAINT fk_sm_supplier
        FOREIGN KEY (Supplier_ID) REFERENCES Supplier(Supplier_ID),
    CONSTRAINT fk_sm_medicine
        FOREIGN KEY (Medicine_ID) REFERENCES Medicine(Medicine_ID)
) ENGINE=InnoDB;

-- 7. Orders: named Orders because ORDER is an SQL keyword
CREATE TABLE Orders (
    Order_ID INT PRIMARY KEY AUTO_INCREMENT,
    Order_Date DATE NOT NULL,
    Order_Status VARCHAR(15) NOT NULL DEFAULT 'Pending',
    Total_Amount DECIMAL(10,2) NOT NULL,
    Delivery_Address VARCHAR(255) NOT NULL,
    Customer_ID INT NOT NULL,
    Pharmacy_ID INT NOT NULL,
    CONSTRAINT chk_order_status CHECK
        (Order_Status IN ('Pending','Confirmed','Shipped','Delivered','Cancelled')),
    CONSTRAINT chk_order_total CHECK (Total_Amount >= 0),
    CONSTRAINT fk_order_customer
        FOREIGN KEY (Customer_ID) REFERENCES Customer(Customer_ID),
    CONSTRAINT fk_order_pharmacy
        FOREIGN KEY (Pharmacy_ID) REFERENCES Pharmacy(Pharmacy_ID)
) ENGINE=InnoDB;

-- 8. Order_Item
-- Subtotal is derived as Quantity * Unit_Price - Discount; it is not stored.
CREATE TABLE Order_Item (
    Order_Item_ID INT PRIMARY KEY AUTO_INCREMENT,
    Quantity INT NOT NULL,
    Unit_Price DECIMAL(10,2) NOT NULL,
    Discount DECIMAL(10,2) NOT NULL DEFAULT 0,
    Order_ID INT NOT NULL,
    Medicine_ID INT NOT NULL,
    CONSTRAINT chk_order_item_quantity CHECK (Quantity > 0),
    CONSTRAINT chk_order_item_price CHECK (Unit_Price > 0),
    CONSTRAINT chk_order_item_discount CHECK (Discount >= 0),
    CONSTRAINT fk_item_order
        FOREIGN KEY (Order_ID) REFERENCES Orders(Order_ID) ON DELETE CASCADE,
    CONSTRAINT fk_item_medicine
        FOREIGN KEY (Medicine_ID) REFERENCES Medicine(Medicine_ID)
) ENGINE=InnoDB;

-- 9. Prescription
CREATE TABLE Prescription (
    Prescription_ID INT PRIMARY KEY AUTO_INCREMENT,
    Prescription_Date DATE NOT NULL,
    Doctor_Name VARCHAR(100) NOT NULL,
    Prescription_Status VARCHAR(15) NOT NULL DEFAULT 'Pending',
    Prescription_Document VARCHAR(255) NOT NULL,
    Customer_ID INT NOT NULL,
    CONSTRAINT chk_prescription_status CHECK
        (Prescription_Status IN ('Pending','Verified','Rejected','Expired')),
    CONSTRAINT fk_prescription_customer
        FOREIGN KEY (Customer_ID) REFERENCES Customer(Customer_ID)
) ENGINE=InnoDB;

-- 10. Order_Prescription: resolves Order-Prescription M:N relationship
CREATE TABLE Order_Prescription (
    Order_ID INT NOT NULL,
    Prescription_ID INT NOT NULL,
    PRIMARY KEY (Order_ID, Prescription_ID),
    CONSTRAINT fk_op_order
        FOREIGN KEY (Order_ID) REFERENCES Orders(Order_ID) ON DELETE CASCADE,
    CONSTRAINT fk_op_prescription
        FOREIGN KEY (Prescription_ID) REFERENCES Prescription(Prescription_ID)
) ENGINE=InnoDB;

-- 11. Payment
CREATE TABLE Payment (
    Payment_ID INT PRIMARY KEY AUTO_INCREMENT,
    Payment_Date DATE NOT NULL,
    Amount DECIMAL(10,2) NOT NULL,
    Payment_Method VARCHAR(30) NOT NULL,
    Payment_Status VARCHAR(15) NOT NULL DEFAULT 'Pending',
    Transaction_Reference VARCHAR(50) UNIQUE,
    Order_ID INT NOT NULL,
    CONSTRAINT chk_payment_amount CHECK (Amount >= 0),
    CONSTRAINT chk_payment_status CHECK
        (Payment_Status IN ('Pending','Successful','Failed','Refunded')),
    CONSTRAINT fk_payment_order
        FOREIGN KEY (Order_ID) REFERENCES Orders(Order_ID)
) ENGINE=InnoDB;

-- Sample data (inserted in parent-to-child order)
INSERT INTO Customer (Customer_Name, Email, Phone, Address) VALUES
('Rohan Sharma', 'rohan.sharma@example.com', '9876543210', '42 Model Town, Ludhiana'),
('Ananya Verma', 'ananya.verma@example.com', '9811223344', '18 Sector 17, Chandigarh');

INSERT INTO Category (Category_Name, Description) VALUES
('Analgesics', 'Pain relief and fever reducers'),
('Antibiotics', 'Prescription antibacterial medicines'),
('Vitamins and Supplements', 'Nutritional supplements');

INSERT INTO Supplier (Supplier_Name, Contact_Number, Email, Address) VALUES
('MedLife Distributors', '9814011223', 'orders@medlife.example', 'Plot 12, Industrial Area'),
('Apex Pharma Supply', '9815099887', 'sales@apexpharma.example', '88 Phase 2, Chandigarh');

INSERT INTO Pharmacy (Pharmacy_Name, Phone, Email, Address, Operating_Hours) VALUES
('CarePlus Pharmacy Ludhiana', '0161-2401122', 'ludhiana@careplus.example',
 '15 Mall Road, Ludhiana', '08:00 AM - 11:00 PM'),
('CarePlus Pharmacy Chandigarh', '0172-2703344', 'chandigarh@careplus.example',
 '22 Sector 17 Market, Chandigarh', '24 Hours');

INSERT INTO Medicine
(Medicine_Name, Manufacturer, Description, Dosage, Price, Prescription_Required, Category_ID)
VALUES
('Paracetamol', 'Cipla', 'Fever and mild pain relief', '500mg', 30.00, FALSE, 1),
('Amoxicillin', 'Sun Pharma', 'Antibiotic medicine', '250mg', 120.00, TRUE, 2),
('Vitamin D3', 'Abbott', 'Vitamin D supplement', '60000 IU', 180.00, FALSE, 3);

INSERT INTO Supplier_Medicine
(Supplier_ID, Medicine_ID, Supply_Date, Supply_Price, Quantity_Supplied)
VALUES
(1, 1, '2026-10-01', 18.50, 500),
(1, 2, '2026-10-05', 82.00, 200),
(2, 3, '2026-10-10', 125.00, 300);

INSERT INTO Orders
(Order_Date, Order_Status, Total_Amount, Delivery_Address, Customer_ID, Pharmacy_ID)
VALUES
('2026-10-15', 'Pending', 60.00, '42 Model Town, Ludhiana', 1, 1),
('2026-10-16', 'Pending', 180.00, '18 Sector 17, Chandigarh', 2, 2);

INSERT INTO Order_Item (Quantity, Unit_Price, Discount, Order_ID, Medicine_ID) VALUES
(2, 30.00, 0.00, 1, 1),
(1, 180.00, 0.00, 2, 3);

INSERT INTO Prescription
(Prescription_Date, Doctor_Name, Prescription_Status, Prescription_Document, Customer_ID)
VALUES
('2026-10-14', 'Dr. Mehta', 'Verified', 'prescription_rohan_001.pdf', 1);

-- Link the prescription to an order only when it is relevant.
-- This sample links the verified prescription to Order 1.
INSERT INTO Order_Prescription (Order_ID, Prescription_ID) VALUES (1, 1);

INSERT INTO Payment
(Payment_Date, Amount, Payment_Method, Payment_Status, Transaction_Reference, Order_ID)
VALUES
('2026-10-15', 60.00, 'UPI', 'Successful', 'TXN-OPMS-0001', 1),
('2026-10-16', 180.00, 'Cash on Delivery', 'Pending', NULL, 2);

-- View to calculate each order item's subtotal without storing a derived column.
CREATE VIEW Order_Item_Details AS
SELECT
    oi.Order_Item_ID,
    oi.Order_ID,
    oi.Medicine_ID,
    m.Medicine_Name,
    oi.Quantity,
    oi.Unit_Price,
    oi.Discount,
    (oi.Quantity * oi.Unit_Price - oi.Discount) AS Subtotal
FROM Order_Item oi
JOIN Medicine m ON m.Medicine_ID = oi.Medicine_ID;

-- Useful verification queries
SELECT * FROM Customer;
SELECT * FROM Medicine;
SELECT * FROM Orders;
SELECT * FROM Order_Item_Details;
SELECT * FROM Payment;

-- IMPORTANT:
-- The report states that these business rules need extra trigger/application validation:
-- 1. Every order must contain at least one Order_Item.
-- 2. Every medicine must have at least one Supplier_Medicine row.
-- 3. Prescription-required medicines need a verified prescription linked to the order.
-- 4. Orders must not be confirmed/delivered before required prescription verification.
-- These cross-table rules are not fully enforced by the basic CREATE TABLE constraints above.
