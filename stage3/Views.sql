-- Views.sql  (להריץ במאגר המשולב, אחרי Integrate.sql)

-- מבט 1: האגף שלנו (טיסות) - כרטיסים עם פרטי הנוסע, הטיסה והמושב
CREATE OR REPLACE VIEW v_passenger_tickets AS
SELECT t.ticket_id,
       p.passport_number,
       p.first_name || ' ' || p.last_name AS passenger_name,
       f.flight_id,
       f.flight_name,
       f.destination,
       f.departure_date,
       s.seat_number,
       s.seat_class,
       t.price,
       t.ticket_status
FROM ticket t
JOIN passenger p ON p.passport_number = t.passport_number
JOIN flight f    ON f.flight_id = t.flight_id
JOIN seat s      ON s.flight_id = t.flight_id
                AND s.seat_number = t.seat_number;

SELECT * FROM v_passenger_tickets LIMIT 10;

-- שאילתה 1.1: עשרת היעדים עם ההכנסה הגבוהה ביותר
SELECT destination,
       COUNT(*)   AS tickets,
       SUM(price) AS revenue
FROM v_passenger_tickets
GROUP BY destination
ORDER BY revenue DESC
LIMIT 10;

-- שאילתה 1.2: עשרת הנוסעים שהוציאו הכי הרבה על כרטיסים
SELECT passport_number, passenger_name,
       COUNT(*)   AS tickets,
       SUM(price) AS total_paid
FROM v_passenger_tickets
GROUP BY passport_number, passenger_name
ORDER BY total_paid DESC
LIMIT 10;

-- מבט 2: האגף שקיבלנו (בידוק) - בדיקות עם הנוסע, העובד והעמדה
CREATE OR REPLACE VIEW v_security_check_details AS
SELECT c.check_id,
       c.check_date,
       c.check_time,
       c.check_result,
       p.passenger_id,
       p.full_name AS passenger_name,
       st.staff_id,
       st.first_name || ' ' || st.last_name AS staff_name,
       cp.checkpoint_id,
       cp.checkpoint_name,
       cp.terminal_number
FROM security.security_checks c
JOIN security.passengers p            ON p.passenger_id = c.passenger_id
JOIN security.security_staff st       ON st.staff_id = c.staff_id
JOIN security.security_checkpoints cp ON cp.checkpoint_id = c.checkpoint_id;

SELECT * FROM v_security_check_details LIMIT 10;

-- שאילתה 2.1: התפלגות תוצאות הבדיקה בכל טרמינל
SELECT terminal_number, check_result, COUNT(*) AS checks
FROM v_security_check_details
GROUP BY terminal_number, check_result
ORDER BY terminal_number, checks DESC;

-- שאילתה 2.2: עשרת העובדים שביצעו הכי הרבה בדיקות
SELECT staff_id, staff_name, COUNT(*) AS checks
FROM v_security_check_details
GROUP BY staff_id, staff_name
ORDER BY checks DESC
LIMIT 10;
