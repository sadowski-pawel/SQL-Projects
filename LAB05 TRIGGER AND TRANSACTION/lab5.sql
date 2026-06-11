-- ============================================================================
-- WYZWALACZE (TRIGGERS)
-- ============================================================================

-- Wyzwalacz typu AFTER, który blokuje operację wstawiania danych do tabeli Categories 
-- poprzez wycofanie transakcji (ROLLBACK) i zgłoszenie błędu.
CREATE OR ALTER TRIGGER t1 ON Categories
AFTER INSERT
AS
BEGIN
    ROLLBACK TRANSACTION;
    RAISERROR('Nie można zaktualizować tej tabeli (AFTER)', 16, 1);
END;
GO


-- Wyzwalacz typu INSTEAD OF, który przechwytuje próbę wstawienia danych do tabeli 
-- Categories i zamiast wykonać INSERT, generuje komunikat o błędzie.
CREATE OR ALTER TRIGGER t1 ON Categories
INSTEAD OF INSERT
AS
BEGIN
    RAISERROR('Nie można zaktualizować tej tabeli (INSTEAD OF)', 16, 1);
END;
GO

-- Test działania wyzwalacza:
-- INSERT INTO Categories(CategoryName) VALUES ('test');
GO


-- Tworzenie tabeli logów dla operacji na produktach.
CREATE TABLE Products_log
(
    Nr INT IDENTITY(1,1) PRIMARY KEY,
    Data DATETIME,
    uwagi NVARCHAR(255),
    OldPrice MONEY NULL,
    NewPrice MONEY NULL
);
GO


-- Wyzwalacz, który po każdej aktualizacji tabeli Products dodaje ogólny wpis 
-- do tabeli logów.
CREATE OR ALTER TRIGGER t2 ON Products
AFTER UPDATE 
AS
BEGIN
    INSERT INTO Products_log(Data, uwagi) 
    VALUES(GETDATE(), 'Wprowadzono zmianę');
END;
GO

-- Test działania wyzwalacza:
-- UPDATE Products SET UnitPrice = 100 WHERE ProductID = 1;
-- SELECT * FROM Products_log;
GO


-- Wyzwalacz, który dodaje wpis do tabeli logów tylko wtedy, gdy aktualizacja 
-- dotyczyła konkretnej kolumny (UnitPrice).
CREATE OR ALTER TRIGGER t2 ON Products
AFTER UPDATE 
AS
BEGIN
    IF UPDATE(UnitPrice)
    BEGIN
        INSERT INTO Products_log(Data, uwagi) 
        VALUES(GETDATE(), 'Wprowadzono zmianę ceny');
    END;
END;
GO

-- Test działania wyzwalacza (zmiana UnitsInStock nie powinna wygenerować logu):
-- UPDATE Products SET UnitsInStock = 100 WHERE ProductID = 1;
-- SELECT * FROM Products_log;
GO


-- Wyzwalacz, który po zmianie ceny produktu zapisuje do logów informację 
-- o dacie modyfikacji oraz starej i nowej cenie pobranej z tabel wirtualnych deleted i inserted.
-- Obsługuje poprawnie modyfikacje masowe (wiele wierszy jednocześnie).
CREATE OR ALTER TRIGGER t4 ON Products
AFTER UPDATE 
AS
BEGIN
    IF UPDATE(UnitPrice)
    BEGIN
        INSERT INTO Products_log(Data, uwagi, OldPrice, NewPrice)
        SELECT 
            GETDATE(), 
            'Zmieniono cenę', 
            d.UnitPrice, 
            i.UnitPrice
        FROM deleted d 
        JOIN inserted i ON d.ProductID = i.ProductID;
    END;
END;
GO

-- Test działania wyzwalacza:
-- UPDATE Products SET UnitPrice = 110 WHERE ProductID = 1;
-- SELECT * FROM Products_log;
GO


-- Wyzwalacz typu INSTEAD OF, który podczas wstawiania pozycji do tabeli [Order Details] 
-- automatycznie pobiera aktualną cenę jednostkową z tabeli Products (ignorując cenę podaną przez użytkownika).
CREATE OR ALTER TRIGGER t6 ON [Order Details]
INSTEAD OF INSERT
AS
BEGIN
    INSERT INTO [Order Details] (OrderID, ProductID, UnitPrice, Quantity, Discount)
    SELECT
        i.OrderID,
        i.ProductID,
        p.UnitPrice,
        i.Quantity,
        i.Discount
    FROM inserted i
    JOIN Products p ON i.ProductID = p.ProductID;
END;
GO

-- Test działania wyzwalacza:
-- INSERT INTO [Order Details](