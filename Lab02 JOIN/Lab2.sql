-- Wyświetl numer zamówienia i datę zamówienia (OrderID i OrderDate z tabeli Orders) 
-- oraz identyfikator klienta, nazwę firmy i kraj (CustomerID, CompanyName, Country z tabeli Customers).
-- Połącz tabele za pomocą klauzuli WHERE.

SELECT Orders.OrderID, Orders.OrderDate, Customers.CustomerID, Customers.CompanyName, Customers.Country 
FROM Customers, Orders
WHERE Orders.CustomerID = Customers.CustomerID;


-- Zmodyfikuj poprzednie zadanie tak, aby połączenie tabel zostało zaimplementowane 
-- za pomocą operatora JOIN w klauzuli FROM.

SELECT Orders.OrderID, Orders.OrderDate, Customers.CustomerID, Customers.CompanyName, Customers.Country 
FROM Customers 
JOIN Orders ON Orders.CustomerID = Customers.CustomerID;


-- Wyświetl wszystkie dane z tabeli [Order Details] oraz identyfikator produktu, 
-- nazwę produktu i aktualną cenę (ProductID, ProductName, UnitPrice z tabeli Products).

SELECT [Order Details].*, Products.ProductID, Products.ProductName, Products.UnitPrice 
FROM [Order Details] 
JOIN Products ON [Order Details].ProductID = Products.ProductID;


-- Zmodyfikuj rozwiązanie z poprzedniego zadania tak, aby wyświetlała się również data zamówienia, 
-- a dane klienta (CustomerID i CompanyName z tabeli Customers) pojawiały się 
-- pomiędzy numerem zamówienia a datą zamówienia. Wymaga to połączenia kilku tabel.

SELECT [Order Details].OrderID, Customers.CustomerID, Customers.CompanyName, Orders.OrderDate,
       [Order Details].Discount, [Order Details].ProductID, [Order Details].Quantity,
       [Order Details].UnitPrice, Products.ProductID, Products.ProductName, Products.UnitPrice 
FROM [Order Details] 
JOIN Products ON [Order Details].ProductID = Products.ProductID
JOIN Orders ON Orders.OrderID = [Order Details].OrderID
JOIN Customers ON Orders.CustomerID = Customers.CustomerID;


-- Wyświetl listę wszystkich klientów, którzy nigdy nie złożyli zamówienia.
-- Wyświetl tylko ich identyfikatory i nazwy (CustomerID i CompanyName z tabeli Customers).
-- Klient, który nigdy nie złożył zamówienia, to taki, którego identyfikator nie pojawia się w żadnym zamówieniu w tabeli Orders.
-- Proszę wykorzystać LEFT JOIN.

SELECT Customers.CustomerID, Customers.CompanyName 
FROM Customers
LEFT JOIN Orders ON Customers.CustomerID = Orders.CustomerID
WHERE Orders.CustomerID IS NULL;


-- Wyświetl łączną liczbę klientów (tabela Customers).
-- Użyj funkcji agregującej COUNT.

SELECT COUNT(*) AS LiczbaKlientow 
FROM Customers;


-- Zmodyfikuj wynik poprzedniego zapytania, aby zliczyć tylko klientów z Niemiec (Germany).

SELECT COUNT(*) AS LiczbaKlientow 
FROM Customers 
WHERE Country = 'Germany';


-- Zmodyfikuj wynik poprzedniego zapytania, aby zliczyć klientów z Niemiec i Austrii.

SELECT COUNT(*) AS LiczbaKlientow 
FROM Customers
WHERE Country = 'Germany' OR Country = 'Austria';


-- Dla każdego kraju (Country) wyświetl liczbę klientów z tego kraju.
-- Dane są przechowywane w tabeli Customers.
-- Wynik powinien być posortowany rosnąco według nazwy kraju.

SELECT Country, COUNT(*) AS LiczbaKlientow 
FROM Customers
GROUP BY Country
ORDER BY Country ASC;


-- Zmodyfikuj poprzednie rozwiązanie tak, aby dane były sortowane malejąco według liczby klientów, 
-- a jeśli niektóre kraje mają taką samą liczbę klientów, rekordy te powinny być sortowane rosnąco według nazwy kraju.

SELECT Country, COUNT(*) AS LiczbaKlientow 
FROM Customers
GROUP BY Country
ORDER BY LiczbaKlientow DESC, Country ASC;


-- Zmodyfikuj poprzednie rozwiązanie tak, aby wyświetlane były tylko kraje z liczbą klientów większą niż pięć.

SELECT Country, COUNT(*) AS LiczbaKlientow 
FROM Customers
GROUP BY Country
HAVING COUNT(*) > 5
ORDER BY LiczbaKlientow DESC, Country ASC;


-- Wyświetl liczbę klientów dla każdego kraju i miasta.

SELECT Country, City, COUNT(*) AS LiczbaKlientow 
FROM Customers
GROUP BY Country, City;


-- Wyświetl liczbę klientów dla każdego kraju i miasta, ale zliczaj tylko tych klientów, 
-- których nazwa firmy zaczyna się na literę C lub A (kolumna CompanyName).

SELECT Country, City, COUNT(*) AS LiczbaKlientow 
FROM Customers
WHERE CompanyName LIKE '[CA]%'
GROUP BY Country, City;


-- Rozważ tabelę Products.
-- Dla każdej kategorii (wystarczy CategoryID) wyświetl:
-- · liczbę produktów (użyj COUNT)
-- · minimalną cenę jednostkową (UnitPrice) w danej kategorii
-- · maksymalną cenę jednostkową
-- · średnią cenę jednostkową
-- · łączną liczbę sztuk w magazynie (suma kolumny UnitsInStock)

SELECT CategoryID,
       COUNT(*) AS LiczbaProduktow,
       MIN(UnitPrice) AS CenaMinimalna,
       MAX(UnitPrice) AS CenaMaksymalna,
       AVG(UnitPrice) AS CenaSrednia,
       SUM(UnitsInStock) AS SumaWMagazynie
FROM Products
GROUP BY CategoryID;


-- Wyświetl, ile produktów ma cenę jednostkową z przedziału od 20 do 30 (włącznie z 20 i 30).

SELECT COUNT(*) AS LiczbaProduktow 
FROM Products
WHERE UnitPrice BETWEEN 20 AND 30;


-- Zmodyfikuj poprzednie rozwiązanie tak, aby wynik był widoczny dla każdej kategorii (CategoryID).

SELECT CategoryID, COUNT(*) AS LiczbaProduktow 
FROM Products
WHERE UnitPrice BETWEEN 20 AND 30 
GROUP BY CategoryID;


-- Zmodyfikuj poprzednie rozwiązanie tak, aby rekordy były grupowane według pierwszej litery nazwy produktu.

SELECT LEFT(ProductName, 1) AS PierwszaLitera, COUNT(*) AS LiczbaProduktow 
FROM Products
WHERE UnitPrice BETWEEN 20 AND 30 
GROUP BY LEFT(ProductName, 1);


-- Zmodyfikuj poprzednie rozwiązanie tak, aby wyświetlane były tylko te kategorie, 
-- w których średnia cena jednostkowa jest większa niż 30 i mniejsza niż 50.

SELECT CategoryID, COUNT(*) AS LiczbaProduktow, AVG(UnitPrice) AS SredniaCena
FROM Products
GROUP BY CategoryID
HAVING AVG(UnitPrice) > 30 AND AVG(UnitPrice) < 50;


-- Korzystając z tabeli [Order Details], wyświetl łączną kwotę dla każdego zamówienia 
-- (powinna to być suma wszystkich pozycji szczegółowych dla każdego zamówienia z uwzględnieniem rabatu).

SELECT OrderID, SUM(UnitPrice * Quantity * (1 - Discount)) AS KwotaZamowienia
FROM [Order Details]
GROUP BY OrderID;


-- Korzystając z tabel [Order Details] i Orders, wyświetl łączną kwotę wszystkich zamówień w każdym roku.

SELECT YEAR(OrderDate) AS RokZamowienia, SUM(UnitPrice * Quantity * (1 - Discount)) AS KwotaRoczna
FROM [Order Details]
INNER JOIN Orders ON [Order Details].OrderID = Orders.OrderID
GROUP BY YEAR(OrderDate)
ORDER BY RokZamowienia;


-- Korzystając z tabel [Order Details] i Orders, wyświetl łączną kwotę wszystkich zamówień dla każdego klienta. 
-- Wynik powinien zawierać dwie kolumny: CustomerID oraz łączną kwotę.

SELECT Orders.CustomerID, SUM(UnitPrice * Quantity * (1 - Discount)) AS SumaKlienta
FROM [Order Details]
INNER JOIN Orders ON [Order Details].OrderID = Orders.OrderID
GROUP BY Orders.CustomerID
ORDER BY SumaKlienta DESC;


-- Zmodyfikuj poprzednie rozwiązanie tak, aby wyświetlana była również nazwa klienta (CompanyName z tabeli Customers).
-- Wynik powinien zawierać trzy kolumny: CustomerID, CompanyName oraz łączną kwotę.

SELECT Orders.CustomerID, Customers.CompanyName, SUM(