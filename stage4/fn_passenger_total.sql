-- פונקציה: סך התשלום של נוסע (כרטיסים + משקל עודף) בעזרת Cursor מפורש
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
