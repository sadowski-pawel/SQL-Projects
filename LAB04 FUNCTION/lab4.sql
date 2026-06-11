-- Procedura, która wyświetla nazwę i cenę wszystkich produktów.
CREATE OR ALTER PROCEDURE P_Z1
AS
BEGIN
    SELECT 
        Products.ProductName,
        Products.UnitPrice
    FROM Products;
END;
GO

-- Wywołanie testowe:
-- EXEC P_Z1;
GO


-- Funkcja tabelaryczna inline, która zwraca nazwę i cenę wszystkich produktów.
CREATE OR ALTER FUNCTION F_Z2()
RETURNS TABLE
AS
RETURN 
(
    SELECT
        Products.ProductName,
        Products.UnitPrice
    FROM Products
);
GO

-- Wywołanie testowe:
-- SELECT * FROM F_Z2();
GO


-- Procedura, która wyświetla nazwę i cenę produktów droższych niż cena 
-- podana jako parametr wywołania.
CREATE OR ALTER PROCEDURE P_Z3 
    @Price MONEY
AS
BEGIN
    SELECT 
        Products.ProductName,
        Products.UnitPrice
    FROM Products
    WHERE UnitPrice > @Price;
END;
GO

-- Wywołania testowe:
-- EXEC P_Z3 50.0;
-- EXEC P_Z3 90.0;
GO


-- Funkcja tabelaryczna inline, która zwraca nazwę i cenę produktów droższych 
-- niż cena podana jako parametr.
CREATE OR ALTER FUNCTION F_Z4 (@Price MONEY)
RETURNS TABLE
AS
RETURN
(
    SELECT 
        Products.ProductName,
        Products.UnitPrice
    FROM Products
    WHERE UnitPrice > @Price
);
GO

-- Wywołania testowe:
-- SELECT * FROM F_Z4(50);
-- SELECT * FROM F_Z4(25);
GO


-- Procedura, która wyświetla nazwę produktu, cenę oraz identyfikator kategorii 
-- dla produktów należących do kategorii o nazwie podanej jako parametr.
CREATE OR ALTER PROC p_z5
    @CategoryName NVARCHAR(15)
AS
BEGIN
    SELECT 
        Products.ProductName,
        Products.UnitPrice,
        Categories.CategoryID
    FROM Products
    INNER JOIN Categories ON Categories.CategoryID = Products.CategoryID
    WHERE Categories.CategoryName = @CategoryName;
END;
GO

-- Wywołanie testowe:
-- EXEC p_z5 'Seafood';
GO


-- Funkcja tabelaryczna inline, która zwraca nazwę produktu, cenę oraz identyfikator 
-- kategorii dla produktów należących do kategorii o nazwie podanej jako parametr.
CREATE OR ALTER FUNCTION F_Z6 (@CategoryName NVARCHAR(15))
RETURNS TABLE
AS
RETURN
(
    SELECT 
        Products.ProductName,
        Products.UnitPrice,
        Categories.CategoryID
    FROM Products
    INNER JOIN Categories ON Categories.CategoryID = Products.CategoryID
    WHERE Categories.CategoryName = @CategoryName;
);
GO

-- Wywołanie testowe:
-- SELECT * FROM F_Z6('Seafood');
GO


-- Funkcja tabelaryczna inline, która zwraca podstawowe dane o produktach, 
-- których cena jednostkowa mieści się w przedziale domkniętym @MIN i @MAX.
CREATE OR ALTER FUNCTION F_Z7 
(
    @MIN MONEY,
    @MAX MONEY
)
RETURNS TABLE
AS
RETURN
(
    SELECT 
        Products.ProductID,
        Products.ProductName,
        Categories.CategoryID,
        Products.UnitPrice
    FROM Products
    INNER JOIN Categories ON Categories.CategoryID = Products.CategoryID
    WHERE Products.UnitPrice BETWEEN @MIN AND @MAX
);
GO

-- Wywołanie testowe:
-- SELECT * FROM F_Z7(10, 20);
GO


-- Funkcja tabelaryczna inline, która zwraca produkty z określonego przedziału cenowego, 
-- ograniczając wyniki wyłącznie do kategorii o nazwie podanej jako trzeci parametr.
CREATE OR ALTER FUNCTION F_Z8 
(
    @MIN MONEY,
    @MAX MONEY,
    @CategoryName NVARCHAR(15)
)
RETURNS TABLE
AS
RETURN
(
    SELECT 
        Products.ProductID,
        Products.ProductName,
        Categories.CategoryID,
        Products.UnitPrice
    FROM Products
    INNER JOIN Categories ON Categories.CategoryID = Products.CategoryID
    WHERE (Products.UnitPrice BETWEEN @MIN AND @MAX) 
      AND Categories.CategoryName = @CategoryName
);
GO

-- Wywołanie testowe:
-- SELECT * FROM F_Z8(10, 20, 'Seafood');
GO


-- Funkcja tabelaryczna wielokrokowa (Multi-statement), która zwraca produkty z przedziału cenowego. 
-- Jeśli parametr nazwy kategorii wynosi NULL, funkcja zwraca produkty ze wszystkich kategorii. 
-- W przeciwnym razie filtruje wyniki do wskazanej nazwy kategorii.
CREATE OR ALTER FUNCTION F_Z11
(
    @Price1 MONEY,
    @Price2 MONEY,
    @CategoryName NVARCHAR(15)
)
RETURNS @T TABLE
(
    ProductID INT,
    ProductName NVARCHAR(40),
    CategoryID INT,
    UnitPrice MONEY
)
AS
BEGIN
    IF @CategoryName IS NULL
    BEGIN
        INSERT INTO @T
        SELECT 
            ProductID,
            ProductName,
            CategoryID,
            UnitPrice
        FROM Products
        WHERE UnitPrice BETWEEN @Price1 AND @Price2;
    END;
    ELSE
    BEGIN
        INSERT INTO @T
        SELECT 
            Products.ProductID,
            Products.ProductName,
            Categories.CategoryID,
            Products.UnitPrice
        FROM Products
        INNER JOIN Categories ON Categories.CategoryID = Products.CategoryID
        WHERE Products.UnitPrice BETWEEN @Price1 AND @Price2
          AND Categories.CategoryName = @CategoryName;
    END;

    RETURN;
END;
GO

-- Wywołania testowe:
-- SELECT * FROM F_Z11(10, 20, NULL);
-- SELECT * FROM F_Z11(10, 20, 'Seafood');
GO


-- Funkcja tabelaryczna inline, która wyszukuje trzech klientów generujących największy obrót finansowy, 
-- a następnie zwraca trzy ich najnowsze zamówienia (wraz z datami) uwzględniając powiązania wartości (WITH TIES).
CREATE OR ALTER FUNCTION F_Z10()
RETURNS TABLE
AS
RETURN
(
    SELECT TOP (3) WITH TIES
        O.OrderID,
        O.OrderDate
    FROM Orders O
    INNER JOIN Customers C ON C.CustomerID = O.CustomerID
    WHERE O.CustomerID IN
    (
        SELECT TOP (3) WITH TIES
            O2.CustomerID
        FROM Orders O2
        INNER JOIN [Order Details] OD2 ON OD2.OrderID = O2.OrderID
        GROUP BY O2.CustomerID
        ORDER BY SUM(ROUND(OD2.Quantity * OD2.UnitPrice * CAST((1 - OD2.Discount) AS MONEY), 2)) DESC
    )
    ORDER BY O.OrderDate DESC
);
GO

-- Wywołanie testowe:
-- SELECT * FROM F_Z10();
GO