-- טריגר UPDATE: מניעת שינוי לא חוקי בסטטוס טיסה והודעה על השינוי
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
