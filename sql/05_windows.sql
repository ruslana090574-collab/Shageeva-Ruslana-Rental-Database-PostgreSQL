-- Как менялся остаток к оплате после каждого поступления по броням 1–12?
SELECT p.booking_id, p.payment_no, p.paid_on, p.amount,
       LAG(p.paid_on) OVER chronology AS previous_paid_on,
       p.paid_on - LAG(p.paid_on) OVER chronology AS days_since_previous,
       SUM(p.amount) OVER running AS received_to_date,
       b.agreed_amount - SUM(p.amount) OVER running AS balance_after
FROM rental.payment AS p
INNER JOIN rental.booking AS b ON b.booking_id = p.booking_id
WHERE p.booking_id BETWEEN 1 AND 12
WINDOW chronology AS (PARTITION BY p.booking_id ORDER BY p.paid_on, p.payment_no),
       running AS (chronology ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)
ORDER BY p.booking_id, p.paid_on, p.payment_no;
