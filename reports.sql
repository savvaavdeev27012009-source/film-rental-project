-- ДЗ 4. SQL-отчёты сервиса «Прокат фильмов «Кадр»
-- Исправленная версия по замечаниям преподавателя

-- ВАЖНО: перед проверкой в таблице rentals строка id = 21 должна иметь:
-- return_date = DATE '2026-11-30', status = 'completed'
-- (соответствующее изменение внесено в seed.sql и применено UPDATE-запросом)
-- UPDATE rentals SET return_date = DATE '2026-11-30', status = 'completed' WHERE id = 21;



-- ОТЧЁТ 1. Итоги за ноябрь 2026: сотрудники с >= 3 выдачами
-- Период: 2026-11-01 включительно, 2026-12-01 не включительно.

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

-- Ожидаемый результат (порог >= 3):
-- 1 | Мария Орлова | 4
-- 2 | Иван Левин   | 3



-- ПРОВЕРКА HAVING (замечание преподавателя)
-- Тот же запрос, но с порогом >= 2.
-- Показывает, кто исключается при повышении порога со 2 до 3.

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
HAVING COUNT(*) >= 2
ORDER BY month, rentals_count DESC, employee_id;

-- Ожидаемый результат (порог >= 2):
-- 1 | Мария Орлова   | 4
-- 2 | Иван Левин     | 3
-- 3 | Алексей Соколов | 2
--
-- При повышении порога со 2 до 3 исключается:
-- Алексей Соколов (employee_id = 3, 2 выдачи за ноябрь).



-- ОТЧЁТ 2. Просрочки выше средней на контрольную дату 2026-11-29
-- Учитываются выдачи, сделанные к 2026-11-29, у которых due_date < 2026-11-29
-- и либо return_date IS NULL, либо return_date > 2026-11-29.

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

-- Ожидаемый результат:
-- 11 | 2026-11-11 | NULL       | 18
-- 14 | 2026-11-15 | NULL       | 14



-- ПРОВЕРКА ПРОСРОЧКИ И СРЕДНЕГО (замечание преподавателя)
-- Диагностический запрос по всем 4 выдачам из выборки.
-- Явно показывает, что выдача №21 с return_date = 2026-11-30
-- на 2026-11-29 ещё не возвращена и участвует в расчёте средней.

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
    overdue_days,
    ROUND(AVG(overdue_days) OVER (), 2) AS avg_overdue_days,
    CASE
        WHEN overdue_days > AVG(overdue_days) OVER () THEN 'выше средней'
        ELSE 'не выше средней'
    END AS comparison_with_avg
FROM overdue
ORDER BY overdue_days DESC, rental_id;

-- Ожидаемый результат (после изменения №21):
-- 11 | 2026-11-11 | NULL       | 18 | 10.75 | выше средней
-- 14 | 2026-11-15 | NULL       | 14 | 10.75 | выше средней
-- 18 | 2026-11-19 | NULL       | 10 | 10.75 | не выше средней
-- 21 | 2026-11-28 | 2026-11-30 |  1 | 10.75 | не выше средней
--
-- Ручной расчёт:
-- №11: 29.11.2026 - 11.11.2026 = 18 дней
-- №14: 29.11.2026 - 15.11.2026 = 14 дней
-- №18: 29.11.2026 - 19.11.2026 = 10 дней
-- №21: 29.11.2026 - 28.11.2026 = 1 день
-- Среднее: (18 + 14 + 10 + 1) / 4 = 43 / 4 = 10.75



-- ОТЧЁТ 3. Лента событий: выдачи и возвраты через UNION ALL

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



-- ПРОВЕРКА ЛЕНТЫ: количество событий каждого типа
-- Показывает, что после изменения №21 стало 24 выдачи и 20 возвратов
-- (итого 44 события).

WITH events AS (
    SELECT
        ri.issued_at AS event_time,
        'Выдача' AS event_type,
        r.id AS rental_id
    FROM rental_items ri
    JOIN rentals r ON r.id = ri.rental_id

    UNION ALL

    SELECT
        r.return_date::timestamptz AS event_time,
        'Возврат' AS event_type,
        r.id AS rental_id
    FROM rental_items ri
    JOIN rentals r ON r.id = ri.rental_id
    WHERE r.return_date IS NOT NULL
)
SELECT
    event_type,
    COUNT(*) AS events_count
FROM events
GROUP BY event_type
ORDER BY event_type;

-- Ожидаемый результат (на базовых данных seed.sql после правки №21):
-- Возврат | 20
-- Выдача  | 24
-- Итого   | 44