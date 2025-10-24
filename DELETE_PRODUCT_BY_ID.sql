
-- DELETE_PRODUCT_BY_ID.sql
-- Назначение: безопасное удаление конкретного товара из таблицы products по его ID.
-- Подходит для SQLite и DBeaver.

-- ✅ Пример удаления товара с ID = 4
DELETE FROM products
WHERE id = 4;

-- 🔍 Проверка: убедимся, что запись удалена
SELECT id, "name", sku
FROM products
WHERE id = 4;

-- 💡 Примечания:
-- 1. В таблице products поле id является PRIMARY KEY, поэтому данная операция безопасна.
-- 2. При необходимости можно добавить дополнительные условия, например SKU или имя:
--    DELETE FROM products WHERE id = 4 AND sku = '8FA0A-SBL';
-- 3. Если Auto-commit выключен, не забудьте выполнить COMMIT после удаления.
