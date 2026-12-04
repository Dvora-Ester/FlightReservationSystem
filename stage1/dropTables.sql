-- dropTables.sql
-- מחיקת הטבלאות בסדר הפוך לסדר היצירה (מהטבלאות התלויות אל הטבלאות הבסיסיות),
-- כדי שלא תופרע אף הגבלת מפתח זר (Foreign Key).

-- 7. BaggageScan (תלויה ב-Baggage)
DROP TABLE IF EXISTS BaggageScan;

-- 6. Baggage (תלויה ב-CheckIn)
DROP TABLE IF EXISTS Baggage;

-- 5. CheckIn (תלויה ב-Ticket)
DROP TABLE IF EXISTS CheckIn;

-- 4. Ticket (תלויה ב-Passenger וב-Seat)
DROP TABLE IF EXISTS Ticket;

-- 3. Seat (תלויה ב-Flight)
DROP TABLE IF EXISTS Seat;

-- 2. Flight
DROP TABLE IF EXISTS Flight;

-- 1. Passenger
DROP TABLE IF EXISTS Passenger;
