# Словарь данных — сервисный центр

Все таблицы находятся в схеме `service_center`.

| Таблица | Поле | Тип | Обязательность / ограничения | Назначение |
|---|---|---|---|---|
| clients | client_id | BIGINT IDENTITY | PK | Идентификатор клиента |
| clients | full_name | VARCHAR(150) | NOT NULL, CHECK | ФИО |
| clients | phone | VARCHAR(20) | NOT NULL, UNIQUE | Телефон |
| clients | email | VARCHAR(150) | UNIQUE, NULL | Электронная почта |
| clients | created_at | DATE | NOT NULL, DEFAULT CURRENT_DATE | Дата регистрации |
| devices | device_id | BIGINT IDENTITY | PK | Идентификатор устройства |
| devices | client_id | BIGINT | NOT NULL, FK clients | Владелец |
| devices | device_type | VARCHAR(60) | NOT NULL, CHECK | Тип техники |
| devices | brand | VARCHAR(80) | NOT NULL | Производитель |
| devices | model | VARCHAR(100) | NOT NULL | Модель |
| devices | serial_number | VARCHAR(100) | UNIQUE, NULL | Серийный номер |
| devices | received_notes | TEXT | NULL | Примечания |
| employees | employee_id | BIGINT IDENTITY | PK | Идентификатор сотрудника |
| employees | full_name | VARCHAR(150) | NOT NULL | ФИО |
| employees | position | VARCHAR(100) | NOT NULL | Должность |
| employees | phone | VARCHAR(20) | NOT NULL, UNIQUE | Телефон |
| employees | hired_at | DATE | NOT NULL, DEFAULT CURRENT_DATE | Дата приёма |
| services | service_id | BIGINT IDENTITY | PK | Идентификатор услуги |
| services | service_name | VARCHAR(150) | NOT NULL, UNIQUE | Название |
| services | description | TEXT | NULL | Описание |
| services | current_price | NUMERIC(12,2) | NOT NULL, CHECK >= 0 | Текущая цена |
| repair_orders | order_id | BIGINT IDENTITY | PK | Идентификатор заказа |
| repair_orders | device_id | BIGINT | NOT NULL, FK devices | Устройство |
| repair_orders | employee_id | BIGINT | NOT NULL, FK employees | Ответственный |
| repair_orders | created_at | DATE | NOT NULL, DEFAULT CURRENT_DATE | Дата приёма |
| repair_orders | planned_end_date | DATE | NULL, CHECK >= created_at | Плановое завершение |
| repair_orders | completed_at | DATE | NULL, CHECK >= created_at | Фактическое завершение |
| repair_orders | status | VARCHAR(20) | NOT NULL, DEFAULT, CHECK | Статус |
| repair_orders | problem_description | TEXT | NOT NULL | Описание проблемы |
| order_services | order_service_id | BIGINT IDENTITY | PK | Идентификатор позиции |
| order_services | order_id | BIGINT | NOT NULL, FK repair_orders | Заказ |
| order_services | service_id | BIGINT | NOT NULL, FK services | Услуга |
| order_services | quantity | INTEGER | NOT NULL, DEFAULT 1, CHECK > 0 | Количество |
| order_services | unit_price | NUMERIC(12,2) | NOT NULL, CHECK >= 0 | Цена на момент заказа |

## Связи
- `clients` 1:M `devices`.
- `devices` 1:M `repair_orders`.
- `employees` 1:M `repair_orders`.
- `repair_orders` 1:M `order_services`.
- `services` 1:M `order_services`.
- Связь `repair_orders` M:N `services` реализована через `order_services`.

## Нормализация
Сущности клиентов, устройств, сотрудников, услуг и заказов разделены по назначению. Состав заказа вынесен в отдельную таблицу-связку. Цена услуги на момент оформления хранится в `order_services.unit_price`, поэтому изменение текущей цены в справочнике услуг не меняет историческую стоимость заказа.
