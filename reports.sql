-- ДЗ 4. SQL-отчёты сервиса «Прокат фильмов «Кадр»

-- Отчёт 1. Итоги за ноябрь 2026: сотрудники с >= 3 выдачами
-- Период: с 2026-11-01 (включительно) по 2026-12-01 (не включительно).
SELECT
    DATE_TRUNC('month', r.rental_date)::date AS month,
    e.id AS employee_id,
    e.full_name AS employee_name,
    COUNT(*) AS rentals_count
FROM rentals r
JOIN employees e ON e.id = r.employee_id
WHERE r.rental_date >= DATE '2026-11-01'
  AND r.rental_date < DATE '2026-12-01'
GROUP BY DATE_TRUNC('month', r.rental_date)::date, e.id, e.full_name
HAVING COUNT(*) >= 3
ORDER BY month, rentals_count DESC, employee_id;



-- Отчёт 2. Просрочки выше средней на контрольную дату 2026-11-29
WITH overdue AS (
    SELECT
        r.id AS rental_id,
        r.due_date,
        r.return_date,
        (DATE '2026-11-29' - r.due_date) AS overdue_days
    FROM rentals r
    WHERE r.rental_date <= DATE '2026-11-29'
      AND r.due_date < DATE '2026-11-29'
      AND (r.return_date IS NULL OR r.return_date > DATE '2026-11-29')
)
SELECT
    rental_id,
    due_date,
    return_date,
    overdue_days
FROM overdue
WHERE overdue_days > (SELECT AVG(overdue_days) FROM overdue)
ORDER BY overdue_days DESC, rental_id;



-- Отчёт 3. Лента событий: выдачи и возвраты через UNION ALL
SELECT
    ri.issued_at AS event_time,
    'Выдача' AS event_type,
    c.inventory_number,
    f.title AS film_title,
    r.id AS rental_id
FROM rental_items ri
JOIN rentals r ON r.id = ri.rental_id
JOIN copies c ON c.id = ri.copy_id
JOIN films f ON f.id = c.film_id

UNION ALL

SELECT
    r.return_date::timestamptz AS event_time,
    'Возврат' AS event_type,
    c.inventory_number,
    f.title AS film_title,
    r.id AS rental_id
FROM rental_items ri
JOIN rentals r ON r.id = ri.rental_id
JOIN copies c ON c.id = ri.copy_id
JOIN films f ON f.id = c.film_id
WHERE r.return_date IS NOT NULL
ORDER BY event_time ASC, rental_id ASC, inventory_number ASC;