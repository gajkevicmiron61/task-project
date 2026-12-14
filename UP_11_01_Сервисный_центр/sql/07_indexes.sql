-- Перед созданием индексов сначала выполните ANALYZE и сохраните планы двух запросов.
-- Пример запросов для сравнения:
-- EXPLAIN (ANALYZE, BUFFERS)
-- SELECT order_id, created_at, status
-- FROM service_center.repair_orders
-- WHERE device_id = 7 ORDER BY created_at DESC;
--
-- EXPLAIN (ANALYZE, BUFFERS)
-- SELECT order_id, created_at
-- FROM service_center.repair_orders
-- WHERE status = 'in_progress'
--   AND created_at >= DATE '2025-01-01'
-- ORDER BY created_at;

CREATE INDEX idx_repair_orders_device_id
    ON service_center.repair_orders(device_id);

CREATE INDEX idx_repair_orders_created_at
    ON service_center.repair_orders(created_at);

CREATE INDEX idx_repair_orders_status_created_at
    ON service_center.repair_orders(status, created_at);

ANALYZE service_center.repair_orders;
ANALYZE service_center.order_services;

-- После создания индексов повторить те же два EXPLAIN (ANALYZE, BUFFERS).
