-- תוכנית ראשית 2: הצגת נוסעי הטיסה ולאחר מכן ביטולה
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
