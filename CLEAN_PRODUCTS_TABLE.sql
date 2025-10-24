
-- CLEAN_PRODUCTS_TABLE.sql
-- Назначение: очистка таблицы products в базе данных SQLite.
-- Используйте этот скрипт, чтобы удалить все записи из таблицы products и освободить место в файле базы.

-- Удаляем все строки
DELETE FROM products;

-- Опционально сбрасываем автоинкрементный счётчик ID
DELETE FROM sqlite_sequence WHERE name='products';

-- Сжимаем базу, чтобы удалить неиспользуемое пространство
VACUUM;

-- Проверка результата
SELECT COUNT(*) AS remaining_rows FROM products;
