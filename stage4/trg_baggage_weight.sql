-- טריגר: בדיקת משקל כבודה והודעה על תשלום על משקל עודף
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
