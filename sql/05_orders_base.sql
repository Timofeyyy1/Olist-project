-- Основная таблица, которую выгрузим в .csv, чтобы потом проанализировать и подготовить для моделирования.
-- Таблица представляет собой: одна строка = один заказ

-- Работаем с CTE, чтобы объединить наши запросы.
-- items_agg - нужен, чтобы сжать товары до одной строки на заказ, потому что у заказа может быть несколько позиций.
WITH items_agg AS(
    SELECT 
        order_id,
        COUNT(*) AS n_items,
        SUM(price) AS items_price,
        SUM(freight_value) AS freight_total,
        COUNT(DISTINCT seller_id) AS n_sellers
    FROM order_items
    GROUP BY order_id
),

-- payments_agg - поскольку заказ может быть оплачен несколькими способами, то мы сжимаем до общей суммы и числа платежей. 
payments_agg AS(
    SELECT 
        order_id,
        SUM(payment_value) AS payment_total,
        COUNT(*) AS n_payments,
    FROM order_payments
    GROUP BY order_id
),

-- reviews_one - у заказа могут быть несколько отзывов, поэтому мы оставим и рассмотрим только последний.
-- review_score - станет целевым показателем задачи "плохой отзыв".
reviews_one AS(
    SELECT 
        order_id,
        review_score,
        -- Мы припишем уникальный номер для отзыва и отсортируем по дате, чтобы взять самый новый. Для этого используем подзапрос и оконную функцию
        FROM(
            SELECT
                order_id,
                review_score,
                ROW_NUMBER() OVER (PARTITION BY order_id ORDER BY review_creation_date DESC, review_answer_timestamp DESC) AS rn
            FROM order_reviews
        )
    -- Берем первый отзыв
    WHERE rn = 1
)

-- Собираем все в одну таблицу.
SELECT 
    -- из orders: идентификатор, статус и даты (для срока доставки и опоздания)
    o.order_id,
    o.order_status,
    o.order_purchase_timestamp,
    o.order_approved_at,
    o.order_delivered_carrier_date,
    o.order_delivered_customer_date,
    o.order_estimated_delivery_date,

    -- из customers: регион, индекс (для расстояния), реальный клиент
    c.customer_unique_id,
    c.customer_zip_code_prefix,
    c.customer_city,
    c.customer_state,

    -- из items_agg
    i.n_items,
    i.items_price,
    i.freight_total,
    i.n_sellers,

    -- из payments_agg
    p.payment_total,
    p.n_payments,

    -- из reviews_one
    r.review_score

-- Используем LEFT JOIN, чтобы не потерять заказы без товаров, отзывов и платежей
-- customers присоединяем обычным JOIN, т.к. там связь 1:1
FROM orders AS o
JOIN customers AS c USING (customer_id)
LEFT JOIN items_agg AS i USING (order_id)
LEFT JOIN payments_agg AS p USING (order_id)
LEFT JOIN reviews_one AS r USING (order_id);