-- Запускать целиком. В конце индекс остаётся в учебной базе.
-- При повторном замере удаляется только индекс этого эксперимента.
DROP INDEX IF EXISTS rental.ix_payment_paid_on;
ANALYZE rental.payment;
PREPARE top_properties AS
WITH receipts AS (
    SELECT b.property_id, SUM(p.amount) AS received, COUNT(*) AS payments
    FROM rental.payment AS p
    INNER JOIN rental.booking AS b ON b.booking_id = p.booking_id
    WHERE p.paid_on >= DATE '2025-06-09' AND p.paid_on < DATE '2025-06-16'
    GROUP BY b.property_id
)
SELECT r.property_id, c.city_name, u.address_line, r.payments, r.received
FROM receipts AS r
INNER JOIN rental.property AS u ON u.property_id = r.property_id
INNER JOIN rental.city AS c ON c.city_id = u.city_id
ORDER BY r.received DESC, r.property_id
LIMIT 5;

-- По два запуска на этап. Сравниваем вторые планы с прогретыми данными.
EXPLAIN (ANALYZE, BUFFERS) EXECUTE top_properties;
EXPLAIN (ANALYZE, BUFFERS) EXECUTE top_properties;
CREATE INDEX ix_payment_paid_on ON rental.payment (paid_on);
EXPLAIN (ANALYZE, BUFFERS) EXECUTE top_properties;
EXPLAIN (ANALYZE, BUFFERS) EXECUTE top_properties;
DEALLOCATE top_properties;
