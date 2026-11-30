-- Метрика 3: Доля опозданий заказов по штатам клиентов.
-- Цель: найти регионы, где чаще всего нарушают обещанный срок, и понять масштаб проблемы.
-- Таблицы: orders, customers

-- Подзадачи:
    -- 1. Берем доставленные заказы с датой доставки.
    -- 2. Опоздание - дата доставки позже обещанной даты.
    -- 3. Штаты с числом заказов меньше 100 исключаем (доля нестабильна).

SELECT
    c.customer_state AS state,
    COUNT(*) AS orders,
    ROUND(
        -- Считаем долю
        AVG(
            -- Заказ опоздал - 1, не опоздал - 0
            -- CAST(... AS DATE) - чтобы не было проблем с часами и минутами, то отрезаем, оставляя только календарный день
            CASE WHEN CAST(o.order_delivered_customer_date AS DATE) > o.order_estimated_delivery_date
                THEN 1 ELSE 0
        END) * 100, 2
    ) AS late_pct,

    ROUND(AVG(
            -- Считаем разницу в днях между доставкой и покупкой
            date_diff('day', o.order_purchase_timestamp, o.order_delivered_customer_date)
        ), 
    1) AS avg_delivery_days
FROM orders AS o
JOIN customers AS c
    on c.customer_id = o.customer_id
WHERE o.order_status = 'delivered'
    -- Проверяем, чтобы дата была известна
    AND o.order_delivered_customer_date IS NOT NULL
GROUP BY c.customer_state
-- Исключаем кол-во заказов меньше 100, чтобы не было сильно искажение
HAVING COUNT(*) >= 100
ORDER BY late_pct DESC;