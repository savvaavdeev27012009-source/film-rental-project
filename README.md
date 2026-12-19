# Прокат фильмов «Кадр»

Внутренний веб-интерфейс для сотрудников проката фильмов на дисках.

## Сотрудник и задача

**Сотрудник:** администратор проката (например, Мария Орлова).

**Задача:** найти клиента, проверить доступные экземпляры фильмов и оформить бронь на имя клиента. Сотрудник не продаёт диски, а управляет выдачей и возвратом.

## Сценарий работы

1. Клиент Анна Белова приходит в прокат и хочет взять два диска: «Северный ветер» и «Город на воде».
2. Сотрудник открывает интерфейс, находит клиента по фамилии или телефону. Если клиента нет - создаёт новую карточку клиента.
3. Сотрудник ищет фильмы в каталоге. Видит, что у фильма «Северный ветер» есть доступный экземпляр № 17, а у «Город на воде» - экземпляр № 22.
4. Сотрудник создаёт **бронь** на клиента Анну Белову и добавляет в неё две **позиции брони**: экземпляр № 17 и экземпляр № 22.
5. Экземпляры переходят в статус «Забронирован» и становятся недоступны для других броней, пока бронь активна.
6. При выдаче сотрудник фиксирует дату выдачи и ожидаемую дату возврата. При возврате - фактическую дату возврата, и экземпляр снова становится доступен.

## Правила данных

- Одна бронь принадлежит **одному** клиенту и оформляется **одним** сотрудником.
- Одна бронь может включать **несколько** экземпляров (связь M:N через таблицу `rental_items`).
- Один экземпляр может встречаться в **разных** бронях в разные даты, но не может быть одновременно в двух активных бронях.
- Экземпляр считается доступным, если он не входит в активную бронь и не выдан в текущий момент.
- У брони есть статус: `active` (активна), `completed` (завершена), `cancelled` (отменена).
- У выдачи может не быть даты возврата (`return_date IS NULL`), пока диск не вернули. Это допустимый NULL.
- Дата возврата не может быть раньше даты выдачи.

## Вопрос для будущего отчёта

**Какие выдачи просрочены на выбранную контрольную дату?**  
Просроченной считается выдача, у которой `return_date IS NULL` и ожидаемая дата возврата (`due_date`) меньше контрольной даты. Отчёт нужен, чтобы сотрудник мог обзвонить клиентов и напомнить о возврате.

## Таблицы

### 1. `clients` - клиенты

| Поле | Тип | Ключ | Обязательность | Ограничения |
|---|---|---|---|---|
| `id` | `BIGINT GENERATED ALWAYS AS IDENTITY` | PK | NOT NULL | - |
| `full_name` | `VARCHAR(150)` | - | NOT NULL | - |
| `phone` | `VARCHAR(30)` | - | NOT NULL | UNIQUE |
| `email` | `VARCHAR(150)` | - | NULL допустим | - |
| `created_at` | `TIMESTAMPTZ` | - | NOT NULL | DEFAULT now() |

Назначение: хранить контактные данные клиентов проката.

### 2. `employees` - сотрудники

| Поле | Тип | Ключ | Обязательность | Ограничения |
|---|---|---|---|---|
| `id` | `BIGINT GENERATED ALWAYS AS IDENTITY` | PK | NOT NULL | - |
| `full_name` | `VARCHAR(150)` | - | NOT NULL | - |
| `position` | `VARCHAR(100)` | - | NOT NULL | - |
| `hired_at` | `DATE` | - | NOT NULL | - |

Назначение: сотрудники, которые оформляют брони и выдачи.

### 3. `films` - фильмы (каталог)

| Поле | Тип | Ключ | Обязательность | Ограничения |
|---|---|---|---|---|
| `id` | `BIGINT GENERATED ALWAYS AS IDENTITY` | PK | NOT NULL | - |
| `title` | `VARCHAR(200)` | - | NOT NULL | - |
| `release_year` | `SMALLINT` | - | NOT NULL | CHECK (release_year >= 1900) |
| `genre` | `VARCHAR(100)` | - | NOT NULL | - |
| `duration_minutes` | `SMALLINT` | - | NOT NULL | CHECK (duration_minutes > 0) |

Назначение: справочник фильмов. Один фильм может иметь много экземпляров.

### 4. `copies` - экземпляры дисков

| Поле | Тип | Ключ | Обязательность | Ограничения |
|---|---|---|---|---|
| `id` | `BIGINT GENERATED ALWAYS AS IDENTITY` | PK | NOT NULL | - |
| `film_id` | `BIGINT` | FK → `films.id` | NOT NULL | - |
| `inventory_number` | `VARCHAR(50)` | - | NOT NULL | UNIQUE |
| `condition` | `VARCHAR(50)` | - | NOT NULL | CHECK (condition IN ('new', 'good', 'worn', 'damaged')) |

Назначение: физические диски. Один фильм - много экземпляров (1:N).

### 5. `rentals` - брони/выдачи

| Поле | Тип | Ключ | Обязательность | Ограничения |
|---|---|---|---|---|
| `id` | `BIGINT GENERATED ALWAYS AS IDENTITY` | PK | NOT NULL | - |
| `client_id` | `BIGINT` | FK → `clients.id` | NOT NULL | - |
| `employee_id` | `BIGINT` | FK → `employees.id` | NOT NULL | - |
| `rental_date` | `DATE` | - | NOT NULL | - |
| `due_date` | `DATE` | - | NOT NULL | CHECK (due_date >= rental_date) |
| `return_date` | `DATE` | - | NULL допустим | CHECK (return_date IS NULL OR return_date >= rental_date) |
| `status` | `VARCHAR(20)` | - | NOT NULL | CHECK (status IN ('active', 'completed', 'cancelled')) |

Назначение: факт брони или выдачи. Один клиент - много броней (1:N). Один сотрудник - много броней (1:N). `return_date` может быть NULL, пока диск не вернули.

### 6. `rental_items` - позиции брони (связующая таблица)

| Поле | Тип | Ключ | Обязательность | Ограничения |
|---|---|---|---|---|
| `id` | `BIGINT GENERATED ALWAYS AS IDENTITY` | PK | NOT NULL | - |
| `rental_id` | `BIGINT` | FK → `rentals.id` | NOT NULL | - |
| `copy_id` | `BIGINT` | FK → `copies.id` | NOT NULL | - |
| `issued_at` | `TIMESTAMPTZ` | - | NOT NULL | DEFAULT now() |

Назначение: связующая таблица M:N между бронями и экземплярами. Одна бронь - много экземпляров, один экземпляр - много броней в разные даты.

**Уникальность:** `UNIQUE (rental_id, copy_id)` - один и тот же экземпляр нельзя добавить в одну бронь дважды.

## Связи

| Связь | Тип | Поля |
|---|---|---|
| `films` → `copies` | 1:N | `copies.film_id` → `films.id` |
| `clients` → `rentals` | 1:N | `rentals.client_id` → `clients.id` |
| `employees` → `rentals` | 1:N | `rentals.employee_id` → `employees.id` |
| `rentals` ↔ `copies` | M:N через `rental_items` | `rental_items.rental_id` → `rentals.id`, `rental_items.copy_id` → `copies.id` |

## Пример нормализации

Название фильма и его жанр вынесены в отдельную таблицу `films`, а не хранятся в каждой строке `copies` или `rental_items`. Если бы название хранилось в `rental_items`, оно повторялось бы в каждой брони. При изменении названия пришлось бы обновлять много строк и легко получить рассинхрон. С отдельной таблицей `films` название меняется в одном месте, а `copies` и `rental_items` ссылаются на него через `film_id` (в `copies`) и через цепочку `rental_items → copies → films`.

## ER-диаграмма

```mermaid
erDiagram
    CLIENTS ||--o{ RENTALS : "оформляет"
    EMPLOYEES ||--o{ RENTALS : "оформляет"
    FILMS ||--o{ COPIES : "имеет"
    RENTALS ||--o{ RENTAL_ITEMS : "содержит"
    COPIES ||--o{ RENTAL_ITEMS : "входит в"

    CLIENTS {
        bigint id PK
        varchar full_name
        varchar phone
        varchar email
        timestamptz created_at
    }
    EMPLOYEES {
        bigint id PK
        varchar full_name
        varchar position
        date hired_at
    }
    FILMS {
        bigint id PK
        varchar title
        smallint release_year
        varchar genre
        smallint duration_minutes
    }
    COPIES {
        bigint id PK
        bigint film_id FK
        varchar inventory_number
        varchar condition
    }
    RENTALS {
        bigint id PK
        bigint client_id FK
        bigint employee_id FK
        date rental_date
        date due_date
        date return_date
        varchar status
    }
    RENTAL_ITEMS {
        bigint id PK
        bigint rental_id FK
        bigint copy_id FK
        timestamptz issued_at
    }
```

## Результаты ДЗ 2

Количество строк после `seed.sql`:
- clients — 20
- employees — 20
- films — 20
- copies — 32
- rentals — 24
- rental_items — 24

Проверки ограничений:
1. `INSERT INTO rental_items (rental_id, copy_id) VALUES (1, 9999);`
   Отклонено внешним ключом `rental_items_copy_id_fkey` (SQL state 23503): экземпляра 9999 нет в `copies`.
2. `INSERT INTO clients (full_name, phone) VALUES ('Дубль', '+7-900-000-0001');`
   Отклонено уникальным ограничением `clients_phone_key` (SQL state 23505): телефон уже существует.