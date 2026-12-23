-- ДЗ 6. Проверка индекса: воспроизведение планов EXPLAIN ANALYZE
-- 
-- Как получить копию базы (выполнять ПО ОДНОЙ КОМАНДЕ в базе postgres,
-- так как DROP/CREATE DATABASE нельзя запускать в транзакционном блоке):
--
--   SELECT pg_terminate_backend(pid)
--   FROM pg_stat_activity
--   WHERE datname IN ('film_rental', 'film_rental_big')
--     AND pid <> pg_backend_pid();
--
--   DROP DATABASE IF EXISTS film_rental_big;
--   CREATE DATABASE film_rental_big WITH TEMPLATE film_rental;
--
-- После этого открой Query Tool для film_rental_big и выполни код ниже.

-- 1. Генерация 50 000 записей в rentals
INSERT INTO rentals (client_id, employee_id, rental_date, due_date, return_date, status)
SELECT
    (1 + (g % 20)),
    (1 + (g % 20)),
    DATE '2020-01-01' + (g % 2600),
    DATE '2020-01-01' + (g % 2600) + 3,
    CASE WHEN g % 2 = 0 THEN DATE '2020-01-01' + (g % 2600) + 2 ELSE NULL END,
    CASE WHEN g % 2 = 0 THEN 'completed' ELSE 'active' END
FROM generate_series(1, 50000) AS g;

-- 2. Обновление статистики
ANALYZE rentals;

-- 3. Исходный запрос ДО создания индекса (ожидается Seq Scan on rentals)
EXPLAIN (ANALYZE, BUFFERS)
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

-- 4. Создание индекса по rental_date
CREATE INDEX idx_rentals_rental_date ON rentals (rental_date);

-- 5. Обновление статистики после индекса
ANALYZE rentals;

-- 6. Тот же запрос ПОСЛЕ создания индекса
-- (ожидается Bitmap Index Scan on idx_rentals_rental_date + Bitmap Heap Scan on rentals)
EXPLAIN (ANALYZE, BUFFERS)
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

-- Вывод по выбору плана PostgreSQL
-- 
-- 1. До индекса: Seq Scan on rentals, потому что подходящего индекса
--    по rental_date ещё нет. PostgreSQL читает всю таблицу (в замере
--    443 буфера), а фильтр по ноябрю 2026 отбрасывает 49 436 строк.
--
-- 2. После CREATE INDEX и ANALYZE планировщик знает селективность условия:
--    диапазон rental_date >= '2026-11-01' AND < '2026-12-01' отбирает
--    ~589 строк из 50 000 (~1.2%). Это малая доля таблицы.
--
-- 3. Для малой доли строк выгоднее Bitmap Index Scan + Bitmap Heap Scan:
--    Bitmap Index Scan по idx_rentals_rental_date находит страницы с
--    подходящими строками и строит битовую карту, а Bitmap Heap Scan читает
--    только эти страницы (в замере: shared hit=20, read=2 против 443
--    буферов у Seq Scan). Это уменьшает объём чтения и random I/O.
--
-- 4. Если бы запрос выбирал большую долю таблицы (условно >20–30% строк),
--    последовательное сканирование (Seq Scan) могло бы снова оказаться
--    дешевле, так как чтение всех страниц подряд эффективнее множества
--    разрозненных обращений по индексу.