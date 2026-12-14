-- D01. Создание заказа и двух позиций атомарно.
BEGIN;
WITH new_order AS (
    INSERT INTO service_center.repair_orders
      (device_id, employee_id, created_at, planned_end_date, status, problem_description)
    VALUES (1, 1, CURRENT_DATE, CURRENT_DATE + 7, 'accepted', 'Тестовый заказ для демонстрации D01')
    RETURNING order_id
)
INSERT INTO service_center.order_services (order_id, service_id, quantity, unit_price)
SELECT new_order.order_id, v.service_id, v.quantity, v.unit_price
FROM new_order
CROSS JOIN (VALUES
    (1, 1, 500.00::NUMERIC(12,2)),
    (9, 1, 900.00::NUMERIC(12,2))
) AS v(service_id, quantity, unit_price);
COMMIT;

-- D02. Завершение отдельного тестового заказа.
-- Обновляем именно тестовый заказ, созданный в D01; IDENTITY не предполагается заранее.
UPDATE service_center.repair_orders
SET status = 'completed',
    completed_at = CURRENT_DATE
WHERE problem_description = 'Тестовый заказ для демонстрации D01'
  AND status IN ('accepted', 'in_progress');

-- D03. Удаление отдельной тестовой записи без зависимых строк.
BEGIN;
INSERT INTO service_center.clients (full_name, phone, email)
VALUES ('Тестовый Удаляемый Клиент', '+79999999999', 'delete-me@example.test');
DELETE FROM service_center.clients
WHERE phone = '+79999999999';
COMMIT;

-- D04. Проверка ROLLBACK: после выполнения значение должно остаться прежним.
BEGIN;
UPDATE service_center.repair_orders
SET problem_description = 'Это изменение должно быть отменено'
WHERE order_id = 1;
ROLLBACK;

SELECT order_id, problem_description
FROM service_center.repair_orders
WHERE order_id = 1;
