-- Фактически полученная арендная плата по городам за июнь 2025 г.
SELECT p.city_name, COUNT(*) AS payments, SUM(f.amount) AS received
FROM mart.fact_payment AS f
JOIN mart.dim_date AS d ON d.calendar_date = f.calendar_date
JOIN mart.dim_property AS p ON p.property_id = f.property_id
WHERE d.year_no = 2025 AND d.month_no = 6
GROUP BY p.city_name
ORDER BY received DESC, p.city_name;
