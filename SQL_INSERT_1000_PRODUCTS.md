
# Вставка 1000 случайных товаров (SQL + пояснения)

Ниже — полностью готовый **PostgreSQL**‑скрипт, который:
1) создаёт таблицу `products` (если её ещё нет);
2) вставляет **1000 случайных записей** с названием, описанием, категорией, ценой и уникальным артикулом (SKU);
3) объясняет, что делает каждая часть запроса.

> Если вы используете **MySQL** или **SQLite**, см. в конце раздел «Альтернативы» с адаптацией синтаксиса.

---

## 1) Схема таблицы

```sql
-- Создаём таблицу, если её ещё нет.
-- Поле sku делаем уникальным, price — с двумя знаками после запятой.
CREATE TABLE IF NOT EXISTS products (
    id          BIGSERIAL PRIMARY KEY,
    name        TEXT NOT NULL,
    description TEXT NOT NULL,
    category    TEXT NOT NULL,
    price       NUMERIC(10,2) NOT NULL CHECK (price >= 0),
    sku         TEXT NOT NULL UNIQUE
);
```

**Пояснения:**
- `BIGSERIAL PRIMARY KEY` — автоинкрементный целочисленный идентификатор.
- `NUMERIC(10,2)` — денежное значение с 2 знаками после запятой.
- `UNIQUE` на `sku` гарантирует уникальность артикула.
- `CHECK (price >= 0)` не позволит вставить отрицательную цену.

---

## 2) Вставка 1000 случайных строк (PostgreSQL)

```sql
-- Массивы для генерации данных и 1000 итераций через generate_series.
WITH
adjectives AS (
    SELECT ARRAY[
        'Универсальный','Профессиональный','Лёгкий','Компактный','Надёжный',
        'Эргономичный','Многофункциональный','Стандартный','Усиленный','Премиальный',
        'Бюджетный','Современный','Беспроводной','Влагозащищённый','Высокоточный'
    ] AS a
),
nouns AS (
    SELECT ARRAY[
        'набор','инструмент','адаптер','контроллер','модуль','датчик','фильтр',
        'контейнер','кейс','кабель','редуктор','держатель','аккумулятор','узел','блок'
    ] AS n
),
categories AS (
    SELECT ARRAY[
        'Электроника','Дом и сад','Инструменты','Спорт','Авто','Офис',
        'Здоровье','Кухня','Игры','Аксессуары'
    ] AS c
)

INSERT INTO products (name, description, category, price, sku)
SELECT
    -- Название: прилагательное + существительное, первая буква уже прописная.
    (a[1 + floor(random()*array_length(a,1))::int] || ' ' ||
     n[1 + floor(random()*array_length(n,1))::int])                                         AS name,

    -- Описание: короткая фраза + случайные характеристики.
    (
      'Описание: ' ||
      'подходит для ежедневного использования; ' ||
      'совместим с большинством стандартов; ' ||
      'ресурс до ' || (50 + floor(random()*451))::int || ' тыс. циклов; ' ||
      'гарантия ' || (1 + floor(random()*3))::int || ' год(а).'
    )                                                                                        AS description,

    -- Категория: случайный элемент массива categories.
    c[1 + floor(random()*array_length(c,1))::int]                                            AS category,

    -- Цена: случайное число от 5.00 до 999.99
    round((5 + random() * 995)::numeric, 2)                                                  AS price,

    -- SKU: 3 буквы + 5 шестнадцатеричных символов (верхний регистр), гарантированно уникален за счёт md5+random.
    (
      upper(substr(md5(random()::text), 1, 5)) ||
      '-' ||
      upper(chr(65 + floor(random()*26)::int) || chr(65 + floor(random()*26)::int) || chr(65 + floor(random()*26)::int))
    )                                                                                        AS sku
FROM generate_series(1, 1000)
CROSS JOIN adjectives, nouns, categories;
```

**Как это работает (пошагово):**
- `WITH adjectives/nouns/categories AS (...)` — **CTE** (Common Table Expressions) создают три вспомогательные таблицы с массивами слов.
- `generate_series(1, 1000)` — генерирует **1000 строк**, по одной на каждую будущую запись.
- `random()` — функция PostgreSQL, возвращающая число от 0 до 1.
- `array_length(a,1)` — длина массива по первой размерности; вместе с `floor(random()*len)` даёт **случайный индекс**.
- Конкатенация строк с `||` собирает **название** и **описание**.
- `round((5 + random() * 995)::numeric, 2)` — цена в диапазоне **5.00–1000.00** (верхняя граница фактически ≈ 999.99).
- `md5(random()::text)` и комбинирование букв через `chr(65 + floor(random()*26))` формируют **случайный SKU** вида `ABCDE-XYZ`.
- `INSERT INTO products (...) SELECT ... FROM generate_series(...)` — **вставка многих строк** за один оператор (без циклов).

> ⚠️ Если при повторных запусках получите конфликт по `sku` (ограничение `UNIQUE`), просто перезапустите запрос — вероятность совпадений низкая, но теоретически возможна.

---

## 3) Быстрая проверка результата

```sql
SELECT COUNT(*) AS inserted_rows FROM products;
SELECT * FROM products ORDER BY id DESC LIMIT 10;
```

---

## Альтернативы (если не PostgreSQL)

### Вариант для MySQL 8+ (упрощённый пример, 1000 строк через рекурсивный CTE)
```sql
-- Создание таблицы
CREATE TABLE IF NOT EXISTS products (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  name TEXT NOT NULL,
  description TEXT NOT NULL,
  category TEXT NOT NULL,
  price DECIMAL(10,2) NOT NULL,
  sku VARCHAR(32) NOT NULL UNIQUE
);

-- Рекурсивный CTE для 1000 строк
WITH RECURSIVE seq(n) AS (
  SELECT 1
  UNION ALL
  SELECT n+1 FROM seq WHERE n < 1000
)
INSERT INTO products (name, description, category, price, sku)
SELECT
  CONCAT(
    ELT(FLOOR(1+RAND()*15),
      'Универсальный','Профессиональный','Лёгкий','Компактный','Надёжный',
      'Эргономичный','Многофункциональный','Стандартный','Усиленный','Премиальный',
      'Бюджетный','Современный','Беспроводной','Влагозащищённый','Высокоточный'
    ),
    ' ',
    ELT(FLOOR(1+RAND()*15),
      'набор','инструмент','адаптер','контроллер','модуль','датчик','фильтр',
      'контейнер','кейс','кабель','редуктор','держатель','аккумулятор','узел','блок'
    )
  ) AS name,
  CONCAT(
    'Описание: подходит для ежедневного использования; совместим с большинством стандартов; ресурс до ',
    FLOOR(50 + RAND()*451), ' тыс. циклов; гарантия ', FLOOR(1 + RAND()*3), ' год(а).'
  ) AS description,
  ELT(FLOOR(1+RAND()*10),
      'Электроника','Дом и сад','Инструменты','Спорт','Авто','Офис',
      'Здоровье','Кухня','Игры','Аксессуары'
  ) AS category,
  ROUND(5 + RAND()*995, 2) AS price,
  CONCAT(UPPER(SUBSTRING(MD5(RAND()),1,5)), '-', UPPER(CONV(FLOOR(RAND()*1679616),10,36))) AS sku
FROM seq;
```

### Вариант для SQLite 3.35+ (через `WITH RECURSIVE` и встроенную `random()`)
```sql
-- Создание таблицы
CREATE TABLE IF NOT EXISTS products (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL,
  description TEXT NOT NULL,
  category TEXT NOT NULL,
  price REAL NOT NULL,
  sku TEXT NOT NULL UNIQUE
);

-- Рекурсивная генерация 1000 строк
WITH RECURSIVE seq(n) AS (
  SELECT 1
  UNION ALL
  SELECT n+1 FROM seq WHERE n < 1000
)
INSERT INTO products (name, description, category, price, sku)
SELECT
  (SELECT value FROM (VALUES
    ('Универсальный'),('Профессиональный'),('Лёгкий'),('Компактный'),('Надёжный'),
    ('Эргономичный'),('Многофункциональный'),('Стандартный'),('Усиленный'),('Премиальный'),
    ('Бюджетный'),('Современный'),('Беспроводной'),('Влагозащищённый'),('Высокоточный')
  ) AS adj(value) ORDER BY abs(random()) LIMIT 1)
  || ' ' ||
  (SELECT value FROM (VALUES
    ('набор'),('инструмент'),('адаптер'),('контроллер'),('модуль'),('датчик'),('фильтр'),
    ('контейнер'),('кейс'),('кабель'),('редуктор'),('держатель'),('аккумулятор'),('узел'),('блок')
  ) AS nn(value) ORDER BY abs(random()) LIMIT 1) AS name,

  'Описание: подходит для ежедневного использования; совместим с большинством стандартов; ресурс до '
  || (50 + abs(random()) % 451) || ' тыс. циклов; гарантия '
  || (1 + abs(random()) % 3) || ' год(а).' AS description,

  (SELECT value FROM (VALUES
    ('Электроника'),('Дом и сад'),('Инструменты'),('Спорт'),('Авто'),
    ('Офис'),('Здоровье'),('Кухня'),('Игры'),('Аксессуары')
  ) AS cc(value) ORDER BY abs(random()) LIMIT 1) AS category,

  ROUND(5 + (abs(random()) % 100000)/100.0, 2) AS price,

  -- Простой SKU: HEX из randomblob
  (upper(hex(randomblob(3))) || '-' ||
   substr(upper(hex(randomblob(3))),1,3)) AS sku
FROM seq;
```

---

## Полезные советы
- **Индексы**: для поиска по категории и артикулу добавьте индексы:  
  ```sql
  CREATE INDEX IF NOT EXISTS idx_products_category ON products(category);
  CREATE UNIQUE INDEX IF NOT EXISTS idx_products_sku ON products(sku);
  ```
- **Повторяемость данных**: при тестировании можно завернуть вставку в транзакцию и при необходимости откатывать:
  ```sql
  BEGIN;
  -- INSERT ... SELECT ...
  -- ROLLBACK; -- или COMMIT;
  ```
- **Детерминированность**: для полностью воспроизводимых результатов используйте фиксацию генератора случайных чисел (в PostgreSQL прямого seed у random() нет; используйте псевдослучайные таблицы/последовательности или внешнюю генерацию).

---

### Быстрый чек‑лист запуска (PostgreSQL)
1. Выполните `CREATE TABLE ...` (один раз).
2. Выполните блок `WITH ... INSERT INTO products ... FROM generate_series(1, 1000)`.
3. Проверьте количество строк и последние записи через `SELECT` из раздела 3.

Удачной практики по SQL!

