# Flight Reservation System

A PostgreSQL project for managing passengers, flights, seats, tickets, check-ins, baggage, and baggage scans. The repository includes a React frontend prototype, database scripts, and sample data. The frontend is a prototype and is not connected to a production backend.

## Stage 2 - Screenshot Guide

In the index comparison screenshots, **A shows the query before the index is created**, and **B shows it after the index is created**:

- [Ticket index - A](./stage2/picture/a-index-ticket.jpg) / [B](./stage2/picture/b-index-ticket.jpg): finds tickets by passport number.
- [Baggage index - A](./stage2/picture/a-index-baggage.jpg) / [B](./stage2/picture/b-index-baggage.jpg): finds baggage by check-in ID.
- [Flight index - A](./stage2/picture/a-index-flight.jpg) / [B](./stage2/picture/b-index-flight.jpg): finds flights within a date range.

The [query screenshots](./stage2/picture/queries/) show two versions of each query (first and second):

- [Query 1 - first version](./stage2/picture/queries/query%201-first.jpg) and [second version](./stage2/picture/queries/query%201-second.jpg): calculates seat occupancy for each flight. The first joins seats and tickets before aggregating; the second aggregates each table separately and then joins the results.
- [Query 2 - first version](./stage2/picture/queries/query%202-first.jpg) and [second version](./stage2/picture/queries/query%202-second.jpg): finds the most expensive ticket on each flight. The first uses a subquery with MAX; the second uses the RANK window function.
- [Query 3 - first version](./stage2/picture/queries/query%203-first.jpg) and [second version](./stage2/picture/queries/query%203-second.jpg): finds passengers who have not checked in. The first uses NOT IN; the second uses NOT EXISTS.
- [Query 4 - first version](./stage2/picture/queries/query%204-first.jpg) and [second version](./stage2/picture/queries/query%204-second.jpg): shows the latest scan for each bag. The first uses MAX; the second uses ROW_NUMBER.
- [UPDATE screenshot](./stage2/picture/queries/update-first%20query.jpg): increases the price by 10% for confirmed tickets on flights in December and January.

The [original price summary](./stage2/picture/sum-price%20ticket%20acoording%20to%20status.jpg), [summary after the update within the transaction](./stage2/picture/sum-price%20ticket%20acoording%20to%20status%20after-b.jpg), and [summary after ROLLBACK](./stage2/picture/sum-price%20ticket%20acoording%20to%20status%20after-r.jpg) show that the update changes the total within the transaction, while ROLLBACK restores the original data.

## System structure

- **PostgreSQL** stores the data and enforces relationships.
- **Docker Compose** runs PostgreSQL and pgAdmin.
- **`init-db/`** creates the tables and inserts passenger data on the first database startup.
- **`data-generation/`** contains Python scripts for generating and loading data.
- **`data-files/`** contains sample CSV files.
- **`frontend/`** contains the user-interface prototype.

The database schema is defined in [`init-db/01-create-tables.sql`](./init-db/01-create-tables.sql). A passenger can have tickets; flights contain seats; tickets may have one check-in; check-ins can have baggage; and each bag can have multiple scans. The foreign keys and unique constraints enforce these relationships.

### Data Structure Diagram (DSD)

![Data Structure Diagram](./pictures/ERD-DSD.png)

### Entity Relationship Diagram (ERD)

![Entity Relationship Diagram](./pictures/ERD.jpg)

## Setup

1. Configure the required database and pgAdmin environment variables locally. Do not share passwords or commit secrets.
2. From the project root, start the services:

   ```console
   docker compose up -d
   ```

3. Open pgAdmin at `http://localhost:8080`. Register the database using the credentials configured for PostgreSQL.

The initialization SQL runs only when PostgreSQL starts with a new, empty data volume.

## Data population

The project uses SQL, Python, and CSV files to populate the database:

1. **SQL:** On first startup, `init-db/02-Passenger.sql` inserts 500 passengers.
2. **Python:** Run `python data-generation\generate.py` from the project root to generate flights, seats, and tickets for existing passengers.
3. **CSV:** Run `python data-generation\load_csv.py` from the project root to load check-in, baggage, and baggage-scan data from `data-files/`. Load parent records first. The loader appends rows, so do not import the same files twice.

The CSV files contain 500 check-ins, 500 baggage records, and 1,000 scans. Optional baggage-handling values include blanks, which are loaded as `NULL`. The Python script `generate_csv_files.py` can create new CSV files from existing tickets.

The screenshots below show the prototype and example records. They are not screenshots of the SQL or CSV import operations.
![Dashboard records](./pictures/DASHBOARD.png)

![Reservation workflow](./pictures/PROCESS.png)

![Passenger records](./pictures/PASSENGERS.png)

![Tickets records](./pictures/TICKEY.png)

![Baggege records](./pictures/BAGGEGE.png)

![BaggegeScan records](./pictures/SCAN.png)

![Flight records](./pictures/FLIGHT.png)

![Seat records](./pictures/SEAT.png)

![Checkin records](./pictures/CHECKIN.png)

## Normalization

Each table is in BCNF: the determinants listed below are candidate keys or superkeys.

| Table | Functional dependency |
| --- | --- |
| Passenger | `passport_number` → passenger details |
| Flight | `flight_id` → flight details |
| Seat | `(flight_id, seat_number)` → seat class, position |
| Ticket | `ticket_id` and `(flight_id, seat_number)` → ticket details |
| CheckIn | `checkin_id` and `ticket_id` → check-in details |
| Baggage | `baggage_id` → baggage details |
| BaggageScan | `(baggage_id, scan_seq)` → scan details |

`Passenger.preferences` and `Baggage.special_handling` are treated as single JSON values.

## Backup and restore

PostgreSQL data persists in a Docker volume, but a volume is not a separate backup. The project includes a PostgreSQL custom-format backup at [`backup/flight_reservation.backup`](./backup/flight_reservation.backup). This format includes the database structure and data.

To create a backup in pgAdmin, right-click the database, select **Backup**, choose **Custom**, and save the file. To restore, create an empty database, select **Restore**, choose the backup file, and verify the restored tables and records.

The screenshot shows pgAdmin query results used to verify restored tables and record counts. It does not show the Restore dialog or completion message.

![Post-restore verification](./pictures/תהליך%20שחזור.jpg)

## Stage 3: Integration and Views

Integration of our Flight Reservation System with the Security Check system
(SecurityCheckDB) using foreign tables (postgres_fdw).
The `passenger_link` table connects passengers between the two databases.

### Files (stage3 folder)
- `Integrate.sql` - connection, foreign tables, linking table and trigger
- `Views.sql` - two views and four queries on them
- `backup3` - backup of the main database
- `Project_Report_Stage_3` - Stage 3 report
- DSD and ERD diagrams

### Restore instructions
1. Create a database named `security_db` and restore the Security system backup into it.
2. Restore `backup3` into the main database using `pg_restore`.
3. Recreate the user mapping (not included in the backup for security reasons):

       CREATE USER MAPPING FOR CURRENT_USER
           SERVER security_server
           OPTIONS (user 'DB_USER', password 'DB_PASSWORD');


# Project Report – Stage 4: PL/pgSQL Programming

In this stage we wrote programs on the integrated database (the flight system and the security check system) built in Stage 3: 2 functions, 2 procedures, 2 triggers and 2 main programs.

No changes were made to the table structure in this stage, so there is no `AlterTable.sql` file.

## Table of Contents

1. [Function 1: `fn_flight_manifest`](#fn_flight_manifest)
2. [Function 2: `fn_passenger_total`](#fn_passenger_total)
3. [Procedure 1: `pr_book_ticket`](#pr_book_ticket)
4. [Procedure 2: `pr_cancel_flight`](#pr_cancel_flight)
5. [Trigger 1: `trg_baggage_weight`](#trg_baggage_weight)
6. [Trigger 2 (UPDATE): `trg_flight_update`](#trg_flight_update)
7. [Main Program 1: `main_booking`](#main_booking)
8. [Main Program 2: `main_cancel_flight`](#main_cancel_flight)

<a id="fn_flight_manifest"></a>

## Function 1: `fn_flight_manifest`

File: [`fn_flight_manifest.sql`](./fn_flight_manifest.sql)

### Description

Receives a flight ID and returns a **Ref Cursor** with the passenger list: ticket ID, name, seat, ticket status, check-in indication, number of bags and number of security checks (from the security system, through `passenger_link`). Raises an exception if the flight does not exist.

**Elements:** Ref Cursor, branching, exception, query on the integrated database.

### Code

```sql
-- Function: flight passenger list with check-in, baggage and security checks. Returns a Ref Cursor
CREATE OR REPLACE FUNCTION fn_flight_manifest(p_flight_id INT)
RETURNS REFCURSOR AS $$
DECLARE
    v_cursor REFCURSOR := 'manifest_cursor';
BEGIN
    IF NOT EXISTS (SELECT 1 FROM flight WHERE flight_id = p_flight_id) THEN
        RAISE EXCEPTION 'Flight % does not exist', p_flight_id
            USING ERRCODE = 'no_data_found';
    END IF;

    OPEN v_cursor FOR
        SELECT t.ticket_id,
               p.first_name || ' ' || p.last_name AS passenger_name,
               t.seat_number,
               t.ticket_status,
               c.checkin_id IS NOT NULL AS checked_in,
               (SELECT COUNT(*) FROM baggage b WHERE b.checkin_id = c.checkin_id) AS bags,
               (SELECT COUNT(*)
                  FROM passenger_link l
                  JOIN security.security_checks sc ON sc.passenger_id = l.security_passenger_id
                 WHERE l.passport_number = p.passport_number) AS security_checks
          FROM ticket t
          JOIN passenger p ON p.passport_number = t.passport_number
          LEFT JOIN checkin c ON c.ticket_id = t.ticket_id
         WHERE t.flight_id = p_flight_id
         ORDER BY t.seat_number;

    RETURN v_cursor;
END;
$$ LANGUAGE plpgsql;
```

### Proof of Execution

**Screenshot 1**

![Screenshot 1](./pictures/fn_flight_manifest.png)

**Screenshot 2**

![Screenshot 2](./pictures/fn_flight_manifest1.png)

**Screenshot 3**

![Screenshot 3](./pictures/fn_flight_manifest2.png)

**Screenshot 4**

![Screenshot 4](./pictures/fn_flight_manifest3.png)

<a id="fn_passenger_total"></a>

## Function 2: `fn_passenger_total`

File: [`fn_passenger_total.sql`](./fn_passenger_total.sql)

### Description

Receives a passport number and returns the passenger's total payment: ticket prices plus excess baggage fees (10 per kg above 23, rounded up). Cancelled tickets are skipped. Raises an exception if the passenger does not exist.

**Elements:** explicit cursor, loop, record, branching, exception.

### Code

```sql
-- Function: total amount paid by a passenger (tickets + excess baggage) using an explicit cursor
CREATE OR REPLACE FUNCTION fn_passenger_total(p_passport VARCHAR)
RETURNS NUMERIC AS $$
DECLARE
    cur_tickets CURSOR FOR
        SELECT ticket_id, price, ticket_status
          FROM ticket
         WHERE passport_number = p_passport
         ORDER BY ticket_id;
    r_ticket RECORD;
    v_fees   NUMERIC;
    v_total  NUMERIC := 0;
BEGIN
    IF NOT EXISTS (SELECT 1 FROM passenger WHERE passport_number = p_passport) THEN
        RAISE EXCEPTION 'Passenger % does not exist', p_passport
            USING ERRCODE = 'no_data_found';
    END IF;

    OPEN cur_tickets;
    LOOP
        FETCH cur_tickets INTO r_ticket;
        EXIT WHEN NOT FOUND;

        IF r_ticket.ticket_status = 'Cancelled' THEN
            RAISE NOTICE 'Ticket % is cancelled, skipped', r_ticket.ticket_id;
            CONTINUE;
        END IF;

        SELECT COALESCE(SUM(GREATEST(CEIL(b.weight_kg - 23), 0) * 10), 0) INTO v_fees
          FROM checkin c
          JOIN baggage b ON b.checkin_id = c.checkin_id
         WHERE c.ticket_id = r_ticket.ticket_id;

        v_total := v_total + r_ticket.price + v_fees;
        RAISE NOTICE 'Ticket %: price %, baggage fees %',
            r_ticket.ticket_id, r_ticket.price, v_fees;
    END LOOP;
    CLOSE cur_tickets;

    RETURN v_total;
END;
$$ LANGUAGE plpgsql;
```

### Proof of Execution

**Screenshot 1**

![Screenshot 1](./pictures/fn_passenger_total.png)

**Screenshot 2**

![Screenshot 2](./pictures/fn_passenger_total1.png)

**Exception**

![Exception](./pictures/fn_passenger_total_err.png)

<a id="pr_book_ticket"></a>

## Procedure 1: `pr_book_ticket`

File: [`pr_book_ticket.sql`](./pr_book_ticket.sql)

### Description

Books a ticket for a passenger. It checks that the flight exists and is open for booking, that the passport (according to the security system data) is valid on the flight date and that the fare class is known. It then finds a free seat, sets the price to the average price of the same fare class and inserts a new ticket. The ticket ID is returned through an `INOUT` parameter.

**Elements:** explicit cursor with a parameter, DML (`INSERT`), record (`%ROWTYPE`), `CASE`, exception handling, locks.

### Code

```sql
-- Procedure: book a ticket on a free seat, including a passport validity check against the security system
CREATE OR REPLACE PROCEDURE pr_book_ticket(
    p_passport VARCHAR, p_flight_id INT, p_fare_class VARCHAR,
    INOUT p_ticket_id VARCHAR DEFAULT NULL)
AS $$
DECLARE
    r_flight     flight%ROWTYPE;
    v_seat_class VARCHAR(30);
    v_seat       VARCHAR(10);
    v_price      NUMERIC(10,2);
    cur_free CURSOR (c_class VARCHAR) FOR
        SELECT s.seat_number
          FROM seat s
         WHERE s.flight_id = p_flight_id
           AND s.seat_class = c_class
           AND NOT EXISTS (SELECT 1 FROM ticket t
                            WHERE t.flight_id = s.flight_id
                              AND t.seat_number = s.seat_number)
         ORDER BY s.seat_number
         LIMIT 1;
BEGIN
    -- STRICT raises NO_DATA_FOUND if the flight does not exist; FOR UPDATE locks the flight
    SELECT * INTO STRICT r_flight FROM flight WHERE flight_id = p_flight_id FOR UPDATE;

    IF r_flight.flight_status IN ('Departed', 'Cancelled') THEN
        RAISE EXCEPTION 'Cannot book, flight % is %', p_flight_id, r_flight.flight_status;
    END IF;

    IF EXISTS (SELECT 1
                 FROM passenger_link l
                 JOIN security.travel_documents d ON d.passenger_id = l.security_passenger_id
                WHERE l.passport_number = p_passport
                  AND d.document_number = p_passport
                  AND d.valid_to < r_flight.departure_date) THEN
        RAISE EXCEPTION 'Passport % expires before the flight', p_passport;
    END IF;

    CASE
        WHEN p_fare_class IN ('Business', 'First') THEN v_seat_class := 'Business';
        WHEN p_fare_class LIKE 'Economy%' THEN v_seat_class := 'Economy';
        ELSE RAISE EXCEPTION 'Unknown fare class %', p_fare_class;
    END CASE;

    OPEN cur_free(v_seat_class);
    FETCH cur_free INTO v_seat;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'No free % seat on flight %', v_seat_class, p_flight_id;
    END IF;
    CLOSE cur_free;

    SELECT COALESCE(ROUND(AVG(price), 2), 500) INTO v_price
      FROM ticket WHERE fare_class = p_fare_class;

    -- Lock so that two bookings cannot get the same ticket ID
    LOCK TABLE ticket IN SHARE ROW EXCLUSIVE MODE;
    SELECT 'TKT-' || (COALESCE(MAX(substring(ticket_id FROM '\d+$')::BIGINT), 1000) + 1)
      INTO p_ticket_id
      FROM ticket;

    INSERT INTO ticket (ticket_id, passport_number, flight_id, seat_number,
                        booking_date, fare_class, price, ticket_status)
    VALUES (p_ticket_id, p_passport, p_flight_id, v_seat,
            CURRENT_DATE, p_fare_class, v_price, 'Confirmed');

    RAISE NOTICE 'Booked %: flight %, seat %, price %',
        p_ticket_id, p_flight_id, v_seat, v_price;
EXCEPTION
    WHEN no_data_found THEN
        RAISE EXCEPTION 'Flight % does not exist', p_flight_id;
    WHEN foreign_key_violation THEN
        RAISE EXCEPTION 'Passenger % does not exist', p_passport;
END;
$$ LANGUAGE plpgsql;
```

### Proof of Execution

**Screenshot 1**

![Screenshot 1](./pictures/pr_book_ticket.png)

**Screenshot 2**

![Screenshot 2](./pictures/pr_book_ticket1.png)

**Screenshot 3**

![Screenshot 3](./pictures/pr_book_ticket2.png)

**Screenshot 4**

![Screenshot 4](./pictures/pr_book_ticket3.png)

**Exception**

![Exception](./pictures/pr_book_ticket_err.png)

<a id="pr_cancel_flight"></a>

## Procedure 2: `pr_cancel_flight`

File: [`pr_cancel_flight.sql`](./pr_cancel_flight.sql)

### Description

Cancels a flight: sets the flight status to `Cancelled`, cancels all its tickets and marks the baggage as `Offloaded`. A flight that does not exist, has departed or is already cancelled cannot be cancelled.

**Elements:** implicit cursor (`FOR` loop), DML (`UPDATE`), record, branching, exception.

### Code

```sql
-- Procedure: cancel a flight, cancel all its tickets and offload the baggage
CREATE OR REPLACE PROCEDURE pr_cancel_flight(p_flight_id INT)
AS $$
DECLARE
    r_ticket  RECORD;
    v_status  VARCHAR(30);
    v_tickets INT := 0;
    v_bags    INT := 0;
    v_rows    INT;
BEGIN
    SELECT flight_status INTO STRICT v_status
      FROM flight WHERE flight_id = p_flight_id FOR UPDATE;

    IF v_status IN ('Departed', 'Cancelled') THEN
        RAISE EXCEPTION 'Flight % is already %', p_flight_id, v_status;
    END IF;

    UPDATE flight SET flight_status = 'Cancelled' WHERE flight_id = p_flight_id;

    FOR r_ticket IN
        SELECT ticket_id FROM ticket
         WHERE flight_id = p_flight_id AND ticket_status <> 'Cancelled'
    LOOP
        UPDATE ticket SET ticket_status = 'Cancelled' WHERE ticket_id = r_ticket.ticket_id;
        v_tickets := v_tickets + 1;

        UPDATE baggage b SET status = 'Offloaded'
          FROM checkin c
         WHERE b.checkin_id = c.checkin_id AND c.ticket_id = r_ticket.ticket_id;
        GET DIAGNOSTICS v_rows = ROW_COUNT;
        v_bags := v_bags + v_rows;
    END LOOP;

    RAISE NOTICE 'Flight % cancelled: % tickets, % bags offloaded',
        p_flight_id, v_tickets, v_bags;
EXCEPTION
    WHEN no_data_found THEN
        RAISE EXCEPTION 'Flight % does not exist', p_flight_id;
END;
$$ LANGUAGE plpgsql;
```

### Proof of Execution

**Screenshot 1**

![Screenshot 1](./pictures/pr_cancel_flight.png)

**Screenshot 2**

![Screenshot 2](./pictures/pr_cancel_flight1.png)

**Exception**

![Exception](./pictures/pr_cancel_flight_err.png)

<a id="trg_baggage_weight"></a>

## Trigger 1: `trg_baggage_weight`

File: [`trg_baggage_weight.sql`](./trg_baggage_weight.sql)

### Description

Fires before an `INSERT` or an `UPDATE` of a bag's weight. A weight above 60 kg is blocked with an exception, and a weight above 23 kg displays the excess weight fee.

**Elements:** trigger, branching, constants, exception.

### Code

```sql
-- Trigger: check baggage weight and report the excess weight fee
CREATE OR REPLACE FUNCTION trg_fn_baggage_weight()
RETURNS TRIGGER AS $$
DECLARE
    c_free  CONSTANT NUMERIC := 23;
    c_max   CONSTANT NUMERIC := 60;
    c_price CONSTANT NUMERIC := 10;
BEGIN
    IF NEW.weight_kg > c_max THEN
        RAISE EXCEPTION 'Baggage % weighs % kg, maximum is % kg',
            NEW.baggage_id, NEW.weight_kg, c_max;
    ELSIF NEW.weight_kg > c_free THEN
        RAISE NOTICE 'Baggage % is overweight, fee: %',
            NEW.baggage_id, CEIL(NEW.weight_kg - c_free) * c_price;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_baggage_weight ON baggage;
CREATE TRIGGER trg_baggage_weight
    BEFORE INSERT OR UPDATE OF weight_kg ON baggage
    FOR EACH ROW EXECUTE FUNCTION trg_fn_baggage_weight();
```

### Proof of Execution

**Screenshot 1**

![Screenshot 1](./pictures/trg_baggage_weight.png)

**Screenshot 2**

![Screenshot 2](./pictures/trg_baggage_weight1.png)

**Screenshot 3**

![Screenshot 3](./pictures/trg_baggage_weight2.png)

<a id="trg_flight_update"></a>

## Trigger 2 (UPDATE): `trg_flight_update`

File: [`trg_flight_update.sql`](./trg_flight_update.sql)

### Description

Fires before an `UPDATE` on the flight table. It blocks status changes of a departed or cancelled flight, and displays a message when the status, departure date or departure time changes.

**Elements:** `UPDATE` trigger, `OLD` and `NEW`, branching, exception.

### Code

```sql
-- UPDATE trigger: block illegal flight status changes and report updates
CREATE OR REPLACE FUNCTION trg_fn_flight_update()
RETURNS TRIGGER AS $$
BEGIN
    IF OLD.flight_status IN ('Departed', 'Cancelled')
       AND NEW.flight_status <> OLD.flight_status THEN
        RAISE EXCEPTION 'Flight % is %, its status cannot be changed',
            OLD.flight_id, OLD.flight_status;
    END IF;

    IF (OLD.flight_status, OLD.departure_date, OLD.departure_time)
       IS DISTINCT FROM (NEW.flight_status, NEW.departure_date, NEW.departure_time) THEN
        RAISE NOTICE 'Flight % updated: status % -> %, departure % -> %',
            OLD.flight_id, OLD.flight_status, NEW.flight_status,
            OLD.departure_date + OLD.departure_time,
            NEW.departure_date + NEW.departure_time;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_flight_update ON flight;
CREATE TRIGGER trg_flight_update
    BEFORE UPDATE ON flight
    FOR EACH ROW EXECUTE FUNCTION trg_fn_flight_update();
```

### Proof of Execution

**Screenshot 1**

![Screenshot 1](picture/trg_flight_update.png)

<a id="main_booking"></a>

## Main Program 1: `main_booking`

File: [`main_booking.sql`](./main_booking.sql)

### Description

Finds the first open flight with a free Economy seat, books a ticket on it for a passenger using `pr_book_ticket`, and displays the passenger's total payment using `fn_passenger_total`. Errors are caught and displayed as a message.

### Code

```sql
-- Main program 1: book a ticket and calculate the passenger's total payment
DO $$
DECLARE
    v_passport VARCHAR := '0974248666';
    v_flight   INT;
    v_ticket   VARCHAR;
BEGIN
    SELECT f.flight_id INTO v_flight
      FROM flight f
     WHERE f.flight_status NOT IN ('Departed', 'Cancelled')
       AND EXISTS (SELECT 1 FROM seat s
                    WHERE s.flight_id = f.flight_id AND s.seat_class = 'Economy'
                      AND NOT EXISTS (SELECT 1 FROM ticket t
                                       WHERE t.flight_id = s.flight_id
                                         AND t.seat_number = s.seat_number))
     ORDER BY f.flight_id
     LIMIT 1;

    CALL pr_book_ticket(v_passport, v_flight, 'Economy', v_ticket);
    RAISE NOTICE 'Total for passenger %: %', v_passport, fn_passenger_total(v_passport);
EXCEPTION
    WHEN OTHERS THEN
        RAISE NOTICE 'Booking failed: %', SQLERRM;
END;
$$;
```

### Proof of Execution

**Execution of main program 1**

![Execution of main program 1](./pictures/MAIN1.png)

<a id="main_cancel_flight"></a>

## Main Program 2: `main_cancel_flight`

File: [`main_cancel_flight.sql`](./main_cancel_flight.sql)

### Description

Gets the passenger list of flight 1 from `fn_flight_manifest`, loops over it, displays the first five passengers and the total count, and then cancels the flight using `pr_cancel_flight`. Errors are caught and displayed as a message.

### Code

```sql
-- Main program 2: show the flight's passengers, then cancel the flight
DO $$
DECLARE
    v_flight INT := 1;
    v_cursor REFCURSOR;
    r_row    RECORD;
    v_count  INT := 0;
BEGIN
    v_cursor := fn_flight_manifest(v_flight);
    LOOP
        FETCH v_cursor INTO r_row;
        EXIT WHEN NOT FOUND;
        v_count := v_count + 1;
        IF v_count <= 5 THEN
            RAISE NOTICE '% | % | seat % | checked in: % | bags: %',
                r_row.ticket_id, r_row.passenger_name, r_row.seat_number,
                r_row.checked_in, r_row.bags;
        END IF;
    END LOOP;
    CLOSE v_cursor;
    RAISE NOTICE 'Passengers on flight %: %', v_flight, v_count;

    CALL pr_cancel_flight(v_flight);
EXCEPTION
    WHEN OTHERS THEN
        RAISE NOTICE 'Cancel failed: %', SQLERRM;
END;
$$;
```

### Proof of Execution

**Execution of main program 2**

![Execution of main program 2](./pictures/MAIN2.png)

## Backup

The updated database backup is in the file `backup4`.        