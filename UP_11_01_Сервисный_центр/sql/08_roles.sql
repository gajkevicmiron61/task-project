-- Выполнять владельцем БД/администратором в БД service_center.
-- Если имена уже заняты на учебном сервере, используйте собственный уникальный префикс.
CREATE ROLE sc_operator LOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE NOINHERIT;
CREATE ROLE sc_observer LOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE NOINHERIT;

REVOKE ALL ON DATABASE service_center FROM PUBLIC;
GRANT CONNECT ON DATABASE service_center TO sc_operator, sc_observer;

REVOKE ALL ON SCHEMA service_center FROM PUBLIC;
REVOKE ALL ON ALL TABLES IN SCHEMA service_center FROM PUBLIC;
REVOKE ALL ON ALL SEQUENCES IN SCHEMA service_center FROM PUBLIC;
GRANT USAGE ON SCHEMA service_center TO sc_operator, sc_observer;

GRANT SELECT ON ALL TABLES IN SCHEMA service_center TO sc_operator, sc_observer;

-- Оператор может вставлять и изменять только заказы и позиции заказов.
GRANT INSERT ON service_center.repair_orders TO sc_operator;
GRANT UPDATE (device_id, employee_id, planned_end_date, completed_at, status, problem_description)
ON service_center.repair_orders TO sc_operator;

GRANT INSERT ON service_center.order_services TO sc_operator;
GRANT UPDATE (order_id, service_id, quantity, unit_price)
ON service_center.order_services TO sc_operator;

-- Доступ к последовательностям, необходимый для IDENTITY.
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA service_center TO sc_operator;

-- Явно снять потенциально лишние права.
REVOKE INSERT, UPDATE, DELETE, TRUNCATE, REFERENCES, TRIGGER
ON ALL TABLES IN SCHEMA service_center FROM sc_observer;
REVOKE DELETE, TRUNCATE, REFERENCES, TRIGGER
ON ALL TABLES IN SCHEMA service_center FROM sc_operator;

-- Пароли назначить отдельно интерактивно, например в psql:
-- \password sc_operator
-- \password sc_observer
-- Не помещать пароли в этот файл, README, дамп или скриншоты.

-- Проверки выполнять отдельными подключениями:
-- sc_observer: SELECT разрешён; INSERT/UPDATE/DELETE должны завершаться отказом.
-- sc_operator: SELECT, INSERT/UPDATE заказов и позиций разрешены;
--              DELETE, DDL и изменение справочников должны завершаться отказом.
