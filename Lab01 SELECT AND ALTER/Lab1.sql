-- Produkty z kategorii 2 i 5 o cenie od 10 do 50
SELECT *
FROM Products
WHERE CategoryID IN (2, 5)
  AND UnitPrice BETWEEN 10 AND 50;


-- Produkty z kategorii 2 i 5 o cenie od 10 do 50,
-- których nazwa zaczyna się na litery od A do M
SELECT *
FROM Products
WHERE CategoryID IN (2, 5)
  AND UnitPrice BETWEEN 10 AND 50
  AND ProductName LIKE '[A-M]%';


-- Produkty spełniające jeden z podanych warunków
SELECT *
FROM Products
WHERE (CategoryID IN (2, 5)
       AND UnitPrice BETWEEN 10 AND 50)
   OR ProductName LIKE 'C%'
   OR ProductName LIKE 'P%';


-- Zamówienia z września 1996 roku
SELECT OrderID,
       CustomerID,
       OrderDate
FROM Orders
WHERE OrderDate BETWEEN '1996-09-01' AND '1996-09-30';


-- Zamówienia złożone we wrześniu
SELECT OrderID,
       CustomerID,
       OrderDate
FROM Orders
WHERE MONTH(OrderDate) = 9;


-- Widok klientów z Niemiec
CREATE VIEW GermanCustomers AS
SELECT CustomerID,
       CompanyName,
       City,
       Country
FROM Customers
WHERE Country = 'Germany';


-- Widok klientów z Polski z aliasami kolumn
CREATE VIEW PolishCustomers AS
SELECT CustomerID AS ClientID,
       CompanyName AS ClientName,
       City,
       Country
FROM Customers
WHERE Country = 'Poland';


-- Utworzenie kopii tabeli Customers
SELECT *
INTO CustomersCopy
FROM Customers;


-- Dodanie kolumny identyfikacyjnej
ALTER TABLE CustomersCopy
ADD CustomerNumber INT IDENTITY(1,1) NOT NULL;


-- Dodanie klucza głównego
ALTER TABLE CustomersCopy
ADD PRIMARY KEY (CustomerNumber);


-- Usunięcie wybranych rekordów
DELETE FROM CustomersCopy
WHERE CustomerNumber IN (5, 7, 15, 21, 44);