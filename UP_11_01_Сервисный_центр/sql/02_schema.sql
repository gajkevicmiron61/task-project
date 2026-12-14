-- Выполнять после подключения к БД service_center.
CREATE SCHEMA service_center;
REVOKE ALL ON SCHEMA service_center FROM PUBLIC;

CREATE TABLE service_center.clients (
    client_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    full_name VARCHAR(150) NOT NULL,
    phone VARCHAR(20) NOT NULL UNIQUE,
    email VARCHAR(150) UNIQUE,
    created_at DATE NOT NULL DEFAULT CURRENT_DATE,
    CONSTRAINT chk_clients_name CHECK (length(trim(full_name)) >= 5)
);

CREATE TABLE service_center.devices (
    device_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    client_id BIGINT NOT NULL REFERENCES service_center.clients(client_id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    device_type VARCHAR(60) NOT NULL,
    brand VARCHAR(80) NOT NULL,
    model VARCHAR(100) NOT NULL,
    serial_number VARCHAR(100) UNIQUE,
    received_notes TEXT,
    CONSTRAINT chk_devices_type CHECK (length(trim(device_type)) > 0)
);

CREATE TABLE service_center.employees (
    employee_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    full_name VARCHAR(150) NOT NULL,
    position VARCHAR(100) NOT NULL,
    phone VARCHAR(20) NOT NULL UNIQUE,
    hired_at DATE NOT NULL DEFAULT CURRENT_DATE
);

CREATE TABLE service_center.services (
    service_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    service_name VARCHAR(150) NOT NULL UNIQUE,
    description TEXT,
    current_price NUMERIC(12,2) NOT NULL,
    CONSTRAINT chk_services_price CHECK (current_price >= 0)
);

CREATE TABLE service_center.repair_orders (
    order_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    device_id BIGINT NOT NULL REFERENCES service_center.devices(device_id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    employee_id BIGINT NOT NULL REFERENCES service_center.employees(employee_id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    created_at DATE NOT NULL DEFAULT CURRENT_DATE,
    planned_end_date DATE,
    completed_at DATE,
    status VARCHAR(20) NOT NULL DEFAULT 'accepted',
    problem_description TEXT NOT NULL,
    CONSTRAINT chk_orders_status CHECK (
        status IN ('accepted', 'in_progress', 'completed', 'cancelled')
    ),
    CONSTRAINT chk_orders_planned_date CHECK (
        planned_end_date IS NULL OR planned_end_date >= created_at
    ),
    CONSTRAINT chk_orders_completion CHECK (
        (status = 'completed' AND completed_at IS NOT NULL)
        OR (status <> 'completed' AND completed_at IS NULL)
    ),
    CONSTRAINT chk_orders_completion_date CHECK (
        completed_at IS NULL OR completed_at >= created_at
    )
);

CREATE TABLE service_center.order_services (
    order_service_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    order_id BIGINT NOT NULL REFERENCES service_center.repair_orders(order_id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    service_id BIGINT NOT NULL REFERENCES service_center.services(service_id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    quantity INTEGER NOT NULL DEFAULT 1,
    unit_price NUMERIC(12,2) NOT NULL,
    CONSTRAINT uq_order_service UNIQUE (order_id, service_id),
    CONSTRAINT chk_order_services_quantity CHECK (quantity > 0),
    CONSTRAINT chk_order_services_price CHECK (unit_price >= 0)
);

COMMENT ON SCHEMA service_center IS 'Пользовательская схема базы данных сервисного центра';
COMMENT ON TABLE service_center.clients IS 'Клиенты сервисного центра';
COMMENT ON TABLE service_center.devices IS 'Устройства, принадлежащие клиентам';
COMMENT ON TABLE service_center.employees IS 'Сотрудники сервисного центра';
COMMENT ON TABLE service_center.services IS 'Каталог услуг и текущих цен';
COMMENT ON TABLE service_center.repair_orders IS 'Заказы на ремонт устройств';
COMMENT ON TABLE service_center.order_services IS 'Позиции услуг в заказах; фиксирует цену на момент оформления';
