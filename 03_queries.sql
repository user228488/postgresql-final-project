-- 03_queries.sql

-- 1. WHERE, BETWEEN, ORDER BY, LIMIT
-- 5 самых "свежих" книг 20 века
SELECT title, publication_year, category
FROM books
WHERE publication_year BETWEEN 1900 AND 2000
ORDER BY publication_year DESC
LIMIT 5;

-- 2. LIKE / ILIKE, IN, DISTINCT
-- Уникальные категории книг, в названии которых есть "Поттер" или категория из списка
SELECT DISTINCT category
FROM books
WHERE title ILIKE '%поттер%'
   OR category IN ('Классика', 'Фэнтези', 'Ужасы');

-- 3. IS NULL / IS NOT NULL + CASE
-- Книги без ISBN и статус заполненности
SELECT title,
       CASE 
           WHEN isbn IS NULL THEN 'Нет ISBN'
           ELSE 'ISBN заполнен'
       END AS isbn_status
FROM books
WHERE isbn IS NULL OR available_copies < 3;

-- 4. INNER JOIN (минимум 3 таблицы)
-- Выдачи с именами читателей и названиями книг
SELECT r.full_name AS reader,
       b.title AS book,
       l.loan_date,
       l.status
FROM loans l
INNER JOIN readers r ON l.reader_id = r.reader_id
INNER JOIN books b ON l.book_id = b.book_id
ORDER BY l.loan_date DESC;

-- 5. LEFT JOIN
-- Читатели, которые ещё ничего не брали
SELECT r.full_name, r.email
FROM readers r
LEFT JOIN loans l ON r.reader_id = l.reader_id
WHERE l.loan_id IS NULL;

-- 6. GROUP BY + COUNT, SUM, AVG
-- По каждому читателю: сколько раз брал книги
SELECT r.full_name,
       COUNT(l.loan_id) AS total_loans,
       COUNT(CASE WHEN l.status = 'active' THEN 1 END) AS active_loans
FROM readers r
LEFT JOIN loans l ON r.reader_id = l.reader_id
GROUP BY r.reader_id, r.full_name
ORDER BY total_loans DESC;

-- 7. GROUP BY + HAVING
-- Читатели, которые брали книги 2 и более раз
SELECT r.full_name, COUNT(*) AS loans_count
FROM readers r
JOIN loans l ON r.reader_id = l.reader_id
GROUP BY r.reader_id, r.full_name
HAVING COUNT(*) >= 2
ORDER BY loans_count DESC;

-- 8. Подзапрос
-- Книги, у которых экземпляров больше среднего
SELECT title, available_copies
FROM books
WHERE available_copies > (SELECT AVG(available_copies) FROM books);

-- 9. CTE (WITH)
-- Топ категорий по количеству выдач
WITH category_stats AS (
    SELECT b.category,
           COUNT(l.loan_id) AS loans_count
    FROM books b
    LEFT JOIN loans l ON b.book_id = l.book_id
    GROUP BY b.category
)
SELECT *
FROM category_stats
ORDER BY loans_count DESC;

-- 10. Оконная функция
-- Нумерация книг по количеству экземпляров внутри каждой категории
SELECT title,
       category,
       available_copies,
       ROW_NUMBER() OVER (PARTITION BY category ORDER BY available_copies DESC) AS rank_in_category
FROM books
ORDER BY category, rank_in_category;