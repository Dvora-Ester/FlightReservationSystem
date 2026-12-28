-- פרוצדורה: הזמנת כרטיס למושב פנוי, כולל בדיקת תוקף דרכון מול מערכת האבטחה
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
    -- STRICT זורק NO_DATA_FOUND אם הטיסה לא קיימת; FOR UPDATE נועל את הטיסה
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

    -- נעילה כדי ששתי הזמנות לא יקבלו את אותו מזהה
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
