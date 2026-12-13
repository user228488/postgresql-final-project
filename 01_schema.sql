-- 01_schema.sql

-- 1. Авторы
CREATE TABLE authors (
    author_id     SERIAL PRIMARY KEY,
    full_name     VARCHAR(100) NOT NULL,
    birth_year    INTEGER CHECK (birth_year > 1800 AND birth_year < 2020),
    country       VARCHAR(50) DEFAULT 'Unknown'
);

-- 2. Книги
CREATE TABLE books (
    book_id            SERIAL PRIMARY KEY,
    title              VARCHAR(200) NOT NULL,
    isbn               VARCHAR(20) UNIQUE,
    publication_year   INTEGER CHECK (publication_year >= 1800),
    available_copies   INTEGER NOT NULL DEFAULT 1 CHECK (available_copies >= 0),
    category           VARCHAR(50) NOT NULL
);

-- 3. Связь многие-ко-многим (книга ↔ авторы)
CREATE TABLE book_authors (
    book_id    INTEGER REFERENCES books(book_id) ON DELETE CASCADE,
    author_id  INTEGER REFERENCES authors(author_id) ON DELETE CASCADE,
    PRIMARY KEY (book_id, author_id)
);

-- 4. Читатели
CREATE TABLE readers (
    reader_id          SERIAL PRIMARY KEY,
    full_name          VARCHAR(100) NOT NULL,
    email              VARCHAR(100) UNIQUE NOT NULL,
    phone              VARCHAR(20),
    registration_date  DATE NOT NULL DEFAULT CURRENT_DATE
);

-- 5. Выдачи (основная операционная таблица)
CREATE TABLE loans (
    loan_id      SERIAL PRIMARY KEY,
    book_id      INTEGER NOT NULL REFERENCES books(book_id),
    reader_id    INTEGER NOT NULL REFERENCES readers(reader_id),
    loan_date    DATE NOT NULL DEFAULT CURRENT_DATE,
    return_date  DATE,
    status       VARCHAR(20) NOT NULL DEFAULT 'active'
                 CHECK (status IN ('active', 'returned', 'overdue')),
    
    CHECK (return_date IS NULL OR return_date >= loan_date)
);