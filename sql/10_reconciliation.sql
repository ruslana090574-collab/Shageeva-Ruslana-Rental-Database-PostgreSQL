-- Контроль числа строк, суммы и соответствия ключей и реквизитов каждой операции.
WITH source_rows AS (
    SELECT p.booking_id, p.payment_no, p.paid_on, b.property_id, b.tenant_id, p.amount
    FROM rental.payment AS p JOIN rental.booking AS b USING (booking_id)
), differences AS (
    SELECT s.booking_id AS src_id, f.booking_id AS mart_id
    FROM source_rows AS s
    FULL JOIN mart.fact_payment AS f USING (booking_id, payment_no)
    WHERE s.booking_id IS NULL OR f.booking_id IS NULL
       OR (s.paid_on, s.property_id, s.tenant_id, s.amount)
          IS DISTINCT FROM (f.calendar_date, f.property_id, f.tenant_id, f.amount)
)
SELECT (SELECT COUNT(*) FROM source_rows) AS source_count,
       (SELECT COUNT(*) FROM mart.fact_payment) AS fact_count,
       (SELECT COALESCE(SUM(amount), 0) FROM source_rows) AS source_amount,
       (SELECT COALESCE(SUM(amount), 0) FROM mart.fact_payment) AS fact_amount,
       (SELECT COUNT(*) FROM differences) AS different_rows;
