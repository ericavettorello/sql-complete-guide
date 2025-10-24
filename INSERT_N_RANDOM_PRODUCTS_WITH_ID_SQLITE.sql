-- INSERT_RANDOM_PRODUCTS_DIFFERENT_CATEGORIES.sql
-- Создаёт N случайных, разнообразных товаров с уникальными категориями, описаниями и названиями.

WITH RECURSIVE
params(n) AS (SELECT 100),   -- ← здесь можно задать нужное количество строк
seq(i) AS (
  SELECT 1
  UNION ALL
  SELECT i + 1 FROM seq, params WHERE i < n
)
INSERT INTO products (id, name, description, category, price, sku)
SELECT
  NULL AS id,

  -- name: случайное сочетание из слов и числа
  (
    CASE abs(random()) % 10
      WHEN 0 THEN 'Портативный контроллер Flexi'
      WHEN 1 THEN 'Профессиональный адаптер Nova'
      WHEN 2 THEN 'Эргономичный модуль Smart'
      WHEN 3 THEN 'Инновационный датчик Ultra'
      WHEN 4 THEN 'Компактный фильтр Turbo'
      WHEN 5 THEN 'Многофункциональное устройство Prime'
      WHEN 6 THEN 'Высокоточный аккумулятор Eco'
      WHEN 7 THEN 'Современный светильник Vertex'
      WHEN 8 THEN 'Беспроводной блок питания Aero'
      ELSE 'Премиальный редуктор Pro'
    END
    || ' ' || CAST((100 + abs(random()) % 900) AS TEXT)
  ) AS name,

  -- description: случайное описание по сценарию
  (
    CASE abs(random()) % 8
      WHEN 0 THEN 'Подходит для повседневного использования. Устойчив к перепадам температуры и влаги.'
      WHEN 1 THEN 'Оптимален для профессиональной работы. Обеспечивает стабильную производительность.'
      WHEN 2 THEN 'Разработан по новым стандартам. Легко интегрируется в существующие системы.'
      WHEN 3 THEN 'Отличается низким энергопотреблением и увеличенным сроком службы.'
      WHEN 4 THEN 'Обеспечивает точные результаты и надёжную защиту от перегрузок.'
      WHEN 5 THEN 'Подходит для эксплуатации в любых климатических условиях. Прост в обслуживании.'
      WHEN 6 THEN 'Совместим с большинством аксессуаров и периферийных устройств.'
      ELSE 'Создан из прочных материалов. Гарантирует длительную и стабильную работу.'
    END
    || ' Ресурс до ' || (200 + abs(random()) % 1200) || ' ч; '
    || 'гарантия ' || (1 + abs(random()) % 3) || ' г.'
  ) AS description,

  -- category: теперь выбирается случайно, но по-разному для каждой строки
  CASE abs(random()) % 10
    WHEN 0 THEN 'Электроника'
    WHEN 1 THEN 'Дом и сад'
    WHEN 2 THEN 'Инструменты'
    WHEN 3 THEN 'Спорт'
    WHEN 4 THEN 'Авто'
    WHEN 5 THEN 'Офис'
    WHEN 6 THEN 'Здоровье'
    WHEN 7 THEN 'Кухня'
    WHEN 8 THEN 'Аксессуары'
    ELSE 'Игры'
  END AS category,

  -- price: от 20.00 до 2500.00
  ROUND((20 + (abs(random()) % 248000)) / 100.0, 2) AS price,

  -- sku: уникальный артикул ABCDE-XYZ
  (
    UPPER(SUBSTR(HEX(randomblob(3)), 1, 5)) || '-' ||
    SUBSTR('ABCDEFGHIJKLMNOPQRSTUVWXYZ', 1 + abs(random()) % 26, 1) ||
    SUBSTR('ABCDEFGHIJKLMNOPQRSTUVWXYZ', 1 + abs(random()) % 26, 1) ||
    SUBSTR('ABCDEFGHIJKLMNOPQRSTUVWXYZ', 1 + abs(random()) % 26, 1)
  ) AS sku
FROM seq;
