-- ============================================================
-- ДЗ 3. Запросы для работы с данными сервиса «Прокат фильмов «Кадр»
-- ============================================================

-- Запрос 1. Список экземпляров с названием фильма
-- Показывает сотруднику первые 10 экземпляров каталога.
-- Сортировка: по названию фильма, затем по id экземпляра.
SELECT
    c.id AS copy_id,
    c.inventory_number,
    f.title AS film_title,
    f.genre,
    c.condition
FROM copies c
JOIN films f ON f.id = c.film_id
ORDER BY f.title ASC, c.id ASC
LIMIT 10;

-- Запрос 2. Поиск фильмов по фрагменту названия + только свободные экземпляры
-- Вход 1: 'ветер' (ожидаются «Северный ветер» и «Остров ветров», свободные экземпляры).
-- Вход 2: 'дом'   (ожидается «Стеклянный дом», свободные экземпляры).
-- Экземпляр свободен, если нет активной брони с его участием.
SELECT
    c.id AS copy_id,
    c.inventory_number,
    f.title AS film_title,
    c.condition
FROM copies c
JOIN films f ON f.id = c.film_id
WHERE f.title ILIKE '%ветер%'
  AND NOT EXISTS (
      SELECT 1
      FROM rental_items ri
      JOIN rentals r ON r.id = ri.rental_id
      WHERE ri.copy_id = c.id
        AND r.status = 'active'
  )
ORDER BY f.title ASC, c.id ASC;

-- Запрос 3. Список выдач с длительностью, статусом и подстановкой email
-- Контрольная дата: 2026-12-05.
-- Если return_date IS NULL - выдача ещё на руках, длительность считаем до контрольной даты.
-- Если return_date заполнена - выдача возвращена.
-- COALESCE подставляет текст, если email клиента NULL.
SELECT
    r.id AS rental_id,
    cl.full_name AS client_name,
    COALESCE(cl.email, 'email не указан') AS client_email,
    r.rental_date,
    r.due_date,
    r.return_date,
    CASE
        WHEN r.return_date IS NULL THEN 'На руках'
        ELSE 'Возвращён'
    END AS rental_status,
    COALESCE(r.return_date, DATE '2026-12-05') - r.rental_date AS duration_days
FROM rentals r
JOIN clients cl ON cl.id = r.client_id
WHERE r.rental_date >= DATE '2026-11-01'
  AND r.rental_date < DATE '2026-12-01'
ORDER BY r.id;