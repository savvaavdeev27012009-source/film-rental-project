CREATE TABLE clients (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    full_name VARCHAR(150) NOT NULL,
    phone VARCHAR(30) NOT NULL UNIQUE,
    email VARCHAR(150),
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE employees (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    full_name VARCHAR(150) NOT NULL,
    position VARCHAR(100) NOT NULL,
    hired_at DATE NOT NULL
);

CREATE TABLE films (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    title VARCHAR(200) NOT NULL,
    release_year SMALLINT NOT NULL CHECK (release_year >= 1900),
    genre VARCHAR(100) NOT NULL,
    duration_minutes SMALLINT NOT NULL CHECK (duration_minutes > 0)
);

CREATE TABLE copies (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    film_id BIGINT NOT NULL REFERENCES films(id),
    inventory_number VARCHAR(50) NOT NULL UNIQUE,
    condition VARCHAR(50) NOT NULL CHECK (condition IN ('new', 'good', 'worn', 'damaged'))
);

CREATE TABLE rentals (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    client_id BIGINT NOT NULL REFERENCES clients(id),
    employee_id BIGINT NOT NULL REFERENCES employees(id),
    rental_date DATE NOT NULL,
    due_date DATE NOT NULL CHECK (due_date >= rental_date),
    return_date DATE CHECK (return_date IS NULL OR return_date >= rental_date),
    status VARCHAR(20) NOT NULL CHECK (status IN ('active', 'completed', 'cancelled'))
);

CREATE TABLE rental_items (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    rental_id BIGINT NOT NULL REFERENCES rentals(id),
    copy_id BIGINT NOT NULL REFERENCES copies(id),
    issued_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    UNIQUE (rental_id, copy_id)
);