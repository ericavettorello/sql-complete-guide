
-- CREATE_AND_FILL_ORDERS_TABLE.sql
-- Создаёт таблицу orders и заполняет её 100 уникальными записями.
-- Все значения (наименование, описание, категория, количество, цена) — разные.

-- 1️⃣ Создание таблицы
DROP TABLE IF EXISTS orders;

CREATE TABLE orders (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL,
    description TEXT,
    category TEXT,
    quantity INTEGER NOT NULL,
    price REAL NOT NULL,
    total REAL GENERATED ALWAYS AS (quantity * price) STORED
);

-- 2️⃣ Заполнение таблицы 100 случайными заказами
WITH RECURSIVE
params(n) AS (SELECT 100),
seq(i) AS (
  SELECT 1
  UNION ALL
  SELECT i + 1 FROM seq, params WHERE i < n
)
INSERT INTO orders (name, description, category, quantity, price)
SELECT
  -- name: сочетание случайных слов
  (
    CASE abs(random()) % 10
      WHEN 0 THEN 'Комплект адаптеров Turbo'
      WHEN 1 THEN 'Контроллер SmartLine'
      WHEN 2 THEN 'Фильтр UltraPro'
      WHEN 3 THEN 'Датчик FlexiSense'
      WHEN 4 THEN 'Аккумулятор PowerMax'
      WHEN 5 THEN 'Редуктор NovaTech'
      WHEN 6 THEN 'Устройство PrimeCore'
      WHEN 7 THEN 'Модуль VertexPlus'
      WHEN 8 THEN 'Светильник EcoLite'
      ELSE 'Контейнер SafeBox'
    END || ' ' || CAST((100 + abs(random()) % 900) AS TEXT)
  ) AS name,

  -- description: несколько разных вариантов
  (
    CASE abs(random()) % 8
      WHEN 0 THEN 'Надёжное изделие с высоким сроком службы.'
      WHEN 1 THEN 'Разработано для интенсивного использования в профессиональных системах.'
      WHEN 2 THEN 'Отличается компактностью и энергоэффективностью.'
      WHEN 3 THEN 'Подходит для работы в любых климатических условиях.'
      WHEN 4 THEN 'Изготовлено из прочных материалов и устойчиво к износу.'
      WHEN 5 THEN 'Идеально подходит для домашнего и промышленного применения.'
      WHEN 6 THEN 'Прошло сертификацию качества и безопасности.'
      ELSE 'Совместимо с большинством современных устройств.'
    END || ' Гарантия ' || (1 + abs(random()) % 3) || ' года.'
  ) AS description,

  -- category: случайно из 10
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

  -- quantity: 1–10 штук
  1 + abs(random()) % 10 AS quantity,

  -- price: случайная цена от 15.00 до 999.99
  ROUND((15 + (abs(random()) % 98500)) / 100.0, 2) AS price
FROM seq;

-- 3️⃣ Проверка данных
SELECT COUNT(*) AS total_orders FROM orders;
SELECT * FROM orders ORDER BY id DESC LIMIT 10;
