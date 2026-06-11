# System zarządzania szkołą – projekt bazy danych SQL

## Opis projektu

Projekt przedstawia relacyjną bazę danych stworzoną w środowisku Microsoft SQL Server. Celem projektu było zaprojektowanie systemu wspierającego zarządzanie wybranymi obszarami funkcjonowania szkoły, takimi jak obsługa uczniów, nauczycieli, ocen, planu lekcji, egzaminów oraz biblioteki szkolnej.

W projekcie wykorzystano różne elementy języka T-SQL, aby zaprezentować praktyczne zastosowanie mechanizmów dostępnych w SQL Server.

## Funkcjonalności

### Zarządzanie uczniami

* przechowywanie danych uczniów,
* przypisywanie uczniów do klas,
* wyświetlanie list uczniów wraz z klasami,
* automatyczne przypisywanie nowych uczniów do domyślnej klasy.

### Zarządzanie nauczycielami i przedmiotami

* przechowywanie danych nauczycieli,
* przypisywanie nauczycieli do prowadzonych przedmiotów,
* automatyczne przypisanie przedmiotu „Matematyka” nowo dodanym nauczycielom.

### Obsługa ocen

* dodawanie ocen uczniom,
* powiązanie ocen z uczniami, nauczycielami, przedmiotami oraz egzaminami,
* kontrola poprawności wartości ocen (od 1 do 6),
* automatyczne zapisywanie informacji o dodanych ocenach w tabeli logów.

### Biblioteka szkolna

* ewidencja książek dostępnych w bibliotece,
* wypożyczanie i zwracanie książek przez uczniów,
* monitorowanie dostępności egzemplarzy,
* rejestrowanie operacji wypożyczeń i zwrotów.

### Plan lekcji i sale

* przechowywanie planu zajęć,
* przypisywanie nauczycieli oraz sal do zajęć,
* kontrola poprawności godzin zajęć,
* możliwość sprawdzenia harmonogramu dla wybranej sali.

### Egzaminy

* przechowywanie informacji o egzaminach,
* przypisanie egzaminów do klas, nauczycieli i przedmiotów.

## Zastosowane elementy SQL

W projekcie wykorzystano między innymi:

* tabele i relacje między nimi,
* klucze główne i obce,
* ograniczenia integralności danych (CHECK, DEFAULT),
* widoki (VIEW),
* funkcje tabelaryczne,
* procedury składowane,
* triggery,
* tabele logujące wybrane operacje.

## Przykładowe procedury

Dodanie oceny:

```sql
EXEC AddGrade @StudentID = 1, @SubjectID = 2, @Grade = 5;
```

Wypożyczenie książki:

```sql
EXEC BorrowBook @StudentID = 1, @BookID = 3;
```

Zwrot książki:

```sql
EXEC ReturnBook @StudentID = 1, @BookID = 3;
```


## Autor 
Sadowski Paweł

Projekt wykonany w celach edukacyjnych w ramach nauki projektowania baz danych oraz języka SQL.
