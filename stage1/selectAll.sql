select * from baggage
select * from baggagescan
select * from checkin
select * from flight
select * from passenger
select * from seat
select * from ticket

SELECT 'baggage' AS table_name, COUNT(*) AS total_records FROM public.baggage
UNION ALL
SELECT 'baggagescan', COUNT(*) FROM public.baggagescan
UNION ALL
SELECT 'checkin', COUNT(*) FROM public.checkin
UNION ALL
SELECT 'flight', COUNT(*) FROM public.flight
UNION ALL
SELECT 'passenger', COUNT(*) FROM public.passenger
UNION ALL
SELECT 'seat', COUNT(*) FROM public.seat;
UNION ALL
SELECT 'ticket', COUNT(*) FROM public.ticket;