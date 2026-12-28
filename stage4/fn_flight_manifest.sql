-- פונקציה: רשימת נוסעי טיסה כולל צ'ק-אין, כבודה ובדיקות אבטחה. מחזירה Ref Cursor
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
