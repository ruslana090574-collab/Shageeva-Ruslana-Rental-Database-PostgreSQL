-- Воспроизводимый набор. Идентификаторы заданы явно для сверки результатов.
BEGIN;
INSERT INTO rental.city VALUES (1, 'Москва'), (2, 'Санкт-Петербург'), (3, 'Казань');
INSERT INTO rental.property_type VALUES (1, 'Студия'), (2, 'Квартира'), (3, 'Дом');
INSERT INTO rental.owner
SELECT n, 'Собственник ' || n, 'owner' || n || '@example.test'
FROM generate_series(1, 90) AS s(n);
INSERT INTO rental.tenant
SELECT n, 'Арендатор ' || n, 'tenant' || n || '@example.test'
FROM generate_series(1, 1500) AS s(n);
INSERT INTO rental.property
SELECT n, 1 + (n-1) % 3, 1 + ((n-1)/3) % 3, 1 + (n-1) % 90,
       'ул. Учебная, д. ' || n
FROM generate_series(1, 360) AS s(n);

-- 120 последовательных заездов на каждый объект с интервалом 5 дней.
WITH stays AS (
    SELECT k * 360 + p AS booking_id, p AS property_id,
           1 + (k * 73 + p * 11) % 1500 AS tenant_id,
           DATE '2024-01-01' + 5*k + (p % 5) AS check_in,
           1 + (k + p) % 4 AS nights, 2200 + (p % 80) * 55 AS rate
    FROM generate_series(0, 119) AS cycles(k)
    CROSS JOIN generate_series(1, 360) AS properties(p)
)
INSERT INTO rental.booking
SELECT booking_id, property_id, tenant_id, check_in, check_in + nights, nights * rate
FROM stays;

-- Каждая 10-я бронь без поступлений. Для остальных первый платёж составляет 40%.
INSERT INTO rental.payment
SELECT booking_id, 1, check_in - 2, agreed_amount * 0.40
FROM rental.booking WHERE booking_id % 10 <> 0;
-- Каждая 4-я бронь с первым платежом пока имеет только аванс.
INSERT INTO rental.payment
SELECT booking_id, 2, check_in, agreed_amount * 0.60
FROM rental.booking WHERE booking_id % 10 <> 0 AND booking_id % 4 <> 0;
COMMIT;
ANALYZE rental.city;
ANALYZE rental.property_type;
ANALYZE rental.owner;
ANALYZE rental.tenant;
ANALYZE rental.property;
ANALYZE rental.booking;
ANALYZE rental.payment;
