-- Справочник статусов
CREATE TABLE statuses (
    status_id SERIAL PRIMARY KEY,
    code VARCHAR(50) UNIQUE NOT NULL,
    name VARCHAR(100) NOT NULL
);

-- Клиенты
CREATE TABLE clients (
    client_id SERIAL PRIMARY KEY,
    full_name VARCHAR(255) NOT NULL,
    phone VARCHAR(20) NOT NULL UNIQUE,
    email VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Адреса
CREATE TABLE addresses (
    address_id SERIAL PRIMARY KEY,
    client_id INTEGER NOT NULL REFERENCES clients(client_id),
    address_type VARCHAR(20) NOT NULL CHECK (address_type IN ('pickup', 'delivery')),
    address TEXT NOT NULL,
    city VARCHAR(100) NOT NULL
);

-- Тарифы
CREATE TABLE tariffs (
    tariff_id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    base_cost DECIMAL(10,2) NOT NULL,
    cost_per_kg DECIMAL(10,2) DEFAULT 0,
    max_weight DECIMAL(10,2)
);

-- Грузы
CREATE TABLE packages (
    package_id SERIAL PRIMARY KEY,
    weight_kg DECIMAL(10,2) NOT NULL CHECK (weight_kg > 0),
    estimated_value DECIMAL(15,2),
    type VARCHAR(20) CHECK (type IN ('documents', 'goods', 'fragile'))
);

-- Курьеры
CREATE TABLE couriers (
    courier_id SERIAL PRIMARY KEY,
    full_name VARCHAR(255) NOT NULL,
    phone VARCHAR(20) NOT NULL UNIQUE,
    status VARCHAR(20) DEFAULT 'free'
);

-- Сотрудники (операторы)
CREATE TABLE employees (
    employee_id SERIAL PRIMARY KEY,
    login VARCHAR(50) UNIQUE NOT NULL,
    full_name VARCHAR(255) NOT NULL
);

-- Заказы
CREATE TABLE orders (
    order_id SERIAL PRIMARY KEY,
    tracking_number VARCHAR(50) UNIQUE NOT NULL,
    sender_id INTEGER NOT NULL REFERENCES clients(client_id),
    recipient_id INTEGER NOT NULL REFERENCES clients(client_id),
    delivery_address_id INTEGER NOT NULL REFERENCES addresses(address_id),
    package_id INTEGER NOT NULL REFERENCES packages(package_id),
    tariff_id INTEGER NOT NULL REFERENCES tariffs(tariff_id),
    courier_id INTEGER REFERENCES couriers(courier_id),
    status_id INTEGER NOT NULL REFERENCES statuses(status_id) DEFAULT 1,
    total_cost DECIMAL(10,2) NOT NULL CHECK (total_cost >= 0),
    payment_method VARCHAR(30) NOT NULL CHECK (payment_method IN ('card_online', 'cash_to_courier', 'cash_on_delivery')),
    payment_status VARCHAR(20) NOT NULL DEFAULT 'pending',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT different_sender_recipient CHECK (sender_id != recipient_id)
);

-- История отслеживания
CREATE TABLE tracking_history (
    event_id SERIAL PRIMARY KEY,
    order_id INTEGER NOT NULL REFERENCES orders(order_id),
    status_id INTEGER NOT NULL REFERENCES statuses(status_id),
    event_datetime TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    notes TEXT
);

-- Платежи
CREATE TABLE payments (
    payment_id SERIAL PRIMARY KEY,
    order_id INTEGER NOT NULL REFERENCES orders(order_id),
    amount DECIMAL(10,2) NOT NULL,
    payment_datetime TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Базовые индексы для производительности
CREATE INDEX idx_orders_status ON orders(status_id);
CREATE INDEX idx_orders_courier ON orders(courier_id);
CREATE INDEX idx_orders_created ON orders(created_at);
CREATE INDEX idx_addresses_client ON addresses(client_id);
CREATE INDEX idx_tracking_order ON tracking_history(order_id);
