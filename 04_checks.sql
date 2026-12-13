-- 04_checks.sql

-- 1. Транзакция с ROLLBACK
BEGIN;

INSERT INTO readers (full_name, email) 
VALUES ('Тестовый Читатель', 'test@example.com');

UPDATE readers 
SET phone = '+79990001122' 
WHERE email = 'test@example.com';

SELECT * FROM readers WHERE email = 'test@example.com';  -- видно запись

ROLLBACK;  -- откатываем всё

SELECT * FROM readers WHERE email = 'test@example.com';  -- записи уже нет

-- 2. Транзакция с COMMIT
BEGIN;

INSERT INTO readers (full_name, email, phone) 
VALUES ('Постоянный Тест', 'permanent@test.ru', '+79001112233');

COMMIT;

-- 3. Проверка ограничений (эти команды должны давать ошибку — оставь закомментированными)

-- Отрицательное количество экземпляров
-- INSERT INTO books (title, available_copies, category) VALUES ('Плохая книга', -5, 'Тест');

-- Несуществующий читатель
-- INSERT INTO loans (book_id, reader_id) VALUES (1, 9999);