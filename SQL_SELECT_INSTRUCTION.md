# Инструкция по работе с оператором SELECT в SQL

## Содержание
1. [Основы SELECT](#основы-select)
2. [Фильтрация данных - WHERE](#фильтрация-данных---where)
3. [Сортировка - ORDER BY](#сортировка---order-by)
4. [Ограничение результатов - LIMIT](#ограничение-результатов---limit)
5. [Агрегатные функции](#агрегатные-функции)
6. [Группировка - GROUP BY](#группировка---group-by)
7. [Фильтрация групп - HAVING](#фильтрация-групп---having)
8. [Подзапросы](#подзапросы)
9. [Создание связанных таблиц](#создание-связанных-таблиц)
10. [Объединение таблиц - JOINS](#объединение-таблиц---joins)

---

## Основы SELECT

Оператор `SELECT` используется для извлечения данных из базы данных.

### Базовый синтаксис:
```sql
SELECT column1, column2, ...
FROM table_name;
```

### Примеры:

```sql
-- Выбрать все столбцы
SELECT * FROM products;

-- Выбрать конкретные столбцы
SELECT name, price FROM products;

-- Выбрать с псевдонимами (алиасами)
SELECT name AS product_name, price AS product_price FROM products;

-- Выбрать уникальные значения
SELECT DISTINCT category FROM products;
```

---

## Фильтрация данных - WHERE

Оператор `WHERE` используется для фильтрации записей по условию.

### Синтаксис:
```sql
SELECT column1, column2, ...
FROM table_name
WHERE condition;
```

### Операторы сравнения:
- `=` - равно
- `<>` или `!=` - не равно
- `>` - больше
- `<` - меньше
- `>=` - больше или равно
- `<=` - меньше или равно
- `BETWEEN` - в диапазоне
- `LIKE` - поиск по шаблону
- `IN` - в списке значений

### Примеры:

```sql
-- Простое сравнение
SELECT * FROM products WHERE price > 100;

-- Диапазон значений
SELECT * FROM products WHERE price BETWEEN 50 AND 150;

-- Поиск по шаблону
SELECT * FROM products WHERE name LIKE '%phone%';
-- % - любое количество символов
-- _ - один символ

-- Поиск в списке значений
SELECT * FROM products WHERE category IN ('Electronics', 'Books', 'Clothing');

-- Проверка на NULL
SELECT * FROM products WHERE description IS NULL;
SELECT * FROM products WHERE description IS NOT NULL;
```

### Логические операторы:

```sql
-- AND - все условия должны быть истинны
SELECT * FROM products WHERE price > 50 AND category = 'Electronics';

-- OR - хотя бы одно условие должно быть истинно
SELECT * FROM products WHERE category = 'Electronics' OR category = 'Books';

-- NOT - инверсия условия
SELECT * FROM products WHERE NOT category = 'Electronics';

-- Комбинация операторов (используйте скобки для группировки)
SELECT * FROM products 
WHERE (category = 'Electronics' OR category = 'Books') 
AND price > 100;
```

---

## Сортировка - ORDER BY

Оператор `ORDER BY` используется для сортировки результатов запроса.

### Синтаксис:
```sql
SELECT column1, column2, ...
FROM table_name
ORDER BY column1 [ASC|DESC], column2 [ASC|DESC], ...;
```

- `ASC` - по возрастанию (по умолчанию)
- `DESC` - по убыванию

### Примеры:

```sql
-- Сортировка по одному столбцу
SELECT * FROM products ORDER BY price ASC;
SELECT * FROM products ORDER BY price DESC;

-- Сортировка по нескольким столбцам
SELECT * FROM products 
ORDER BY category ASC, price DESC;

-- Сортировка с использованием номера столбца
SELECT name, price, category FROM products 
ORDER BY 3, 2 DESC;  -- 3 = category, 2 = price
```

---

## Ограничение результатов - LIMIT

Оператор `LIMIT` используется для ограничения количества возвращаемых записей.

### Синтаксис:
```sql
SELECT column1, column2, ...
FROM table_name
LIMIT number;

-- С пропуском (offset)
SELECT column1, column2, ...
FROM table_name
LIMIT number OFFSET offset_number;
```

### Примеры:

```sql
-- Первые 10 записей
SELECT * FROM products LIMIT 10;

-- Топ-5 самых дорогих товаров
SELECT * FROM products ORDER BY price DESC LIMIT 5;

-- Пагинация (страница 2, по 20 записей на странице)
SELECT * FROM products LIMIT 20 OFFSET 20;

-- Альтернативный синтаксис (SQLite, MySQL)
SELECT * FROM products LIMIT 20, 10;  -- пропустить 20, взять 10
```

---

## Агрегатные функции

Агрегатные функции выполняют вычисления на наборе значений и возвращают одно значение.

### Основные агрегатные функции:

- `COUNT()` - подсчет количества строк
- `SUM()` - сумма значений
- `AVG()` - среднее значение
- `MIN()` - минимальное значение
- `MAX()` - максимальное значение

### Примеры:

```sql
-- Подсчет количества товаров
SELECT COUNT(*) FROM products;
SELECT COUNT(DISTINCT category) FROM products;  -- уникальные категории

-- Сумма всех цен
SELECT SUM(price) FROM products;

-- Средняя цена
SELECT AVG(price) FROM products;

-- Минимальная и максимальная цена
SELECT MIN(price) AS min_price, MAX(price) AS max_price FROM products;

-- Комбинация функций
SELECT 
    COUNT(*) AS total_products,
    AVG(price) AS average_price,
    MIN(price) AS min_price,
    MAX(price) AS max_price,
    SUM(price) AS total_value
FROM products;
```

---

## Группировка - GROUP BY

Оператор `GROUP BY` группирует строки с одинаковыми значениями в сводные строки.

### Синтаксис:
```sql
SELECT column1, aggregate_function(column2)
FROM table_name
GROUP BY column1;
```

### Примеры:

```sql
-- Количество товаров в каждой категории
SELECT category, COUNT(*) AS product_count
FROM products
GROUP BY category;

-- Средняя цена по категориям
SELECT category, AVG(price) AS avg_price
FROM products
GROUP BY category;

-- Группировка по нескольким столбцам
SELECT category, brand, COUNT(*) AS count, AVG(price) AS avg_price
FROM products
GROUP BY category, brand;

-- С сортировкой
SELECT category, COUNT(*) AS product_count
FROM products
GROUP BY category
ORDER BY product_count DESC;
```

---

## Фильтрация групп - HAVING

Оператор `HAVING` используется для фильтрации групп (работает после `GROUP BY`).

> **Важно:** `WHERE` фильтрует строки до группировки, `HAVING` фильтрует группы после группировки.

### Синтаксис:
```sql
SELECT column1, aggregate_function(column2)
FROM table_name
GROUP BY column1
HAVING condition;
```

### Примеры:

```sql
-- Категории с более чем 10 товарами
SELECT category, COUNT(*) AS product_count
FROM products
GROUP BY category
HAVING COUNT(*) > 10;

-- Категории со средней ценой больше 100
SELECT category, AVG(price) AS avg_price
FROM products
GROUP BY category
HAVING AVG(price) > 100;

-- Комбинация WHERE и HAVING
SELECT category, AVG(price) AS avg_price
FROM products
WHERE price > 0  -- сначала фильтруем строки
GROUP BY category
HAVING AVG(price) > 50  -- потом фильтруем группы
ORDER BY avg_price DESC;
```

---

## Подзапросы

Подзапрос (subquery) - это запрос внутри другого запроса.

### Типы подзапросов:

#### 1. В условии WHERE

```sql
-- Товары дороже средней цены
SELECT name, price
FROM products
WHERE price > (SELECT AVG(price) FROM products);

-- Товары из категорий с количеством > 5
SELECT *
FROM products
WHERE category IN (
    SELECT category
    FROM products
    GROUP BY category
    HAVING COUNT(*) > 5
);
```

#### 2. В списке SELECT

```sql
-- Разница цены товара от средней цены
SELECT 
    name,
    price,
    (SELECT AVG(price) FROM products) AS avg_price,
    price - (SELECT AVG(price) FROM products) AS price_difference
FROM products;
```

#### 3. В FROM (производная таблица)

```sql
-- Средняя цена по категориям, где средняя > 100
SELECT *
FROM (
    SELECT category, AVG(price) AS avg_price
    FROM products
    GROUP BY category
) AS category_stats
WHERE avg_price > 100;
```

---

## Создание связанных таблиц

Прежде чем работать с JOIN, нужно понимать концепцию связанных таблиц.

### Типы связей:

1. **Один ко многим (1:N)** - самая распространенная
2. **Многие ко многим (N:M)** - через промежуточную таблицу
3. **Один к одному (1:1)** - редко используется

### Пример создания связанных таблиц:

#### Таблица products (уже существует)
```sql
CREATE TABLE products (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL,
    price REAL NOT NULL,
    category TEXT,
    sku TEXT UNIQUE,
    description TEXT
);
```

#### Таблица customers (покупатели)
```sql
CREATE TABLE customers (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL,
    email TEXT UNIQUE NOT NULL,
    phone TEXT,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);
```

#### Таблица orders (заказы) - связь с customers и products
```sql
CREATE TABLE orders (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    customer_id INTEGER NOT NULL,
    order_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    total_amount REAL,
    status TEXT DEFAULT 'pending',
    FOREIGN KEY (customer_id) REFERENCES customers(id)
);
```

#### Таблица order_items (товары в заказе) - связь многие-ко-многим
```sql
CREATE TABLE order_items (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    order_id INTEGER NOT NULL,
    product_id INTEGER NOT NULL,
    quantity INTEGER NOT NULL DEFAULT 1,
    price REAL NOT NULL,
    FOREIGN KEY (order_id) REFERENCES orders(id),
    FOREIGN KEY (product_id) REFERENCES products(id)
);
```

### Заполнение тестовыми данными:

```sql
-- Добавляем покупателей
INSERT INTO customers (name, email, phone) VALUES
('Иван Иванов', 'ivan@example.com', '+7-900-111-2233'),
('Мария Петрова', 'maria@example.com', '+7-900-444-5566'),
('Алексей Сидоров', 'alexey@example.com', '+7-900-777-8899');

-- Добавляем заказы
INSERT INTO orders (customer_id, total_amount, status) VALUES
(1, 299.99, 'completed'),
(1, 599.50, 'pending'),
(2, 149.99, 'completed'),
(3, 899.00, 'shipped');

-- Добавляем товары в заказы
INSERT INTO order_items (order_id, product_id, quantity, price) VALUES
(1, 1, 2, 149.99),
(1, 3, 1, 299.99),
(2, 2, 1, 599.50),
(3, 5, 3, 49.99),
(4, 1, 1, 899.00);
```

---

## Объединение таблиц - JOINS

JOIN используется для объединения строк из двух или более таблиц на основе связанных между ними столбцов.

### Типы JOIN:

1. **INNER JOIN** - только совпадающие записи
2. **LEFT JOIN** (LEFT OUTER JOIN) - все записи из левой таблицы
3. **RIGHT JOIN** (RIGHT OUTER JOIN) - все записи из правой таблицы (не поддерживается в SQLite)
4. **FULL OUTER JOIN** - все записи из обеих таблиц (не поддерживается в SQLite)
5. **CROSS JOIN** - декартово произведение

---

### 1. INNER JOIN

Возвращает только те записи, которые имеют совпадения в обеих таблицах.

#### Синтаксис:
```sql
SELECT columns
FROM table1
INNER JOIN table2 ON table1.column = table2.column;
```

#### Примеры:

```sql
-- Заказы с информацией о покупателях
SELECT 
    orders.id AS order_id,
    orders.order_date,
    orders.total_amount,
    customers.name AS customer_name,
    customers.email
FROM orders
INNER JOIN customers ON orders.customer_id = customers.id;

-- Сокращенный синтаксис (без INNER)
SELECT 
    o.id,
    o.order_date,
    c.name
FROM orders o
JOIN customers c ON o.customer_id = c.id;

-- Товары в заказах с подробной информацией
SELECT 
    o.id AS order_id,
    c.name AS customer_name,
    p.name AS product_name,
    oi.quantity,
    oi.price,
    (oi.quantity * oi.price) AS subtotal
FROM orders o
INNER JOIN customers c ON o.customer_id = c.id
INNER JOIN order_items oi ON o.id = oi.order_id
INNER JOIN products p ON oi.product_id = p.id;
```

---

### 2. LEFT JOIN (LEFT OUTER JOIN)

Возвращает все записи из левой таблицы и совпадающие записи из правой. Если совпадений нет, возвращает NULL.

#### Синтаксис:
```sql
SELECT columns
FROM table1
LEFT JOIN table2 ON table1.column = table2.column;
```

#### Примеры:

```sql
-- Все покупатели и их заказы (включая тех, у кого нет заказов)
SELECT 
    c.name AS customer_name,
    c.email,
    o.id AS order_id,
    o.total_amount
FROM customers c
LEFT JOIN orders o ON c.id = o.customer_id;

-- Покупатели без заказов
SELECT 
    c.name,
    c.email
FROM customers c
LEFT JOIN orders o ON c.id = o.customer_id
WHERE o.id IS NULL;

-- Все товары и количество их продаж
SELECT 
    p.name AS product_name,
    p.price,
    COALESCE(SUM(oi.quantity), 0) AS total_sold
FROM products p
LEFT JOIN order_items oi ON p.id = oi.product_id
GROUP BY p.id, p.name, p.price
ORDER BY total_sold DESC;
```

---

### 3. CROSS JOIN

Возвращает декартово произведение - каждая строка из первой таблицы комбинируется с каждой строкой из второй.

#### Синтаксис:
```sql
SELECT columns
FROM table1
CROSS JOIN table2;
```

#### Примеры:

```sql
-- Все возможные комбинации товаров и покупателей
SELECT 
    c.name AS customer_name,
    p.name AS product_name
FROM customers c
CROSS JOIN products p
LIMIT 10;

-- Без CROSS JOIN (альтернативный синтаксис)
SELECT 
    c.name,
    p.name
FROM customers c, products p
LIMIT 10;
```

---

### 4. SELF JOIN

Таблица объединяется сама с собой (полезно для иерархических данных).

#### Пример с категориями и подкатегориями:

```sql
-- Создадим таблицу категорий с иерархией
CREATE TABLE categories (
    id INTEGER PRIMARY KEY,
    name TEXT NOT NULL,
    parent_id INTEGER,
    FOREIGN KEY (parent_id) REFERENCES categories(id)
);

INSERT INTO categories (id, name, parent_id) VALUES
(1, 'Электроника', NULL),
(2, 'Смартфоны', 1),
(3, 'Ноутбуки', 1),
(4, 'Одежда', NULL),
(5, 'Мужская', 4),
(6, 'Женская', 4);

-- Категории и их родители
SELECT 
    c.name AS category,
    p.name AS parent_category
FROM categories c
LEFT JOIN categories p ON c.parent_id = p.id;
```

---

### Полный пример с множественными JOIN:

```sql
-- Полная информация о заказах
SELECT 
    o.id AS order_id,
    o.order_date,
    o.status,
    c.name AS customer_name,
    c.email AS customer_email,
    p.name AS product_name,
    p.sku AS product_sku,
    oi.quantity,
    oi.price AS item_price,
    (oi.quantity * oi.price) AS item_total
FROM orders o
INNER JOIN customers c ON o.customer_id = c.id
INNER JOIN order_items oi ON o.id = oi.order_id
INNER JOIN products p ON oi.product_id = p.id
WHERE o.status = 'completed'
ORDER BY o.order_date DESC, o.id, p.name;
```

---

## Практические примеры аналитических запросов

### 1. Топ-5 покупателей по сумме заказов

```sql
SELECT 
    c.name AS customer_name,
    COUNT(o.id) AS order_count,
    SUM(o.total_amount) AS total_spent
FROM customers c
INNER JOIN orders o ON c.id = o.customer_id
GROUP BY c.id, c.name
ORDER BY total_spent DESC
LIMIT 5;
```

### 2. Самые продаваемые товары

```sql
SELECT 
    p.name AS product_name,
    p.category,
    SUM(oi.quantity) AS total_quantity,
    SUM(oi.quantity * oi.price) AS total_revenue
FROM products p
INNER JOIN order_items oi ON p.id = oi.product_id
GROUP BY p.id, p.name, p.category
ORDER BY total_quantity DESC
LIMIT 10;
```

### 3. Анализ продаж по категориям

```sql
SELECT 
    p.category,
    COUNT(DISTINCT o.id) AS order_count,
    SUM(oi.quantity) AS items_sold,
    SUM(oi.quantity * oi.price) AS total_revenue,
    AVG(oi.price) AS avg_item_price
FROM orders o
INNER JOIN order_items oi ON o.id = oi.order_id
INNER JOIN products p ON oi.product_id = p.id
WHERE o.status = 'completed'
GROUP BY p.category
ORDER BY total_revenue DESC;
```

### 4. Заказы за последний месяц

```sql
SELECT 
    DATE(o.order_date) AS order_day,
    COUNT(o.id) AS order_count,
    SUM(o.total_amount) AS daily_revenue
FROM orders o
WHERE o.order_date >= DATE('now', '-30 days')
GROUP BY DATE(o.order_date)
ORDER BY order_day DESC;
```

---

## Полезные советы

### 1. Использование псевдонимов (aliases)
Упрощает чтение и написание запросов:
```sql
SELECT c.name, o.order_date
FROM customers c
JOIN orders o ON c.id = o.customer_id;
```

### 2. Порядок выполнения операторов SQL:
1. `FROM` / `JOIN` - выбор таблиц
2. `WHERE` - фильтрация строк
3. `GROUP BY` - группировка
4. `HAVING` - фильтрация групп
5. `SELECT` - выбор столбцов
6. `ORDER BY` - сортировка
7. `LIMIT` - ограничение результатов

### 3. Оптимизация производительности:
- Используйте индексы на столбцах, используемых в JOIN и WHERE
- Избегайте `SELECT *`, выбирайте только нужные столбцы
- Используйте `LIMIT` для больших выборок
- Фильтруйте данные в `WHERE` до группировки, когда возможно

### 4. Проверка плана выполнения запроса:
```sql
EXPLAIN QUERY PLAN
SELECT * FROM products WHERE price > 100;
```

---

## ⚠️ Безопасность: SQL Injection

### ❌ НЕБЕЗОПАСНО - Конкатенация строк

```python
import sqlite3

# ОПАСНО! Уязвимость к SQL Injection
def get_product_unsafe(product_name):
    conn = sqlite3.connect('shop.db')
    cursor = conn.cursor()
    
    # Конкатенация пользовательского ввода напрямую в запрос
    query = f"SELECT * FROM products WHERE name = '{product_name}'"
    cursor.execute(query)
    
    result = cursor.fetchall()
    conn.close()
    return result

# Атака: злоумышленник может передать:
# product_name = "' OR '1'='1"
# Результат: SELECT * FROM products WHERE name = '' OR '1'='1'
# Вернёт ВСЕ товары из базы!

# Или хуже:
# product_name = "'; DROP TABLE products; --"
# Результат: удаление таблицы!
```

**Риск:** Злоумышленник может:
- Получить доступ ко всем данным
- Изменить или удалить данные
- Выполнить произвольные SQL-команды
- Получить административный доступ к системе

---

### ✅ БЕЗОПАСНО - Параметризованные запросы

```python
import sqlite3

# ПРАВИЛЬНО! Защита от SQL Injection
def get_product_safe(product_name):
    conn = sqlite3.connect('shop.db')
    cursor = conn.cursor()
    
    # Использование placeholder (?) для параметров
    query = "SELECT * FROM products WHERE name = ?"
    cursor.execute(query, (product_name,))
    
    result = cursor.fetchall()
    conn.close()
    return result

# Даже если передать: product_name = "' OR '1'='1"
# База воспримет это как БУКВАЛЬНУЮ строку для поиска
# Никакой SQL-инъекции не произойдёт!
```

### Примеры параметризованных запросов:

```python
# Один параметр
cursor.execute("SELECT * FROM products WHERE id = ?", (product_id,))

# Несколько параметров
cursor.execute(
    "SELECT * FROM products WHERE category = ? AND price > ?",
    (category, min_price)
)

# INSERT с параметрами
cursor.execute(
    "INSERT INTO products (name, price, category) VALUES (?, ?, ?)",
    (name, price, category)
)

# UPDATE с параметрами
cursor.execute(
    "UPDATE products SET price = ? WHERE sku = ?",
    (new_price, sku)
)

# IN с несколькими значениями
categories = ['Electronics', 'Books', 'Clothing']
placeholders = ','.join('?' * len(categories))
query = f"SELECT * FROM products WHERE category IN ({placeholders})"
cursor.execute(query, categories)
```

### Ключевые правила безопасности:

1. ✅ **ВСЕГДА** используйте `?` placeholders для пользовательских данных
2. ❌ **НИКОГДА** не используйте f-strings или конкатенацию с пользовательским вводом
3. ✅ Параметры передаются вторым аргументом в `execute()` как tuple
4. ✅ Для одного параметра используйте `(value,)` - запятая обязательна!

---

## Заключение

Оператор `SELECT` - это мощный инструмент для работы с данными. Освоив его различные конструкции и JOIN'ы, вы сможете:
- Извлекать нужные данные из базы
- Фильтровать и сортировать результаты
- Агрегировать и анализировать данные
- Объединять информацию из нескольких таблиц
- Создавать сложные аналитические отчеты

**Помните о безопасности!** Всегда используйте параметризованные запросы для защиты от SQL Injection.

**Практикуйтесь!** Лучший способ освоить SQL - это практика на реальных данных.

