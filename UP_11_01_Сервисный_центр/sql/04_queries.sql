-- Q01. Активные заказы за период с сортировкой по дате.
SELECT order_id, created_at, planned_end_date, status
FROM service_center.repair_orders
WHERE status IN ('accepted', 'in_progress')
  AND created_at BETWEEN DATE '2026-01-01' AND DATE '2026-12-31'
ORDER BY created_at DESC;

-- Q02. Поиск клиента по части ФИО (пример).
SELECT client_id, full_name, phone
FROM service_center.clients
WHERE full_name ILIKE '%иван%';

-- Q03. Заказы с данными клиента, устройства и ответственного сотрудника.
SELECT ro.order_id, ro.created_at, ro.status,
       c.full_name AS client_name, d.brand, d.model,
       e.full_name AS employee_name
FROM service_center.repair_orders ro
JOIN service_center.devices d ON d.device_id = ro.device_id
JOIN service_center.clients c ON c.client_id = d.client_id
JOIN service_center.employees e ON e.employee_id = ro.employee_id
ORDER BY ro.created_at DESC;

-- Q04. Все клиенты, в том числе без заказов.
SELECT c.client_id, c.full_name, COUNT(ro.order_id) AS orders_count
FROM service_center.clients c
LEFT JOIN service_center.devices d ON d.client_id = c.client_id
LEFT JOIN service_center.repair_orders ro ON ro.device_id = d.device_id
GROUP BY c.client_id, c.full_name
ORDER BY c.full_name;

-- Q05. Стоимость каждого заказа по сохранённой цене позиции.
SELECT ro.order_id,
       COALESCE(SUM(os.quantity * os.unit_price), 0)::NUMERIC(12,2) AS total_cost
FROM service_center.repair_orders ro
LEFT JOIN service_center.order_services os ON os.order_id = ro.order_id
GROUP BY ro.order_id
ORDER BY ro.order_id;

-- Q06. Сотрудники, завершившие не менее двух заказов.
SELECT e.employee_id, e.full_name, COUNT(*) AS completed_orders
FROM service_center.employees e
JOIN service_center.repair_orders ro ON ro.employee_id = e.employee_id
WHERE ro.status = 'completed'
GROUP BY e.employee_id, e.full_name
HAVING COUNT(*) >= 2
ORDER BY completed_orders DESC;

-- Q07. Заказы дороже средней стоимости заказов, имеющих позиции.
WITH order_totals AS (
    SELECT order_id, SUM(quantity * unit_price) AS total_cost
    FROM service_center.order_services
    GROUP BY order_id
)
SELECT order_id, total_cost
FROM order_totals
WHERE total_cost > (SELECT AVG(total_cost) FROM order_totals)
ORDER BY total_cost DESC;

-- Q08. Просроченные незавершённые заказы.
SELECT order_id, planned_end_date, status
FROM service_center.repair_orders
WHERE planned_end_date < CURRENT_DATE
  AND status IN ('accepted', 'in_progress')
ORDER BY planned_end_date;

-- Q09. Самые востребованные услуги.
SELECT s.service_id, s.service_name,
       SUM(os.quantity) AS requested_quantity,
       COUNT(DISTINCT os.order_id) AS orders_count
FROM service_center.services s
JOIN service_center.order_services os ON os.service_id = s.service_id
GROUP BY s.service_id, s.service_name
ORDER BY requested_quantity DESC, s.service_name
LIMIT 5;

-- Q10. Сводка за выбранный месяц: количество по статусам и стоимость завершённых заказов.
SELECT
    COUNT(*) FILTER (WHERE status = 'accepted') AS accepted_count,
    COUNT(*) FILTER (WHERE status = 'in_progress') AS in_progress_count,
    COUNT(*) FILTER (WHERE status = 'completed') AS completed_count,
    COUNT(*) FILTER (WHERE status = 'cancelled') AS cancelled_count,
    COALESCE(SUM(
      CASE WHEN ro.status = 'completed'
           THEN COALESCE(t.total_cost, 0) ELSE 0 END
    ), 0)::NUMERIC(14,2) AS completed_revenue
FROM service_center.repair_orders ro
LEFT JOIN (
    SELECT order_id, SUM(quantity * unit_price) AS total_cost
    FROM service_center.order_services
    GROUP BY order_id
) t ON t.order_id = ro.order_id
WHERE ro.created_at >= DATE '2026-02-01'
  AND ro.created_at <  DATE '2026-03-01';
