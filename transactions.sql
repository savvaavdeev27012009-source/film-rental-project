-- ДЗ 5. Операция оформления брони в транзакции
-- ВАЖНО: выполнять блоки ПООЧЕРЕДИ в ОДНОЙ вкладке Query Tool,
-- выделяя нужный блок и нажимая F5. Не открывать новую вкладку.

-- СЦЕНАРИЙ А. Все шаги успешны (COMMIT)
-- Тестовые данные: клиент 1 (Анна Белова), сотрудник 1 (Мария Орлова),
-- дата 2026-12-06, экземпляры № 17 и № 22 (свободные).

-- А1. До начала: проверяем, что брони на эту дату для клиента 1 ещё нет
SELECT *
FROM rentals
WHERE client_id = 1
  AND rental_date = DATE '2026-12-06';

-- А2. Начинаем транзакцию
BEGIN;

-- А3. Первое изменение: создаём бронь (ожидаемый id = 25)
INSERT INTO rentals (client_id, employee_id, rental_date, due_date, return_date, status)
VALUES (1, 1, DATE '2026-12-06', DATE '2026-12-09', NULL, 'active')
RETURNING id;

-- А4. Второе изменение: добавляем две позиции брони для экземпляров 17 и 22
INSERT INTO rental_items (rental_id, copy_id, issued_at)
VALUES
    (25, 17, TIMESTAMPTZ '2026-12-06 10:00+03'),
    (25, 22, TIMESTAMPTZ '2026-12-06 10:00+03')
RETURNING id, rental_id, copy_id;

-- А5. Проверка до COMMIT: бронь и две позиции видны в этой транзакции
SELECT
    r.id AS rental_id,
    r.client_id,
    r.rental_date,
    r.status,
    ri.copy_id,
    c.inventory_number
FROM rentals r
JOIN rental_items ri ON ri.rental_id = r.id
JOIN copies c ON c.id = ri.copy_id
WHERE r.id = 25
ORDER BY ri.copy_id;

-- А6. Фиксируем изменения
COMMIT;

-- А7. Проверка после COMMIT: записи сохранились
SELECT
    r.id AS rental_id,
    r.client_id,
    r.rental_date,
    r.status,
    ri.copy_id,
    c.inventory_number
FROM rentals r
JOIN rental_items ri ON ri.rental_id = r.id
JOIN copies c ON c.id = ri.copy_id
WHERE r.id = 25
ORDER BY ri.copy_id;


-- СЦЕНАРИЙ Б. Ошибка после первого шага (ROLLBACK)
-- Тестовые данные: клиент 2 (Борис Орлов), сотрудник 2 (Иван Левин),
-- дата 2026-12-07. Вторая позиция — с несуществующим copy_id = 9999.

-- Б1. До начала: проверяем, что брони на эту дату для клиента 2 нет
SELECT *
FROM rentals
WHERE client_id = 2
  AND rental_date = DATE '2026-12-07';

-- Б2. Начинаем транзакцию
BEGIN;

-- Б3. Первое изменение (корректное): создаём бронь (ожидаемый id = 26)
INSERT INTO rentals (client_id, employee_id, rental_date, due_date, return_date, status)
VALUES (2, 2, DATE '2026-12-07', DATE '2026-12-10', NULL, 'active')
RETURNING id;

-- Б4. Проверка ДО ошибки: внутри транзакции бронь id = 26 видна
SELECT *
FROM rentals
WHERE id = 26;

-- Б5. Второй шаг с ошибкой: copy_id = 9999 не существует в copies
-- Ожидается ошибка FK rental_items_copy_id_fkey (SQL state 23503)
INSERT INTO rental_items (rental_id, copy_id, issued_at)
VALUES (26, 9999, TIMESTAMPTZ '2026-12-07 12:00+03');

-- Б6. Откат транзакции (отменяет и бронь id = 26)
ROLLBACK;

-- Б7. Проверка после ROLLBACK: ни брони 26, ни её позиций нет
SELECT *
FROM rentals
WHERE id = 26;

SELECT *
FROM rental_items
WHERE rental_id = 26;