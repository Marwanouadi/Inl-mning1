Marwan Ouadi, YH26

# Inlämning 1: Databas för en liten bokhandel

## Beskrivning
Detta projekt är en databas för en mindre bokhandel. Systemet håller koll på bokhandelns böcker, lagersaldo, kunder, beställningar och vilka böcker som ingår i varje beställning.

## ER-diagram
![ER-diagram för bokhandeln](images/er-diagram.png)

---

## Tabeller och nycklar

Databasen består av fyra tabeller som hänger ihop med primärnycklar (PK) och främmande nycklar (FK):

1. **`Customers` (Kunder)**
   * **PK:** `CustomerID` (skapas automatiskt för varje ny kund)
   * **Unik (UNIQUE):** `Email`
   * **Övriga kolumner:** `Name`, `Phone`, `Address`

2. **`Books` (Böcker)**
   * **PK:** `ISBN` (eftersom varje bok redan har ett eget unikt ISBN-nummer)
   * **Övriga kolumner:** `Title`, `Author`, `Price`, `StockQuantity`

3. **`Orders` (Beställningar)**
   * **PK:** `OrderID` (unikt ordernummer som räknas upp automatiskt)
   * **FK:** `CustomerID` (kopplar beställningen till rätt kund i `Customers`)
   * **Övriga kolumner:** `OrderDate`, `TotalAmount`

4. **`OrderItems` (Orderrader)**
   * **PK:** `OrderItemID`
   * **FK:** `OrderID` (kopplar raden till rätt beställning i `Orders`)
   * **FK:** `ISBN` (kopplar raden till rätt bok i `Books`)
   * **Övriga kolumner:** `Quantity`, `UnitPrice`

---

## Hur relationerna fungerar (1 och N)
* **`Customers` till `Orders` (1 till N):** En kund (`1`) kan göra många beställningar (`N`), men varje beställning tillhör bara en kund.
* **`Orders` till `OrderItems` (1 till N):** En beställning (`1`) kan innehålla många orderrader (`N`).
* **`Books` till `OrderItems` (1 till N):** Samma bok (`1`) kan vara med på många olika orderrader (`N`) i olika beställningar.

---

## Mina designval (Motivering)

* **Varför jag har med tabellen `OrderItems`:**
  En beställning kan innehålla flera olika böcker, och samma bok kan köpas av många olika kunder. För att lösa det på ett bra sätt i en databas behövs en kopplingstabell emellan (`OrderItems`) som håller koll på vilka böcker och hur många exemplar som ligger i varje order.
* **Varför priset sparas på två ställen (`Price` och `UnitPrice`):**
  I `Books` ligger bokens nuvarande pris. I `OrderItems` sparas priset som gällde just när kunden köpte boken (`UnitPrice`). Om bokhandeln höjer priset på en bok i framtiden så ändras inte summan på gamla ordrar och kvitton.
* **Varför `Email` och `(OrderID, ISBN)` är `UNIQUE`:**
  `UNIQUE` på `Email` gör att samma kund inte råkar registreras två gånger med samma mejladress. I `OrderItems` gör `UNIQUE (OrderID, ISBN)` att samma bok inte kan läggas in på två separata rader i samma order – köper kunden två exemplar ändrar man istället `Quantity` till 2.
* **Val av datatyper (`DECIMAL` och `INT`):**
  För priser och totalbelopp använder jag `DECIMAL(10, 2)` istället för vanliga decimaltal (`FLOAT`) så att det inte blir avrundningsfel med ören. För antal och lagersaldo används heltal (`INT`) med spärren att värdet inte får vara negativt.
* **Skydd mot att råka radera historik (`RESTRICT`):**
  Jag har lagt in en regel som stoppar radering av en kund eller en bok om de redan finns med i en gammal beställning. På så sätt försvinner aldrig historiken över vem som har handlat vad.

---

## Köra SQL-filen
1. Öppna MySQL Workbench.
2. Öppna filen `inlamning1.sql` och kör hela skriptet. Då skapas databasen `liten_bokhandel` med alla tabeller, testdata och `SELECT`-frågor automatiskt.
