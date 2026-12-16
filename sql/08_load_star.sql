-- Полное обновление учебной витрины из согласованного снимка источника.
BEGIN ISOLATION LEVEL REPEATABLE READ;
TRUNCATE mart.fact_payment, mart.dim_date, mart.dim_property, mart.dim_tenant;
INSERT INTO mart.dim_date
SELECT d::date, EXTRACT(YEAR FROM d), EXTRACT(MONTH FROM d), EXTRACT(DAY FROM d)
FROM (SELECT MIN(paid_on) AS lo, MAX(paid_on) AS hi FROM rental.payment) AS bounds
CROSS JOIN LATERAL generate_series(lo::timestamp, hi::timestamp, interval '1 day') AS dates(d);
INSERT INTO mart.dim_property
SELECT p.property_id, c.city_name, p.address_line, t.type_name, o.full_name
FROM rental.property AS p
JOIN rental.city AS c ON c.city_id = p.city_id
JOIN rental.property_type AS t ON t.type_id = p.type_id
JOIN rental.owner AS o ON o.owner_id = p.owner_id;
INSERT INTO mart.dim_tenant SELECT tenant_id, full_name FROM rental.tenant;
INSERT INTO mart.fact_payment
SELECT p.booking_id, p.payment_no, p.paid_on, b.property_id, b.tenant_id, p.amount
FROM rental.payment AS p
JOIN rental.booking AS b ON b.booking_id = p.booking_id;
COMMIT;
