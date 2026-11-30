# Inl-mning1
Inlämning 1 till kursen Databaser

Marwan Ouadi, YH26

Inlämning 1: Databasdesign – Liten Bokhandel

Översikt
Detta projekt innehåller ett ER-diagram samt en relationsdatabas i SQL för en mindre bokhandel. Systemet hanterar bokhandelns sortiment och lagersaldo, kundregister, beställningar samt enskilda orderrader.

ER-diagram
![ER-diagram för Liten Bokhandel](images/er-diagram.png)

Entiteter, Nycklar och Kardinaliteter

Databasen består av fyra tabeller som motsvarar entiteterna i ER-diagrammet:

1. **`Customers`**
   * **Primärnyckel (PK):** `CustomerID`
   * **Unik nyckel (UK):** `Email`
   * **Attribut:** `Name`, `Email`, `Phone`, `Address`
2. **`Books`**
   * **Primärnyckel (PK):** `ISBN`
   * **Attribut:** `Title`, `Author`, `Price`, `StockQuantity`
3. **`Orders`**
   * **Primärnyckel (PK):** `OrderID`
   * **Främmande nyckel (FK):** `CustomerID` → refererar till `Customers(CustomerID)`
   * **Attribut:** `CustomerID`, `OrderDate`, `TotalAmount`
4. **`OrderItems`** (Kopplingstabell / Associativ entitet)
   * **Primärnyckel (PK):** `OrderItemID`
   * **Främmande nycklar (FK):** `OrderID` → refererar till `Orders(OrderID)`, `ISBN` → refererar till `Books(ISBN)`
   * **Unik kombination (UK):** `(OrderID, ISBN)`
   * **Attribut:** `OrderID`, `ISBN`, `Quantity`, `UnitPrice`

### Tolkning av relationer ($1:N$)
* **`Customers` – `Orders` ($1:N$):** En kund (`1`) kan lägga noll eller flera beställningar (`N`), medan varje beställning tillhör exakt en kund via `CustomerID(FK)`.
* **`Orders` – `OrderItems` ($1:N$):** En beställning (`1`) innehåller en eller flera orderrader (`N`), kopplade via `OrderID(FK)`.
* **`Books` – `OrderItems` ($1:N$):** En bok (`1`) kan ingå i många orderrader över tid (`N`), kopplade via `ISBN(FK)`.
* **Många-till-många ($M:N$):** Eftersom en beställning kan innehålla flera böcker och en bok kan finnas i flera beställningar har relationen lösts upp med kopplingstabellen `OrderItems`.

---

## Motivering av designval

* **Val av primärnycklar (`CustomerID`, `OrderID`, `OrderItemID` och `ISBN`):**
  För kunder, beställningar och orderrader används automatiskt uppräknande heltal (`AUTO_INCREMENT`) som surrogatnycklar för snabb indexering vid `JOIN`-operationer. För böcker används `ISBN` som naturlig primärnyckel eftersom varje bokutgåva redan har ett globalt unikt ISBN-nummer.
* **Historisk prissättning (`UnitPrice` i `OrderItems`):**
  Bokens aktuella butikspris lagras i `Books(Price)`, medan det faktiska inköpspriset vid köptillfället sparas i `OrderItems(UnitPrice)`. På så sätt påverkas inte historiska ordrar eller kvitton om bokhandeln ändrar priset på en bok i framtiden.
* **Sammansatt unik begränsning i `OrderItems`:**
  Även om `OrderItemID` är primärnyckel används `UNIQUE (OrderID, ISBN)` för att garantera att samma bok inte kan registreras på två separata rader i samma order – istället ska `Quantity` ökas.
* **Hantering av `TotalAmount` (3NF-avvägning):**
  I en strikt normaliserad databas (3NF) är `TotalAmount` i `Orders` ett härlett värde som kan beräknas via `SUM(Quantity * UnitPrice)` från `OrderItems`. Attributet finns ändå med i `Orders` enligt kravspecifikationen för att möjliggöra snabba utläsningar av orderhistorik utan att behöva aggregera samtliga orderrader vid varje sökning.
* **Datatyper och integritetsregler (`DECIMAL`, `CHECK`, `RESTRICT`/`CASCADE`):**
  * `DECIMAL(10, 2)` används för priser och belopp för att undvika avrundningsfel som uppstår med flyttal (`FLOAT`).
  * `CHECK`-villkor förhindrar negativa priser, negativt lagersaldo eller orderrader med `Quantity <= 0`.
  * `ON DELETE RESTRICT` på `Orders` och `Books` förhindrar att kunder med orderhistorik eller sålda böcker raderas av misstag. `ON DELETE CASCADE` på relationen mellan `Orders` och `OrderItems` gör att orderrader städas upp automatiskt om en hel order tas bort.
* **Vidareutveckling inför projektet:**
  Om systemet skalas upp bör `Name` och `Address` i `Customers` delas upp i atomära kolumner (`FirstName`, `LastName`, `StreetAddress`, `PostalCode`, `City`) enligt första normalformen (1NF), samt `Author` brytas ut till en egen `Authors`-tabell med en kopplingstabell för att hantera böcker med flera författare.

## Körinstruktioner
1. Öppna MySQL Workbench
2. Kör hela filen `inlamning1.sql`. Skriptet skapar databasen `liten_bokhandel`, bygger alla tabeller, lägger in testdata och kör verifierande `SELECT`-frågor.
