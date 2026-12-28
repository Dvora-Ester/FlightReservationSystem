-- תוכנית ראשית 1: הזמנת כרטיס וחישוב סך התשלום של הנוסע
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
