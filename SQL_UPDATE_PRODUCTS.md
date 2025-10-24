# Оператор UPDATE в SQL на примере таблицы `products`

Этот файл — краткая, практичная инструкция по обновлению данных с помощью `UPDATE`. Основной фокус — на SQLite (у вас в проекте), но приведены примечания для PostgreSQL и MySQL.

---

## Что делает UPDATE
`UPDATE` изменяет существующие строки в таблице по заданному условию `WHERE`. Всегда проверяйте условие, чтобы не обновить все строки случайно.

---

## Базовый синтаксис
```sql
UPDATE table_name
SET column1 = expression1,
    column2 = expression2,
    ...
WHERE condition;  -- обязательно для точечных обновлений
```
- **SET**: перечисление столбцов и новых выражений/значений.
- **WHERE**: фильтр строк для обновления. Если его опустить, изменятся все строки таблицы.
- В SQLite и PostgreSQL можно использовать `RETURNING` для просмотра обновлённых строк.

> Примечание по вашей схеме `products` (SQLite):
> - Столбцы: `id (INTEGER PRIMARY KEY AUTOINCREMENT)`, `name (TEXT NOT NULL)`, `description (TEXT NOT NULL)`, `category (TEXT NOT NULL)`, `price (REAL NOT NULL)`, `sku (TEXT NOT NULL UNIQUE)`.

---

## Частые примеры на `products`

### 1) Обновить один товар по `id`
```sql
UPDATE products
SET price = 129.99
WHERE id = 42
RETURNING *;  -- SQLite ≥ 3.35 и PostgreSQL
```
Если ваша версия SQLite не поддерживает `RETURNING`, выполните отдельно `SELECT * FROM products WHERE id = 42;`.

### 2) Обновить несколько столбцов сразу
```sql
UPDATE products
SET name = 'Мягкая игрушка Тигр XL',
    description = description || ' Размер: 35 см.',
    price = price + 50
WHERE sku = 'TOY-TIGER-001'
RETURNING id, name, price, sku;
```
- Конкатенация строк в SQLite/PostgreSQL: `||`.
- Числовые выражения — обычная арифметика.

### 3) Массовое обновление по категории
```sql
UPDATE products
SET price = ROUND(price * 1.10, 2)
WHERE category = 'Игрушки';
```
Повышаем цену на 10% и округляем до двух знаков.

### 4) Условное обновление с `CASE`
```sql
UPDATE products
SET price = ROUND(
  price * CASE
    WHEN price < 50 THEN 1.20      -- +20% для дешёвых
    WHEN price BETWEEN 50 AND 200 THEN 1.10 -- +10%
    ELSE 1.05                       -- +5%
  END,
  2
);
```
Если хотите ограничить конкретной категорией, добавьте `WHERE category = '...'`.

### 5) Обновление на основании подзапроса (коррелированное)
Например, выровнять цены в категории до среднего по этой категории:
```sql
UPDATE products
SET price = (
  SELECT ROUND(avg_price, 2)
  FROM (
    SELECT category AS c, AVG(price) AS avg_price
    FROM products
    GROUP BY category
  ) AS agg
  WHERE agg.c = products.category
)
WHERE category = 'Игрушки';
```
Такой приём безопасен в SQLite и не требует `JOIN` в `UPDATE`.

### 6) Генерация нового уникального SKU для одной записи
```sql
UPDATE products
SET sku = (
  UPPER(HEX(randomblob(3))) || '-' || SUBSTR(UPPER(HEX(randomblob(3))), 1, 3)
)
WHERE id = 42;
```
- На `sku` стоит ограничение `UNIQUE`. Если сгенерированное значение случайно совпадёт, СУБД вернёт ошибку. Повторите операцию или предварительно проверьте уникальность.

### 7) Понизить цены только для дорогих товаров
```sql
UPDATE products
SET price = ROUND(price * 0.95, 2)
WHERE price >= 500;
```

### 8) Обновление «как из другой таблицы»
В SQLite нет синтаксиса `UPDATE ... JOIN`, но часто достаточно подзапроса:
```sql
-- пусть надо обнулить цену товаров, которые фигурируют в каких-то условиях во внешнем запросе
UPDATE products
SET price = 0
WHERE sku IN (
  SELECT sku FROM products WHERE category = 'Списать'
);
```
Для PostgreSQL эквивалент — см. раздел «Различия синтаксиса». Для MySQL — `UPDATE ... JOIN` (ниже).

---

## Безопасные практики
- Всегда начинайте с предварительного просмотра строк:
  ```sql
  SELECT id, name, price FROM products
  WHERE category = 'Игрушки';
  ```
- Оценивайте объём изменений до апдейта:
  ```sql
  SELECT COUNT(*) FROM products WHERE category = 'Игрушки';
  ```
- Используйте транзакции при массовых изменениях:
  ```sql
  BEGIN;
  UPDATE products
  SET price = ROUND(price * 1.10, 2)
  WHERE category = 'Игрушки';

  -- SQLite: посмотреть, сколько строк изменено
  SELECT changes() AS affected_rows;

  -- Если всё верно
  COMMIT;
  -- Если нужно отменить
  -- ROLLBACK;
  ```
- Для «сухого прогона» в SQLite используйте SAVEPOINT/ROLLBACK TO:
  ```sql
  SAVEPOINT dry_run;
  UPDATE products SET price = price + 1 WHERE category = 'Игрушки';
  -- проверка
  ROLLBACK TO dry_run;  -- отменяет только что сделанные изменения
  RELEASE dry_run;      -- закрывает сейвпоинт
  ```

---

## Различия синтаксиса между SQLite, PostgreSQL и MySQL

### SQLite
- Поддерживает `RETURNING` (SQLite ≥ 3.35). Если не работает — выполните `SELECT` после `UPDATE`.
- Нет родного `UPDATE ... JOIN`. Используйте коррелированные/вложенные подзапросы, как в примере №5.
- Полезные функции: `changes()` (число затронутых строк), `randomblob()`, `hex()`.

### PostgreSQL
- Полноценная поддержка `RETURNING`:
  ```sql
  UPDATE products p
  SET price = s.new_price
  FROM (
    SELECT category, AVG(price) AS new_price
    FROM products
    GROUP BY category
  ) s
  WHERE s.category = p.category
  AND p.category = 'Игрушки'
  RETURNING p.id, p.price;
  ```
- Есть `UPDATE ... FROM` для обновлений по данным из других таблиц.

### MySQL
- Нет стандартного `RETURNING` для `UPDATE` (используйте отдельный `SELECT`).
- Используйте `UPDATE ... JOIN` для обновлений на основе другой таблицы/набора:
  ```sql
  UPDATE products p
  JOIN (
    SELECT category, AVG(price) AS avg_price
    FROM products
    GROUP BY category
  ) s ON s.category = p.category
  SET p.price = ROUND(s.avg_price, 2)
  WHERE p.category = 'Игрушки';
  ```

---

## Чек‑лист перед запуском UPDATE
- Условие `WHERE` написано и проверено предварительным `SELECT`.
- Понимаете, сколько строк изменится (`SELECT COUNT(*) ...`).
- При массовых обновлениях — в транзакции (`BEGIN`/`COMMIT`), с возможностью отката.
- Учитываете ограничения (`NOT NULL`, `UNIQUE`, `CHECK`) — например, `price >= 0`, уникальность `sku`.
- Для отчётности — используйте `RETURNING` (если поддерживается) или последующий `SELECT`.

---

## Быстрая шпаргалка (SQLite)
```sql
-- Точечный апдейт
UPDATE products SET price = 199.99 WHERE id = 1 RETURNING *;

-- Массовое изменение с округлением
UPDATE products SET price = ROUND(price * 1.10, 2) WHERE category = 'Игрушки';

-- Условный апдейт через CASE
UPDATE products
SET price = ROUND(price * CASE WHEN price < 50 THEN 1.2 ELSE 1.05 END, 2)
WHERE category = 'Аксессуары';

-- Коррелированный подзапрос
UPDATE products
SET price = (
  SELECT ROUND(AVG(price), 2)
  FROM products AS p2
  WHERE p2.category = products.category
)
WHERE category = 'Игры';
```

Удачной практики с `UPDATE`! Если нужно — могу добавить раздел с вашими типовыми сценариями, и мы превратим эти примеры в готовые скрипты под вашу базу.
