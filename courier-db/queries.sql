-- 1. Реестр отправлений
SELECT o.tracking_number, s.full_name AS sender, r.full_name AS recipient,
       st.name AS status, o.total_cost, o.created_at
FROM orders o
JOIN clients s ON s.client_id = o.sender_id
JOIN clients r ON r.client_id = o.recipient_id
JOIN statuses st USING (status_id)
ORDER BY o.created_at DESC;

-- 2. Заказы отправителя
SELECT tracking_number, total_cost FROM orders
WHERE sender_id = 3 ORDER BY created_at;

-- 3. Активность клиентов, включая тех, кто только получал посылки
SELECT c.full_name, count(o.order_id) AS sent
FROM clients c LEFT JOIN orders o ON o.sender_id = c.client_id
GROUP BY c.client_id ORDER BY sent DESC, c.client_id;

-- 4. Распределение заказов
SELECT o.tracking_number, coalesce(c.full_name, 'Не назначен') AS courier
FROM orders o LEFT JOIN couriers c USING (courier_id)
ORDER BY o.order_id;

-- 5. Доставки курьера за период
SELECT o.tracking_number, h.event_datetime
FROM orders o JOIN tracking_history h USING (order_id)
JOIN statuses s ON s.status_id = h.status_id
WHERE o.courier_id = 1 AND s.code = 'DELIVERED'
  AND h.event_datetime >= DATE '2024-03-01'
  AND h.event_datetime < DATE '2024-04-01';

-- 6. Сколько заказов в каждом статусе
SELECT s.name, count(o.order_id) AS orders_count
FROM statuses s LEFT JOIN orders o USING (status_id)
GROUP BY s.status_id ORDER BY s.status_id;

-- 7. Путь одной посылки
SELECT h.event_datetime, s.name, h.notes
FROM tracking_history h JOIN orders o USING (order_id)
JOIN statuses s ON s.status_id = h.status_id
WHERE o.tracking_number = 'TRK-20240315-0004'
ORDER BY h.event_datetime, h.event_id;

-- 8. Сверка стоимости с тарифом
SELECT o.tracking_number, t.name, p.weight_kg, o.total_cost,
       round(t.base_cost + t.cost_per_kg * p.weight_kg, 2) AS calculated
FROM orders o JOIN tariffs t USING (tariff_id)
JOIN packages p USING (package_id)
ORDER BY o.order_id;

-- 9. Свободные курьеры
SELECT full_name FROM couriers WHERE status = 'free' ORDER BY full_name;

-- 10. Чистые поступления по дням с учётом возвратов
SELECT payment_datetime::date AS day, sum(amount) AS net_amount
FROM payments GROUP BY day ORDER BY day;

-- 11. Адреса получателей
SELECT c.full_name, a.city, a.address
FROM clients c JOIN addresses a USING (client_id)
WHERE a.address_type = 'delivery' ORDER BY c.client_id;

-- 12. Заказы, ожидающие оплаты
SELECT tracking_number, total_cost, payment_method
FROM orders WHERE payment_status = 'pending' ORDER BY created_at;
