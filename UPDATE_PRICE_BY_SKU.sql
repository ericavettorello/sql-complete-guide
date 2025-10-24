
-- UPDATE_PRICE_BY_SKU.sql
-- Назначение: обновление цены конкретного товара в таблице products по SKU и ID.
-- Перед выполнением замените значения цены, SKU и ID на нужные.

UPDATE products
SET price = 1000.00  -- новая цена
WHERE name = 'Премиальный редуктор Pro 554'  -- артикул товара
  AND id = 1;  -- идентификатор записи для точного обновления

-- Проверка результата после обновления
SELECT id, name, sku, price FROM products WHERE id = 1;
