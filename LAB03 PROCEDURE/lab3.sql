-- Procedura, która wyświetla nazwę i cenę wszystkich produktów.
CREATE OR ALTER PROCEDURE Z1
AS
BEGIN
    SELECT 
        ProductName, 
        UnitPrice
    FROM 
        Products;
END;
GO


-- Procedura, która wyświetla nazwę i cenę produktów należących do kategorii, 
-- której nazwa (nie identyfikator) jest podana jako parametr.
CREATE OR ALTER PROC Z2 
    @CATNAME NVARCHAR(15)
AS
BEGIN
    SELECT ProductName, UnitPrice
    FROM Products
    INNER JOIN Categories ON Products.CategoryID = Categories.CategoryID
    WHERE Categories.CategoryName = @CATNAME;
END;
GO


-- Procedura, która wyświetla nazwę oraz cenę produktów z danej kategorii i jednocześnie 
-- przez parametr wyjściowy (OUTPUT) zwraca łączną liczbę produktów w tej kategorii.
CREATE OR ALTER PROCEDURE Z3_1
    @CategoryName NVARCHAR(100),
    @ProductCount INT OUTPUT
AS
BEGIN
    SELECT 
        p.ProductName,
        p.UnitPrice
    FROM Products p
    INNER JOIN Categories c ON p.CategoryID = c.CategoryID 
    WHERE c.CategoryName = @CategoryName;

    SELECT @ProductCount = COUNT(*)
    FROM Products p
    INNER JOIN Categories c ON p.CategoryID = c.CategoryID
    WHERE c.CategoryName = @CategoryName;
END;
GO


-- Procedura, która wyświetla nazwę i cenę produktu (lub produktów) o maksymalnej 
-- cenie w kategorii, której identyfikator (CategoryID) podano jako parametr.
CREATE OR ALTER PROCEDURE Z4
    @CategoryID INT
AS
BEGIN
    SELECT ProductName, UnitPrice
    FROM Products
    WHERE CategoryID = @CategoryID 
      AND UnitPrice = (SELECT MAX(UnitPrice) FROM Products WHERE CategoryID = @CategoryID);
END;
GO


-- Procedura, która aktualizuje cenę produktu o podanym ID. Przed modyfikacją 
-- sprawdza, czy produkt istnieje – jeśli nie, przerywa działanie bez zmian.
CREATE OR ALTER PROCEDURE UpdateProductPrice
    @ProductID INT,
    @NewPrice DECIMAL(10,2)
AS
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM Products
        WHERE ProductID = @ProductID
    )
    BEGIN
        PRINT 'Produkt o podanym ID nie istnieje!';
        RETURN;
    END;

    UPDATE Products
    SET UnitPrice = @NewPrice
    WHERE ProductID = @ProductID;
END;
GO


-- Procedura, która wstawia nowy rekord do tabeli Customers. Przed zapisem 
-- sprawdza, czy klient o podanym identyfikatorze już istnieje – jeśli tak, przerywa działanie.
CREATE OR ALTER PROCEDURE InsertCustomer
    @CustomerID NVARCHAR(5),
    @CompanyName NVARCHAR(40),
    @ContactName NVARCHAR(30)
AS
BEGIN
    IF EXISTS (
        SELECT 1
        FROM Customers
        WHERE CustomerID = @CustomerID
    )
    BEGIN
        PRINT 'Klient o podanym ID już istnieje!';
        RETURN;
    END;

    INSERT INTO Customers (CustomerID, CompanyName, ContactName)
    VALUES (@CustomerID, @CompanyName, @ContactName);
END;
GO


-- Procedura, która usuwa produkt o wskazanym identyfikatorze z tabeli Products2.
CREATE OR ALTER PROCEDURE z7
    @ProductID INT
AS
BEGIN
    DELETE FROM Products2
    WHERE ProductID = @ProductID;
END;
GO


-- Procedura, która przenosi wybrany produkt do tabeli ProductsArchive (najpierw 
-- kopiuje dane poleceniem INSERT, a następnie usuwa rekord z tabeli Products2).
CREATE OR ALTER PROCEDURE zad8
    @ProductID INT
AS
BEGIN
    INSERT INTO ProductsArchive (
        [ProductID], [ProductName], [SupplierID], [CategoryID],
        [QuantityPerUnit], [UnitPrice], [UnitsInStock], [UnitsOnOrder],
        [ReorderLevel], [Discontinued]
    )
    SELECT 
        [ProductID], [ProductName], [SupplierID], [CategoryID],
        [QuantityPerUnit], [UnitPrice], [UnitsInStock], [UnitsOnOrder],
        [ReorderLevel],