-- =============================================
-- 05_indexes.sql
-- Индексы и анализ планов выполнения
-- Выполнять в тестовой базе library_db_test
-- =============================================

-- ---------------------------------------------
-- ШАГ 1. Создаём дополнительные индексы
-- (эти индексы не дублируют PRIMARY KEY и UNIQUE)
-- ---------------------------------------------

-- Индекс для быстрого поиска выдач по читателю
CREATE INDEX idx_loans_reader_id ON loans(reader_id);

-- Индекс для фильтрации по дате выдачи
CREATE INDEX idx_loans_loan_date ON loans(loan_date);

-- Индекс по категории книг (часто используется в GROUP BY и WHERE)
CREATE INDEX idx_books_category ON books(category);

-- ---------------------------------------------
-- ШАГ 2. Увеличиваем таблицу loans до 10 000+ строк
-- (для нормального эксперимента с планами)
-- ---------------------------------------------

INSERT INTO loans (book_id, reader_id, loan_date, status)
SELECT 
    (random() * 11 + 1)::INTEGER,          -- случайная книга (1–12)
    (random() * 9 + 1)::INTEGER,           -- случайный читатель (1–10)
    CURRENT_DATE - (random() * 400)::INTEGER,  -- случайная дата за последний год+
    CASE WHEN random() > 0.3 THEN 'returned' ELSE 'active' END
FROM generate_series(1, 10000);

-- ---------------------------------------------
-- ШАГ 3. Обновляем статистику
-- ---------------------------------------------

ANALYZE loans;
ANALYZE books;

-- ---------------------------------------------
-- ШАГ 4. Смотрим план ДО создания индексов
-- (сначала удалим индексы, чтобы честно сравнить)
-- ---------------------------------------------

DROP INDEX IF EXISTS idx_loans_reader_id;
DROP INDEX IF EXISTS idx_loans_loan_date;
DROP INDEX IF EXISTS idx_books_category;

ANALYZE loans;

-- === ЗАПРОС ДЛЯ ЭКСПЕРИМЕНТА ===
-- Сохрани этот план как "plan_before.txt"

EXPLAIN (ANALYZE, BUFFERS)
SELECT *
FROM loans
WHERE reader_id = 5
ORDER BY loan_date DESC;

-- ---------------------------------------------
-- ШАГ 5. Снова создаём индексы
-- ---------------------------------------------

CREATE INDEX idx_loans_reader_id ON loans(reader_id);
CREATE INDEX idx_loans_loan_date ON loans(loan_date);
CREATE INDEX idx_books_category ON books(category);

ANALYZE loans;

-- ---------------------------------------------
-- ШАГ 6. Смотрим план ПОСЛЕ создания индексов
-- Сохрани этот план как "plan_after.txt"
-- ---------------------------------------------

EXPLAIN (ANALYZE, BUFFERS)
SELECT *
FROM loans
WHERE reader_id = 5
ORDER BY loan_date DESC;