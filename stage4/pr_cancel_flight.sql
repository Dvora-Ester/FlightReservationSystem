-- פרוצדורה: ביטול טיסה, ביטול כל הכרטיסים והורדת הכבודה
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
