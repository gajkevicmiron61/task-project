-- Выполнять после 03_seed.sql. Добавляет ещё 9 950 заказов:
-- общее количество станет 10 000. Все ссылки ведут на существующие записи.
INSERT INTO service_center.repair_orders
(device_id, employee_id, created_at, planned_end_date, completed_at, status, problem_description)
SELECT
    ((g - 1) % 30) + 1,
    ((g - 1) % 5) + 1,
    DATE '2024-01-01' + (g % 1000),
    DATE '2024-01-01' + (g % 1000) + 7,
    CASE WHEN g % 4 = 0 THEN DATE '2024-01-01' + (g % 1000) + 5 ELSE NULL END,
    CASE WHEN g % 4 = 0 THEN 'completed'
         WHEN g % 4 = 1 THEN 'accepted'
         WHEN g % 4 = 2 THEN 'in_progress'
         ELSE 'cancelled' END,
    'Нагрузочный заказ №' || g
FROM generate_series(51, 10000) AS g;

-- Добавить позиции нагрузочным заказам (две услуги на заказ).
INSERT INTO service_center.order_services (order_id, service_id, quantity, unit_price)
SELECT ro.order_id, s.service_id, 1, s.current_price
FROM service_center.repair_orders ro
JOIN service_center.services s
  ON s.service_id IN (((ro.order_id - 1) % 10) + 1, (ro.order_id % 10) + 1)
WHERE ro.problem_description LIKE 'Нагрузочный заказ №%';

ANALYZE service_center.repair_orders;
ANALYZE service_center.order_services;