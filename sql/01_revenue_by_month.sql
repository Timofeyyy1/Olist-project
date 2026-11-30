-- Метрика 1: Выручка и число заказов по месяцам
-- Берем сумму платежей "payment_value" из таблицы order_payments и условие, что заказы доставленные. Месяц определим по дате закупки (orders_purchase_timestamp).

-- Сначала посчитаем все платежи для каждого заказа, чтобы сразу не соединять таблицы, а то строки могут размножиться
WITH payments_per_order AS(
    SELECT 
        order_id,   
        SUM(payment_value) AS order_revenue
    FROM order_payments
    GROUP BY order_id
)

-- Уже посчитанные платежи соединим с таблицей заказов и вычислим по месяцам, дополнительно добавим средний чек
SELECT 
    date_trunc('month', o.order_purchase_timestamp) AS d_month,
    COUNT(*) AS orders,
    ROUND(SUM(p.order_revenue), 2) AS revenue,
    ROUND(AVG(p.order_revenue), 2) AS avg_order_value
FROM orders as o
JOIN payments_per_order as p 
    on p.order_id = o.order_id
WHERE o.order_status = 'delivered'
GROUP BY d_month
ORDER BY d_month;
