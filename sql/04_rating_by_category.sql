-- Метрика 4: Средняя оценка и доля плохих отзывов (оценка <= 3) по категориям.
-- Цель: найти категории, которые портят лояльность, и оценить долю плохих отзывов.
-- Таблицы: order_items(товарные позиции), orders(заказы), order_reviews(отзывы), products(товары), product_category_name_translation(англ. название категорий)

-- Подзадачи:
-- 1. Взять только доставленные заказы, категории с числом заказов меньше 100 исключаем.
-- 2. Считаем по строкам "товарная позиция + отзыв". Заказ с несколькими товарами одной категории учитываетсяя один раз, а с двумя оба.

SELECT 
    -- Заменяет NULL на 'неизвестно'
    COALESCE(t.product_category_name_english, 'unknown') AS category,

    -- Кол-во заказов
    COUNT(DISTINCT oi.order_id) AS orders,

    -- Считаем среднюю оценку отзывов
    ROUND(AVG(r.review_score), 2) AS avg_score,

    -- Считаем долю плохих оценок, больше 3 - 1, меньше 3 - 0
    ROUND(AVG(
        CASE WHEN r.review_score <= 3
        THEN 1 ELSE 0
        END)
    * 100, 2) AS bad_review_pct

-- Главная таблица, потому что нужна категория, которая привязана к товару
FROM order_items AS oi

-- Присоединяем таблицы
JOIN orders AS o
    on o.order_id = oi.order_id
JOIN order_reviews AS r
    on r.order_id = o.order_id
JOIN products AS p
    on p.product_id = oi.product_id
LEFT JOIN product_category_name_translation AS t
    on t.product_category_name = p.product_category_name

-- Условие + группировка + условие после группировки, затем сортировка по средней оценки
WHERE o.order_status = 'delivered'
GROUP BY category
HAVING COUNT(*) >= 100
ORDER BY avg_score DESC;
