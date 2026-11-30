-- Метрика 2: Топ-10 категорий по выручке.
-- Цель: понять, какие категории товаров приносят основной доход и насколько он сосредоточен в нескольких категориях.

-- Таблицы: order_items, products, product_category_name_translation, orders.

-- Определим что считаем выручкой, так как платежи в order_payments связаны с заказом, а не с товаром, то возьмем данные из order_items, 
-- где price - выручка товаров.


-- Разобъем запрос, здесь заменим пропуски и присоединим таблицы + определим статус
WITH items AS (
    SELECT
        oi.order_id,
        oi.price,
        -- Заменим пропуски имена категорий на 'unknown'
        COALESCE(t.product_category_name_english, p.product_category_name, 'unknown') AS category
    FROM order_items AS oi
    JOIN orders AS o
        on o.order_id = oi.order_id
    JOIN products AS p
        on p.product_id = oi.product_id
    LEFT JOIN product_category_name_translation AS t
        on t.product_category_name = p.product_category_name
    WHERE o.order_status = 'delivered'
)

-- Основной запрос с агрегациями и выводом топ-10 категорий
SELECT 
    category,
    ROUND(SUM(price), 2) AS revenue,
    COUNT(*) AS items_sold, 
    COUNT(DISTINCT order_id) AS orders,
    ROUND(AVG(price), 2) AS avg_price
FROM items 
GROUP BY category
ORDER BY revenue DESC
LIMIT 10;