Grigoriy Glavatskih, [13.10.2025 15:29]
CREATE TABLE warehouses (
    warehouse_id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
  manager_id integer NOT NULL,
    address TEXT,
    phone VARCHAR(20),
  CONSTRAINT phone_check CHECK (phone LIKE '+7%')
);
CREATE TABLE positions (
    position_code SERIAL PRIMARY KEY,
    position_name VARCHAR(50) UNIQUE NOT NULL,
    responsibilities TEXT
);
CREATE TABLE staff (
    warehouse_id INTEGER NOT NULL,
    inn VARCHAR(12) NOT NULL,
    position_code INTEGER NOT NULL,
    full_name VARCHAR(100) NOT NULL,
    hire_date DATE DEFAULT CURRENT_DATE,
    salary DECIMAL(10,2) DEFAULT 40000.00,
    email VARCHAR(100),
    PRIMARY KEY (warehouse_id, inn),
    FOREIGN KEY (warehouse_id) REFERENCES warehouses(warehouse_id) ON DELETE CASCADE,
    FOREIGN KEY (position_code) REFERENCES positions(position_code),
    CHECK (char_length(inn) = 12)
);
CREATE TABLE products (
    product_code SERIAL PRIMARY KEY,
    product_name VARCHAR(200) NOT NULL,
    description TEXT,
  category VARCHAR(50),
    created_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    is_active BOOLEAN DEFAULT TRUE
    
);
CREATE TABLE income_invoices (
    invoice_number SERIAL PRIMARY KEY,
    warehouse_id INTEGER NOT NULL,
    invoice_date DATE DEFAULT CURRENT_DATE,
    supplier_name VARCHAR(100) NOT NULL,
    total_amount DECIMAL(15,2) DEFAULT 0.00,
    FOREIGN KEY (warehouse_id) REFERENCES warehouses(warehouse_id)
    
);
CREATE TABLE income_invoice_items (
    invoice_number INTEGER NOT NULL,
    product_code INTEGER NOT NULL,
    nomenclature_number VARCHAR(50) NOT NULL,
    quantity INTEGER NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    batch_number VARCHAR(50),
    expiration_date DATE,
    PRIMARY KEY (invoice_number, product_code),
    FOREIGN KEY (invoice_number) REFERENCES income_invoices(invoice_number) ON DELETE CASCADE,
    FOREIGN KEY (product_code) REFERENCES products(product_code),
    CHECK (quantity > 0),
    CHECK (price >= 0)
);

CREATE TABLE outcome_invoices (
    invoice_number SERIAL PRIMARY KEY,
    warehouse_id INTEGER NOT NULL,
    invoice_date DATE DEFAULT CURRENT_DATE,
    customer_name VARCHAR(100) NOT NULL,
    total_amount DECIMAL(15,2) DEFAULT 0.00,
   
    FOREIGN KEY (warehouse_id) REFERENCES warehouses(warehouse_id)
    
);



CREATE TABLE outcome_invoice_items (
    invoice_number INTEGER NOT NULL,
    nomenclature_number VARCHAR(50) NOT NULL,
    quantity INTEGER NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    product_code INTEGER NOT NULL,
    PRIMARY KEY (invoice_number, nomenclature_number),
    FOREIGN KEY (invoice_number) REFERENCES outcome_invoices(invoice_number) ON DELETE CASCADE,
    FOREIGN KEY (product_code) REFERENCES products(product_code),
    CHECK (quantity > 0),
    CHECK (price >= 0)
);
CREATE INDEX idx_warehouses_name ON warehouses(name);
CREATE INDEX idx_products_name ON products(product_name);
CREATE INDEX idx_staff_inn ON staff(inn);
CREATE INDEX idx_staff_position ON staff(position_code);
CREATE INDEX idx_income_invoices_date ON income_invoices(invoice_date);
CREATE INDEX idx_income_invoices_warehouse ON income_invoices(warehouse_id);
CREATE INDEX idx_outcome_invoices_date ON outcome_invoices(invoice_date);
CREATE INDEX idx_outcome_invoices_warehouse ON outcome_invoices(warehouse_id);
CREATE INDEX idx_income_items_product ON income_invoice_items(product_code);
CREATE INDEX idx_outcome_items_product ON outcome_invoice_items(product_code);
CREATE INDEX idx_income_items_nomenclature ON income_invoice_items(nomenclature_number);
CREATE INDEX idx_outcome_items_nomenclature ON outcome_invoice_items(nomenclature_number);

Grigoriy Glavatskih, [13.10.2025 15:29]
CREATE OR REPLACE VIEW stock_balance AS
SELECT 
    p.product_code,
    p.product_name,
    
    COALESCE(SUM(ii.quantity), 0) as total_income,
    COALESCE(SUM(oi.quantity), 0) as total_outcome,
    COALESCE(SUM(ii.quantity), 0) - COALESCE(SUM(oi.quantity), 0) as balance
FROM products p
LEFT JOIN income_invoice_items ii ON p.product_code = ii.product_code
    
LEFT JOIN outcome_invoice_items oi ON p.product_code = oi.product_code
    
WHERE p.is_active = TRUE
GROUP BY p.product_code, p.product_name
HAVING COALESCE(SUM(ii.quantity), 0) - COALESCE(SUM(oi.quantity), 0) > 0;

INSERT INTO positions (position_name, responsibilities) VALUES
('Заведующий складом', 'Управление складом, организация работы, контроль персонала'),
('Старший кладовщик', 'Прием и отпуск товара, ведение учета, контроль младшего персонала'),
('Кладовщик', 'Прием и отпуск товара, ведение складской документации'),
('Грузчик', 'Погрузо-разгрузочные работы, размещение товара на складе'),
('Оператор ПК', 'Ведение электронной базы данных, оформление документов'),
('Бухгалтер-калькулятор', 'Расчет себестоимости, ведение финансового учета');

-- Заполнение таблицы складов (manager_id будет заполнен после staff)
INSERT INTO warehouses (name, manager_id, address, phone) VALUES
('Центральный склад №1', 1, 'г. Москва, ул. Складская, д. 15', '+7-495-123-45-67'),
('Склад №2 "Восточный"', 2, 'г. Москва, ш. Энтузиастов, д. 42', '+7-495-234-56-78'),
('Склад №3 "Западный"', 3, 'г. Москва, ул. Молодогвардейская, д. 28', '+7-495-345-67-89'),
('Филиал "Подольск"', 4, 'г. Подольск, ул. Промышленная, д. 8', '+7-496-123-45-67');

-- Заполнение таблицы персонала
INSERT INTO staff (warehouse_id, inn, position_code, full_name, salary, email) VALUES
-- Центральный склад №1
(1, '123456789012', 1, 'Иванов Иван Иванович', 85000.00, 'ivanov@warehouse.ru'),
(1, '234567890123', 2, 'Петрова Мария Сергеевна', 65000.00, 'petrova@warehouse.ru'),
(1, '345678901234', 3, 'Сидоров Алексей Владимирович', 45000.00, 'sidorov@warehouse.ru'),
(1, '456789012345', 4, 'Козлов Дмитрий Николаевич', 40000.00, NULL),
(1, '567890123456', 5, 'Николаева Ольга Петровна', 48000.00, 'nikolaeva@warehouse.ru'),

-- Склад №2 "Восточный"
(2, '678901234567', 1, 'Смирнов Петр Александрович', 82000.00, 'smirnov@warehouse.ru'),
(2, '789012345678', 3, 'Федорова Екатерина Игоревна', 47000.00, 'fedorova@warehouse.ru'),
(2, '890123456789', 4, 'Васильев Максим Олегович', 42000.00, NULL),
(2, '901234567890', 6, 'Григорьева Анна Дмитриевна', 55000.00, 'grigorieva@warehouse.ru'),

-- Склад №3 "Западный"
(3, '012345678901', 1, 'Алексеев Сергей Викторович', 80000.00, 'alekseev@warehouse.ru'),
(3, '112345678902', 2, 'Дмитриева Ирина Павловна', 62000.00, 'dmitrieva@warehouse.ru'),
(3, '212345678903', 3, 'Орлов Андрей Станиславович', 46000.00, NULL),

-- Филиал "Подольск"
(4, '312345678904', 1, 'Павлова Елена Валерьевна', 78000.00, 'pavlova@warehouse.ru'),
(4, '412345678905', 3, 'Никитин Артем Юрьевич', 44000.00, 'nikitin@warehouse.ru'),
(4, '512345678906', 4, 'Зайцев Роман Денисович', 41000.00, NULL);

Grigoriy Glavatskih, [13.10.2025 15:29]
-- Заполнение таблицы товаров
INSERT INTO products (product_name, description, category, is_active) VALUES
('Ноутбук Lenovo IdeaPad 3', '15.6", Intel Core i5, 8GB RAM, 512GB SSD', 'Электроника', TRUE),
('Мышь компьютерная Logitech M90', 'Проводная, USB, оптическая, 1000 DPI', 'Компьютерные аксессуары', TRUE),
('Клавиатура Defender Oscar', 'Мембранная, USB, черная', 'Компьютерные аксессуары', TRUE),
('Монитор Samsung LF24T350', '23.8", IPS, Full HD, HDMI/VGA', 'Электроника', TRUE),
('Сетевой кабель UTP Cat 6', 'Экранированный, 5 метров, RJ-45', 'Сетевое оборудование', TRUE),
('МФУ HP LaserJet Pro M28w', 'Лазерный, A4, Wi-Fi, печать/копирование/сканирование', 'Офисная техника', TRUE),
('Картридж HP 18A', 'Оригинальный картридж для HP LaserJet Pro', 'Расходные материалы', TRUE),
('Бумага офисная SvetoCopy', 'А4, 500 листов, плотность 80 г/м²', 'Канцелярия', TRUE),
('Стул офисный Buro BU-45', 'Эргономичный, сетчатая спинка, регулируемая высота', 'Мебель', TRUE),
('Шкаф архивный металлический', '4 полки, габариты 900x400x1800 мм', 'Мебель', TRUE),
('Калькулятор Citizen SDC-888S', '12 разрядов, солнечная батарея, двойное питание', 'Канцелярия', TRUE),
('Настольная лампа Uniel TLD-459', 'LED, 10 Вт, регулировка яркости, белый', 'Освещение', FALSE);

-- Заполнение таблицы приходных накладных
INSERT INTO income_invoices (warehouse_id, invoice_date, supplier_name, total_amount) VALUES
(1, '2024-01-15', 'ООО "ТехноПоставка"', 0),
(1, '2024-01-18', 'ООО "ОфисМаркет"', 0),
(2, '2024-01-20', 'ИП Сидоров А.В.', 0),
(3, '2024-01-22', 'ООО "Компьютерная техника"', 0),
(1, '2024-01-25', 'ООО "КанцТорг"', 0);

-- Заполнение таблицы товаров в приходных накладных
INSERT INTO income_invoice_items (invoice_number, product_code, nomenclature_number, quantity, price, batch_number, expiration_date) VALUES
-- Накладная 1
(1, 1, 'NOM-LEN-001', 5, 45000.00, 'BATCH-2024-001', NULL),
(1, 2, 'NOM-LOG-002', 20, 1200.00, 'BATCH-2024-001', NULL),
(1, 3, 'NOM-DEF-003', 15, 2500.00, 'BATCH-2024-001', NULL),

-- Накладная 2
(2, 4, 'NOM-SAM-004', 8, 18000.00, 'BATCH-2024-002', NULL),
(2, 5, 'NOM-UTP-005', 50, 800.00, 'BATCH-2024-002', NULL),

-- Накладная 3
(3, 6, 'NOM-HP-006', 3, 22000.00, 'BATCH-2024-003', NULL),
(3, 7, 'NOM-HP-007', 10, 4500.00, 'BATCH-2024-003', '2026-12-31'),

-- Накладная 4
(4, 8, 'NOM-SV-008', 100, 350.00, 'BATCH-2024-004', NULL),
(4, 9, 'NOM-BU-009', 6, 12000.00, 'BATCH-2024-004', NULL),

-- Накладная 5
(5, 10, 'NOM-SH-010', 2, 28000.00, 'BATCH-2024-005', NULL),
(5, 11, 'NOM-CIT-011', 25, 1500.00, 'BATCH-2024-005', NULL);

-- Заполнение таблицы расходных накладных
INSERT INTO outcome_invoices (warehouse_id, invoice_date, customer_name, total_amount) VALUES
(1, '2024-01-16', 'ООО "БизнесКонсалт"', 0),
(1, '2024-01-19', 'ИП Козлова Т.М.', 0),
(2, '2024-01-21', 'ООО "СтартАп Проект"', 0),
(3, '2024-01-23', 'ГБУ "Школа №1254"', 0),
(1, '2024-01-26', 'ООО "АльфаБанк"', 0);

-- Заполнение таблицы товаров в расходных накладных
INSERT INTO outcome_invoice_items (invoice_number, nomenclature_number, quantity, price, product_code) VALUES
-- Накладная 1
(1, 'NOM-LEN-001-OUT', 2, 52000.00, 1),
(1, 'NOM-LOG-002-OUT', 5, 1800.00, 2),

-- Накладная 2
(2, 'NOM-DEF-003-OUT', 3, 3200.00, 3),
(2, 'NOM-SAM-004-OUT', 2, 22000.00, 4),

-- Накладная 3
(3, 'NOM-HP-006-OUT', 1, 26000.00, 6),
(3, 'NOM-HP-007-OUT', 2, 5500.00, 7),

-- Накладная 4
(4, 'NOM-SV-008-OUT', 50, 500.00, 8),
(4, 'NOM-CIT-011-OUT', 10, 2000.00, 11),

-- Накладная 5
(5, 'NOM-BU-009-OUT', 2, 15000.00, 9),
(5, 'NOM-UTP-005-OUT', 15, 1200.00, 5);

CREATE OR REPLACE VIEW stock_balance AS
SELECT 
    p.product_code,
    p.product_name,
    SUM(ii.quantity) as приход,
    SUM(oi.quantity) as расход,
    SUM(ii.quantity) - COALESCE(SUM(oi.quantity), 0) as остаток
FROM products p
left JOIN income_invoice_items ii ON p.product_code = ii.product_code
left JOIN outcome_invoice_items oi ON p.product_code = oi.product_code
GROUP BY p.product_code, p.product_name
ORDER BY p.product_code;

Grigoriy Glavatskih, [13.10.2025 15:29]
CREATE OR REPLACE FUNCTION update_outcome_invoice_total()
RETURNS TRIGGER AS $$
BEGIN
    -- Обновляем общую сумму накладной после изменений в позициях
    UPDATE outcome_invoices 
    SET total_amount = (
        SELECT COALESCE(SUM(quantity * price), 0)
        FROM outcome_invoice_items 
        WHERE invoice_number = COALESCE(NEW.invoice_number, OLD.invoice_number)
    )
    WHERE invoice_number = COALESCE(NEW.invoice_number, OLD.invoice_number);
    
    RETURN COALESCE(NEW, OLD);
END;
$$ LANGUAGE plpgsql;


CREATE TRIGGER trigger_outcome_items_insert
AFTER INSERT ON outcome_invoice_items
FOR EACH ROW EXECUTE FUNCTION update_outcome_invoice_total();

CREATE TRIGGER trigger_outcome_items_update
AFTER UPDATE ON outcome_invoice_items
FOR EACH ROW EXECUTE FUNCTION update_outcome_invoice_total();

CREATE TRIGGER trigger_outcome_items_delete
AFTER DELETE ON outcome_invoice_items
FOR EACH ROW EXECUTE FUNCTION update_outcome_invoice_total();

CREATE OR REPLACE FUNCTION update_income_invoice_total()
RETURNS TRIGGER AS $$
BEGIN
    -- Обновляем общую сумму накладной после изменений в позициях
    UPDATE income_invoices 
    SET total_amount = (
        SELECT COALESCE(SUM(quantity * price), 0)
        FROM income_invoice_items 
        WHERE invoice_number = COALESCE(NEW.invoice_number, OLD.invoice_number)
    )
    WHERE invoice_number = COALESCE(NEW.invoice_number, OLD.invoice_number);
    
    RETURN COALESCE(NEW, OLD);
END;
$$ LANGUAGE plpgsql;

-- Триггеры для приходных накладных
CREATE TRIGGER trigger_income_items_insert
AFTER INSERT ON income_invoice_items
FOR EACH ROW EXECUTE FUNCTION update_income_invoice_total();

CREATE TRIGGER trigger_income_items_update
AFTER UPDATE ON income_invoice_items
FOR EACH ROW EXECUTE FUNCTION update_income_invoice_total();

CREATE TRIGGER trigger_income_items_delete
AFTER DELETE ON income_invoice_items
FOR EACH ROW EXECUTE FUNCTION update_income_invoice_total();

INSERT INTO income_invoice_items (invoice_number, product_code, nomenclature_number, quantity, price, batch_number, expiration_date) VALUES
(1, 4, 'NOM-LEN-001', 5, 49000.00, 'BATCH-2024-001', NULL);

CREATE OR REPLACE VIEW major_suppliers AS
SELECT 
    supplier_name,
    COUNT(invoice_number) as invoice_count,
    SUM(total_amount) as total_supplied_amount,
    AVG(total_amount) as average_invoice_amount
FROM income_invoices
GROUP BY supplier_name
HAVING 
    SUM(total_amount) > 100000
ORDER BY total_supplied_amount DESC;
