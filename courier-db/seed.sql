-- 1. Статусы
INSERT INTO statuses (code, name) VALUES
('NEW', 'Новый'),
('PROCESSING', 'В обработке'),
('PICKUP', 'Забран курьером'),
('IN_TRANSIT', 'В пути'),
('DELIVERED', 'Доставлен'),
('CANCELLED', 'Отменен'),
('RETURNED', 'Возвращен');

-- 2. Клиенты
INSERT INTO clients (full_name, phone, email) VALUES
('Иванов Алексей Сергеевич', 'DEMO-001', 'client1@example.org'),
('Петрова Мария Викторовна', 'DEMO-002', 'client2@example.org'),
('ООО "Быстрая Доставка"', 'DEMO-003', 'client3@example.org'),
('Сидоров Дмитрий Николаевич', 'DEMO-004', NULL),
('Козлова Елена Андреевна', 'DEMO-005', 'client4@example.org');

-- 3. Адреса
INSERT INTO addresses (client_id, address_type, address, city) VALUES
(1, 'delivery', 'Учебная улица, д. 1', 'Москва'),
(2, 'delivery', 'Учебная улица, д. 2', 'Москва'),
(3, 'delivery', 'Учебная улица, д. 3', 'Москва'),
(3, 'pickup', 'Учебная улица, д. 4', 'Москва'),
(4, 'delivery', 'Учебная улица, д. 5', 'Подольск'),
(5, 'delivery', 'Учебная улица, д. 6', 'Москва');

-- 4. Тарифы
INSERT INTO tariffs (name, base_cost, cost_per_kg, max_weight) VALUES
('Экспресс', 500.00, 50.00, 5.00),
('Стандарт', 250.00, 30.00, 20.00),
('Эконом', 150.00, 20.00, 10.00),
('Документы', 100.00, 0.00, 1.00);

-- 5. Курьеры
INSERT INTO couriers (full_name, phone, status) VALUES
('Смирнов Петр Иванович', 'DEMO-006', 'free'),
('Кузнецова Анна Михайловна', 'DEMO-007', 'busy'),
('Васильев Денис Сергеевич', 'DEMO-008', 'free'),
('Морозова Ольга Викторовна', 'DEMO-009', 'free');

-- 6. Сотрудники
INSERT INTO employees (login, full_name) VALUES
('ivanov_oper', 'Иванов Петр Сергеевич'),
('sidorova_man', 'Сидорова Мария Ивановна'),
('admin_main', 'Алексеев Дмитрий Владимирович');

-- 7. Грузы
INSERT INTO packages (weight_kg, estimated_value, type) VALUES
(0.5, 1000.00, 'documents'),
(1.2, 85000.00, 'goods'),
(3.5, 25000.00, 'goods'),
(8.0, 15000.00, 'goods'),
(5.0, 30000.00, 'fragile');

-- 8. Заказы (последние, так как зависят от всех предыдущих)
INSERT INTO orders (tracking_number, sender_id, recipient_id, delivery_address_id,
                   package_id, tariff_id, courier_id, status_id, total_cost,
                   payment_method, payment_status, created_at) VALUES
('TRK-20240315-0001', 3, 1, 1, 1, 4, 2, 3, 100.00, 'card_online', 'paid', '2024-03-15 09:15:00'),
('TRK-20240315-0002', 5, 2, 2, 2, 1, NULL, 1, 560.00, 'card_online', 'paid', '2024-03-15 14:00:00'),
('TRK-20240315-0003', 3, 5, 6, 3, 2, NULL, 1, 355.00, 'cash_on_delivery', 'pending', '2024-03-15 15:00:00'),
('TRK-20240315-0004', 4, 3, 3, 4, 3, 1, 5, 310.00, 'cash_to_courier', 'paid', '2024-03-14 10:00:00'),
('TRK-20240315-0005', 2, 4, 5, 5, 2, NULL, 6, 400.00, 'card_online', 'refunded', '2024-03-13 12:00:00');

-- 9. История отслеживания
INSERT INTO tracking_history (order_id, status_id, event_datetime, notes) VALUES
(1, 1, '2024-03-15 09:15:00', 'Заказ создан'),
(1, 2, '2024-03-15 09:30:00', 'Передан в обработку'),
(1, 3, '2024-03-15 10:30:00', 'Курьер забрал заказ'),
(2, 1, '2024-03-15 14:00:00', 'Заказ создан'),
(3, 1, '2024-03-15 15:00:00', 'Заказ создан'),
(4, 1, '2024-03-14 10:00:00', 'Заказ создан'),
(4, 2, '2024-03-14 11:00:00', 'Принят в обработку'),
(4, 3, '2024-03-14 12:15:00', 'Забран курьером'),
(4, 4, '2024-03-14 13:30:00', 'В пути к получателю'),
(4, 5, '2024-03-14 15:45:00', 'Доставлен получателю'),
(5, 1, '2024-03-13 12:00:00', 'Заказ создан'),
(5, 6, '2024-03-13 14:00:00', 'Заказ отменен клиентом');

-- 10. Платежи
INSERT INTO payments (order_id, amount, payment_datetime) VALUES
(1, 100.00, '2024-03-15 09:20:00'),
(2, 560.00, '2024-03-15 14:00:00'),
(4, 310.00, '2024-03-14 15:45:00'),
(5, 400.00, '2024-03-13 12:05:00'),
(5, -400.00, '2024-03-13 14:30:00');
