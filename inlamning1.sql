-- Marwan Ouadi, YH26
-- Kurs: Databaser - Inlämning 1
-- Beskrivning: Skapar databasen för en liten bokhandel, lägger in testdata och hämtar data.


-- ==========================================
-- 1. SKAPA DATABASEN
-- ==========================================

-- Tar bort databasen om den redan finns så att filen alltid går att köra om från början
DROP DATABASE IF EXISTS liten_bokhandel;

-- Skapar en ny databas
CREATE DATABASE liten_bokhandel;

-- Väljer att vi ska jobba i denna databas
USE liten_bokhandel;


-- ==========================================
-- 2. SKAPA TABELLER
-- ==========================================
-- Vi skapar Customers och Books först eftersom de inte har några främmande nycklar (FK).

-- Tabell för kunder
CREATE TABLE Customers (
    CustomerID INT AUTO_INCREMENT PRIMARY KEY, -- Unikt ID som räknas upp automatiskt
    Name VARCHAR(100) NOT NULL,                -- Kundens namn (får inte vara tomt)
    Email VARCHAR(100) NOT NULL UNIQUE,        -- E-post (måste vara unik för varje kund)
    Phone VARCHAR(20),                         -- Telefonnummer (valfritt)
    Address VARCHAR(200) NOT NULL              -- Kundens adress
);

-- Tabell för böcker
CREATE TABLE Books (
    ISBN VARCHAR(20) PRIMARY KEY,              -- ISBN används som primärnyckel
    Title VARCHAR(150) NOT NULL,               -- Bokens titel
    Author VARCHAR(100) NOT NULL,              -- Författare
    Price DECIMAL(10, 2) NOT NULL,             -- Pris med två decimaler (t.ex. 199.00)
    StockQuantity INT NOT NULL                 -- Antal böcker i lager
);

-- Tabell för beställningar (kopplas till Customers)
CREATE TABLE Orders (
    OrderID INT AUTO_INCREMENT PRIMARY KEY,    -- Unikt ordernummer som räknas upp automatiskt
    CustomerID INT NOT NULL,                   -- Främmande nyckel som pekar på kunden
    OrderDate DATETIME NOT NULL,               -- Datum och tid för beställningen
    TotalAmount DECIMAL(10, 2) NOT NULL,       -- Totalbelopp för hela ordern
    FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID)
);

-- Kopplingstabell för orderrader (kopplar ihop Orders och Books)
CREATE TABLE OrderItems (
    OrderItemID INT AUTO_INCREMENT PRIMARY KEY,-- Unikt ID för varje orderrad
    OrderID INT NOT NULL,                      -- Främmande nyckel till beställningen
    ISBN VARCHAR(20) NOT NULL,                 -- Främmande nyckel till boken
    Quantity INT NOT NULL,                     -- Hur många exemplar av boken som köpts
    UnitPrice DECIMAL(10, 2) NOT NULL,         -- Priset per bok vid köptillfället
    FOREIGN KEY (OrderID) REFERENCES Orders(OrderID),
    FOREIGN KEY (ISBN) REFERENCES Books(ISBN)
);


-- ==========================================
-- 3. LÄGG IN TESTDATA
-- ==========================================

-- Lägger in tre kunder (får automatiskt CustomerID 1, 2 och 3)
INSERT INTO Customers (Name, Email, Phone, Address) VALUES
('Anna Lindqvist', 'anna@example.se', '070-1234567', 'Storgatan 12, Kalmar'),
('Erik Svensson', 'erik@example.se', '073-9876543', 'Biblioteksvägen 4, Stockholm'),
('Sara Holm', 'sara@example.se', NULL, 'Kyrkogatan 8, Göteborg');

-- Lägger in fyra böcker
INSERT INTO Books (ISBN, Title, Author, Price, StockQuantity) VALUES
('978-9100123451', 'Kallocain', 'Karin Boye', 129.00, 20),
('978-9113045672', 'Röde Orm', 'Frans G. Bengtsson', 179.00, 15),
('978-0132350884', 'Clean Code', 'Robert C. Martin', 449.00, 10),
('978-9129654321', 'Mio, min Mio', 'Astrid Lindgren', 149.00, 8);

-- Lägger in tre beställningar (får automatiskt OrderID 1, 2 och 3)
INSERT INTO Orders (CustomerID, OrderDate, TotalAmount) VALUES
(1, '2026-11-20 10:15:00', 578.00), -- Anna köper två olika böcker
(2, '2026-11-22 14:30:00', 258.00), -- Erik köper två exemplar av samma bok
(1, '2026-11-25 09:45:00', 179.00); -- Anna gör en till beställning

-- Lägger in vilka böcker som ingår i varje beställning
INSERT INTO OrderItems (OrderID, ISBN, Quantity, UnitPrice) VALUES
(1, '978-0132350884', 1, 449.00), -- Order 1: 1 st Clean Code
(1, '978-9100123451', 1, 129.00), -- Order 1: 1 st Kallocain (449 + 129 = 578.00)
(2, '978-9100123451', 2, 129.00), -- Order 2: 2 st Kallocain (2 * 129 = 258.00)
(3, '978-9113045672', 1, 179.00); -- Order 3: 1 st Röde Orm (179.00)


-- ==========================================
-- 4. VISA DATA MED SELECT-FRÅGOR
-- ==========================================

-- Enkel SELECT-fråga: Visar alla böcker i bokhandeln
SELECT * FROM Books;

-- Enkel SELECT-fråga: Visar alla kunder
SELECT * FROM Customers;

-- Visar vilka böcker varje kund har beställt genom att koppla ihop tabellerna
SELECT 
    Orders.OrderID,
    Customers.Name AS CustomerName,
    Books.Title AS BookTitle,
    OrderItems.Quantity,
    OrderItems.UnitPrice,
    Orders.TotalAmount
FROM Orders
JOIN Customers ON Orders.CustomerID = Customers.CustomerID
JOIN OrderItems ON Orders.OrderID = OrderItems.OrderID
JOIN Books ON OrderItems.ISBN = Books.ISBN;
