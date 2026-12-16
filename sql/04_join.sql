-- Реестр расчётов по первым 12 броням. Граница задаёт размер примера.
SELECT b.booking_id, t.full_name AS tenant, c.city_name, u.address_line,
       b.agreed_amount, COALESCE(SUM(p.amount), 0.00) AS received,
       b.agreed_amount - COALESCE(SUM(p.amount), 0.00) AS balance,
       CASE
           WHEN COUNT(p.payment_no) = 0 THEN 'Нет платежей'
           WHEN SUM(p.amount) < b.agreed_amount THEN 'Частично'
           WHEN SUM(p.amount) = b.agreed_amount THEN 'Оплачено'
           ELSE 'Переплата'
       END AS payment_status
FROM rental.booking AS b
INNER JOIN rental.tenant AS t ON t.tenant_id = b.tenant_id
INNER JOIN rental.property AS u ON u.property_id = b.property_id
INNER JOIN rental.city AS c ON c.city_id = u.city_id
LEFT JOIN rental.payment AS p ON p.booking_id = b.booking_id
WHERE b.booking_id BETWEEN 1 AND 12
GROUP BY b.booking_id, t.full_name, c.city_name, u.address_line
ORDER BY b.booking_id;
