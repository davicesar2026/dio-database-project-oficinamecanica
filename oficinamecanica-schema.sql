-- =============================================================
-- BANCO DE DADOS: OFICINA_MECANICA
-- =============================================================

CREATE DATABASE IF NOT EXISTS oficina_mecanica;

USE oficina_mecanica;

-- =============================================================
-- TABELA: CLIENTS (CLIENTES) — suporta PF (cpf) e PJ (cnpj)
-- =============================================================

CREATE TABLE clients (
    id_client INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(150) NOT NULL,
    cpf CHAR(11) UNIQUE CHECK (cpf REGEXP '^[0-9]{11}$'),
    cnpj CHAR(14) UNIQUE CHECK (cnpj REGEXP '^[0-9]{14}$'),
    email VARCHAR(100) NOT NULL UNIQUE CHECK (email LIKE '%@%'),
    phone VARCHAR(20),
    address VARCHAR(150) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT chk_client_doc
        CHECK (
            (cpf IS NOT NULL AND cnpj IS NULL) OR
            (cnpj IS NOT NULL AND cpf IS NULL)
        )
);

-- =============================================================
-- TABELA: VEHICLES (VEÍCULOS)
-- =============================================================

CREATE TABLE vehicles (
    id_vehicle INT AUTO_INCREMENT PRIMARY KEY,
    id_client INT NOT NULL,
    plate CHAR(7) NOT NULL UNIQUE,
    brand VARCHAR(50) NOT NULL,
    model VARCHAR(80) NOT NULL,
    manufacture_year YEAR NOT NULL,
    color VARCHAR(30),
    fuel_type ENUM('Gasolina', 'Etanol', 'Diesel', 'Flex', 'Elétrico', 'GNV') NOT NULL,
    mileage INT DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_vehicle_client
        FOREIGN KEY (id_client)
        REFERENCES clients(id_client)
        ON DELETE CASCADE,

    CONSTRAINT chk_mileage CHECK (mileage >= 0)
);

-- =============================================================
-- TABELA: MECHANICS (MECÂNICOS)
-- =============================================================

CREATE TABLE mechanics (
    id_mechanic INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(150) NOT NULL,
    cpf CHAR(11) NOT NULL UNIQUE CHECK (cpf REGEXP '^[0-9]{11}$'),
    specialty ENUM('Motor', 'Elétrica', 'Suspensão', 'Funilaria', 'Ar Condicionado', 'Geral') NOT NULL DEFAULT 'Geral',
    hire_date DATE NOT NULL,
    hourly_rate DECIMAL(8,2) NOT NULL CHECK (hourly_rate > 0),
    active TINYINT(1) DEFAULT 1
);

-- =============================================================
-- TABELA: SERVICES (TIPOS DE SERVIÇO)
-- =============================================================

CREATE TABLE services (
    id_service INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    description VARCHAR(255),
    category ENUM('Manutenção Preventiva', 'Manutenção Corretiva', 'Revisão', 'Funilaria', 'Elétrica') NOT NULL,
    estimated_hours DECIMAL(4,2) NOT NULL CHECK (estimated_hours > 0),
    base_price DECIMAL(10,2) NOT NULL CHECK (base_price >= 0)
);

-- =============================================================
-- TABELA: PARTS (PEÇAS)
-- =============================================================

CREATE TABLE parts (
    id_part INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    part_number VARCHAR(50) UNIQUE,
    brand VARCHAR(50),
    category ENUM('Motor', 'Freio', 'Suspensão', 'Elétrica', 'Filtros', 'Fluidos', 'Outros') NOT NULL,
    unit_price DECIMAL(10,2) NOT NULL CHECK (unit_price >= 0),
    stock_qty INT NOT NULL DEFAULT 0 CHECK (stock_qty >= 0),
    min_stock INT NOT NULL DEFAULT 5
);

-- =============================================================
-- TABELA: SUPPLIERS (FORNECEDORES DE PEÇAS)
-- =============================================================

CREATE TABLE suppliers (
    id_supplier INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    cnpj CHAR(14) NOT NULL UNIQUE CHECK (cnpj REGEXP '^[0-9]{14}$'),
    contact_name VARCHAR(100),
    phone VARCHAR(20),
    email VARCHAR(100),
    address VARCHAR(150)
);

-- =============================================================
-- TABELA: PART_SUPPLIER (PEÇA-FORNECEDOR)
-- =============================================================

CREATE TABLE part_supplier (
    id_part INT,
    id_supplier INT,
    supply_price DECIMAL(10,2) NOT NULL CHECK (supply_price >= 0),
    lead_time_days INT DEFAULT 1,

    PRIMARY KEY (id_part, id_supplier),

    CONSTRAINT fk_ps_part
        FOREIGN KEY (id_part)
        REFERENCES parts(id_part)
        ON DELETE CASCADE,

    CONSTRAINT fk_ps_supplier
        FOREIGN KEY (id_supplier)
        REFERENCES suppliers(id_supplier)
        ON DELETE CASCADE
);

-- =============================================================
-- TABELA: WORK_ORDERS (ORDENS DE SERVIÇO)
-- =============================================================

CREATE TABLE work_orders (
    id_order INT AUTO_INCREMENT PRIMARY KEY,
    id_vehicle INT NOT NULL,
    status ENUM('Aberta', 'Em Andamento', 'Aguardando Peças', 'Concluída', 'Cancelada', 'Entregue') NOT NULL DEFAULT 'Aberta',
    mileage_at_entry INT NOT NULL CHECK (mileage_at_entry >= 0),
    notes TEXT,
    opened_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    estimated_completion DATE,
    completed_at TIMESTAMP NULL,
    total_parts DECIMAL(10,2) DEFAULT 0,
    total_labor DECIMAL(10,2) DEFAULT 0,
    discount DECIMAL(10,2) DEFAULT 0,

    CONSTRAINT fk_wo_vehicle
        FOREIGN KEY (id_vehicle)
        REFERENCES vehicles(id_vehicle)
        ON DELETE RESTRICT
);

-- =============================================================
-- TABELA: WORK_ORDER_SERVICES (SERVIÇOS DA OS)
-- =============================================================

CREATE TABLE work_order_services (
    id_order INT,
    id_service INT,
    id_mechanic INT NOT NULL,
    hours_worked DECIMAL(5,2) NOT NULL CHECK (hours_worked > 0),
    charged_price DECIMAL(10,2) NOT NULL CHECK (charged_price >= 0),
    status ENUM('Pendente', 'Em Execução', 'Concluído') NOT NULL DEFAULT 'Pendente',

    PRIMARY KEY (id_order, id_service),

    CONSTRAINT fk_wos_order
        FOREIGN KEY (id_order)
        REFERENCES work_orders(id_order)
        ON DELETE CASCADE,

    CONSTRAINT fk_wos_service
        FOREIGN KEY (id_service)
        REFERENCES services(id_service)
        ON DELETE RESTRICT,

    CONSTRAINT fk_wos_mechanic
        FOREIGN KEY (id_mechanic)
        REFERENCES mechanics(id_mechanic)
        ON DELETE RESTRICT
);

-- =============================================================
-- TABELA: WORK_ORDER_PARTS (PEÇAS UTILIZADAS NA OS)
-- =============================================================

CREATE TABLE work_order_parts (
    id_order INT,
    id_part INT,
    quantity INT NOT NULL DEFAULT 1 CHECK (quantity > 0),
    unit_price DECIMAL(10,2) NOT NULL CHECK (unit_price >= 0),

    PRIMARY KEY (id_order, id_part),

    CONSTRAINT fk_wop_order
        FOREIGN KEY (id_order)
        REFERENCES work_orders(id_order)
        ON DELETE CASCADE,

    CONSTRAINT fk_wop_part
        FOREIGN KEY (id_part)
        REFERENCES parts(id_part)
        ON DELETE RESTRICT
);

-- =============================================================
-- TABELA: PAYMENTS (PAGAMENTOS)
-- =============================================================

CREATE TABLE payments (
    id_payment INT AUTO_INCREMENT PRIMARY KEY,
    id_order INT NOT NULL,
    payment_type ENUM('Pix', 'Boleto', 'Cartão Crédito', 'Cartão Débito', 'Dinheiro') NOT NULL,
    amount DECIMAL(10,2) NOT NULL CHECK (amount > 0),
    status ENUM('Pendente', 'Aprovado', 'Recusado', 'Estornado') DEFAULT 'Pendente',
    paid_at TIMESTAMP NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_pay_order
        FOREIGN KEY (id_order)
        REFERENCES work_orders(id_order)
        ON DELETE CASCADE
);

-- =============================================================
-- ÍNDICES PARA MELHOR PERFORMANCE
-- =============================================================

CREATE INDEX idx_vehicles_client ON vehicles(id_client);
CREATE INDEX idx_work_orders_vehicle ON work_orders(id_vehicle);
CREATE INDEX idx_work_orders_status ON work_orders(status);
CREATE INDEX idx_wos_mechanic ON work_order_services(id_mechanic);
CREATE INDEX idx_wop_part ON work_order_parts(id_part);
CREATE INDEX idx_payments_order ON payments(id_order);
CREATE INDEX idx_part_supplier_supplier ON part_supplier(id_supplier);

-- =============================================================
-- INSERÇÃO DE DADOS
-- =============================================================

-- CLIENTES (PF e PJ)
INSERT INTO clients (full_name, cpf, cnpj, email, phone, address)
VALUES
    ('Carlos Eduardo Lima', '11122233344', NULL, 'carlos@gmail.com', '81999990001', 'Rua das Flores, 10, Recife'),
    ('Ana Paula Souza', '22233344455', NULL, 'ana@gmail.com', '81999990002', 'Av. Boa Viagem, 200, Recife'),
    ('Marcos Vinícius Costa', '33344455566', NULL, 'marcos@gmail.com', '81999990003', 'Rua do Sol, 30, Caruaru'),
    ('Juliana Ferreira', '44455566677', NULL, 'juliana@gmail.com', '81999990004', 'Rua Nova, 45, Olinda'),
    ('Roberto Alves', '55566677788', NULL, 'roberto@gmail.com', '81999990005', 'Av. Norte, 100, Recife'),
    ('Fernanda Castro', '66677788899', NULL, 'fernanda@gmail.com', '81999990006', 'Rua Sul, 88, Paulista'),
    ('Diego Mendonça', '77788899900', NULL, 'diego@gmail.com', '81999990007', 'Rua Leste, 55, Caruaru'),
    ('Patrícia Nobre', '88899900011', NULL, 'patricia@gmail.com', '81999990008', 'Av. Oeste, 77, Recife'),
    ('Frotista Nordeste Ltda', NULL, '12345678000101', 'frota@nordeste.com', '8133330001', 'Av. Industrial, 500, Recife'),
    ('Transportes Capibaribe S.A.', NULL, '23456789000102', 'contato@capibaribe.com', '8133330002', 'Av. Agamenon, 300, Recife'),
    ('Locadora Viva Car ME', NULL, '34567890000103', 'locadora@vivacar.com', '8133330003', 'Rua do Porto, 20, Recife');

-- VEÍCULOS
INSERT INTO vehicles (id_client, plate, brand, model, manufacture_year, color, fuel_type, mileage)
VALUES
    (1, 'ABC1D23', 'Volkswagen', 'Gol', 2018, 'Branco', 'Flex', 75000),
    (2, 'DEF2E34', 'Chevrolet', 'Onix', 2020, 'Prata', 'Flex', 42000),
    (3, 'GHI3F45', 'Fiat', 'Strada', 2019, 'Vermelho', 'Flex', 88000),
    (4, 'JKL4G56', 'Toyota', 'Corolla', 2021, 'Preto', 'Flex', 30000),
    (5, 'MNO5H67', 'Ford', 'Ka', 2017, 'Azul', 'Flex', 95000),
    (6, 'PQR6I78', 'Hyundai', 'HB20', 2022, 'Cinza', 'Flex', 18000),
    (7, 'STU7J89', 'Renault', 'Kwid', 2020, 'Laranja', 'Flex', 55000),
    (8, 'VWX8K90', 'Honda', 'Civic', 2016, 'Branco', 'Flex', 120000),
    (9, 'YZA9L01', 'Mercedes-Benz', 'Sprinter', 2019, 'Branco', 'Diesel', 210000),
    (9, 'BCD0M12', 'Volkswagen', 'Delivery', 2020, 'Branco', 'Diesel', 180000),
    (10, 'EFG1N23', 'Ford', 'Transit', 2018, 'Branco', 'Diesel', 250000),
    (10, 'HIJ2O34', 'Iveco', 'Daily', 2021, 'Branco', 'Diesel', 90000),
    (11, 'KLM3P45', 'Volkswagen', 'Polo', 2022, 'Vermelho', 'Flex', 22000),
    (11, 'NOP4Q56', 'Chevrolet', 'Tracker', 2021, 'Cinza', 'Flex', 35000),
    (1, 'QRS5R67', 'Jeep', 'Renegade', 2023, 'Verde', 'Flex', 12000);

-- MECÂNICOS
INSERT INTO mechanics (full_name, cpf, specialty, hire_date, hourly_rate, active)
VALUES
    ('José Rodrigues', '10011022233', 'Motor', '2018-03-10', 85.00, 1),
    ('Antônio Ferreira', '20022033344', 'Elétrica', '2019-07-15', 75.00, 1),
    ('Paulo Henrique Silva', '30033044455', 'Suspensão', '2020-01-20', 70.00, 1),
    ('Sandro Melo', '40044055566', 'Funilaria', '2017-06-05', 90.00, 1),
    ('Lucas Pereira', '50055066677', 'Ar Condicionado', '2021-09-12', 80.00, 1),
    ('Cláudio Santos', '60066077788', 'Geral', '2016-11-30', 65.00, 1),
    ('Raul Correia', '70077088899', 'Motor', '2022-04-01', 88.00, 1),
    ('Marcelo Braga', '80088099900', 'Elétrica', '2015-08-22', 72.00, 0);

-- SERVIÇOS
INSERT INTO services (name, description, category, estimated_hours, base_price)
VALUES
    ('Troca de Óleo e Filtro', 'Substituição de óleo do motor e filtro', 'Manutenção Preventiva', 0.75, 80.00),
    ('Revisão de Freios', 'Verificação e ajuste do sistema de freios', 'Manutenção Preventiva', 2.00, 180.00),
    ('Alinhamento e Balanceamento', 'Alinhamento das rodas e balanceamento dos pneus', 'Manutenção Preventiva', 1.50, 120.00),
    ('Troca de Correia Dentada', 'Substituição da correia dentada e tensor', 'Manutenção Corretiva', 3.00, 350.00),
    ('Diagnóstico Eletrônico', 'Leitura de falhas e diagnóstico via scanner', 'Revisão', 1.00, 100.00),
    ('Revisão Geral 10.000 km', 'Revisão completa a cada 10 mil km', 'Revisão', 4.00, 420.00),
    ('Reparo de Suspensão', 'Substituição de amortecedores e buchas', 'Manutenção Corretiva', 3.50, 400.00),
    ('Conserto de Ar Condicionado', 'Recarga e reparo do sistema de AC', 'Manutenção Corretiva', 2.50, 280.00),
    ('Funilaria e Pintura', 'Reparo de lataria e repintura de peças', 'Funilaria', 8.00, 1200.00),
    ('Instalação de Som e Acessórios', 'Instalação de multimídia e acessórios elétricos', 'Elétrica', 2.00, 200.00),
    ('Troca de Embreagem', 'Substituição do conjunto de embreagem', 'Manutenção Corretiva', 5.00, 650.00),
    ('Higienização do Ar Condicionado', 'Limpeza e higienização do sistema de AC', 'Manutenção Preventiva', 1.00, 120.00);

-- PEÇAS
INSERT INTO parts (name, part_number, brand, category, unit_price, stock_qty, min_stock)
VALUES
    ('Óleo Motor 5W30 1L', 'OL-5W30-1L', 'Mobil', 'Fluidos', 32.00, 80, 20),
    ('Filtro de Óleo', 'FO-UNIV-01', 'Mann', 'Filtros', 25.00, 60, 15),
    ('Filtro de Ar', 'FA-UNIV-02', 'Fram', 'Filtros', 38.00, 45, 10),
    ('Pastilha de Freio Dianteira', 'PFD-VW-01', 'Bosch', 'Freio', 95.00, 30, 8),
    ('Pastilha de Freio Traseira', 'PFT-VW-01', 'Bosch', 'Freio', 85.00, 25, 8),
    ('Disco de Freio Dianteiro', 'DFD-VW-01', 'Brembo', 'Freio', 220.00, 12, 4),
    ('Correia Dentada Kit', 'CD-KIT-UNIV', 'Gates', 'Motor', 280.00, 15, 5),
    ('Amortecedor Dianteiro', 'AD-UNIV-01', 'Monroe', 'Suspensão', 320.00, 10, 4),
    ('Amortecedor Traseiro', 'AT-UNIV-01', 'Monroe', 'Suspensão', 280.00, 8, 4),
    ('Vela de Ignição', 'VI-NGK-01', 'NGK', 'Motor', 28.00, 50, 12),
    ('Bateria 60Ah', 'BAT-60AH', 'Moura', 'Elétrica', 450.00, 8, 3),
    ('Fluido de Freio DOT4', 'FF-DOT4-500', 'Bosch', 'Fluidos', 22.00, 35, 10),
    ('Gás Refrigerante R134a', 'GR-R134A', 'Chemours', 'Fluidos', 85.00, 20, 5),
    ('Kit Embreagem Completo', 'EC-KIT-UNIV', 'LUK', 'Motor', 780.00, 6, 2),
    ('Bucha de Bandeja', 'BB-UNIV-01', 'Cofap', 'Suspensão', 45.00, 20, 6);

-- FORNECEDORES
INSERT INTO suppliers (name, cnpj, contact_name, phone, email, address)
VALUES
    ('AutoPeças Nordeste Ltda', '11100011100101', 'Paulo Melo', '8133220001', 'paulo@autopecasnordeste.com', 'Av. Mascarenhas, 200, Recife'),
    ('Distribuidora Motor Norte S.A.', '22200022200102', 'Sandra Lima', '9133220002', 'sandra@motornorte.com', 'Rua Comercial, 100, Fortaleza'),
    ('Bosch Distribuidora', '33300033300103', 'Carlos Bosch', '1133220003', 'vendas@bosch-dist.com', 'Av. Paulista, 1000, SP'),
    ('Gates Brasil', '44400044400104', 'Marina Gates', '1133220004', 'marina@gates-br.com', 'Rua Industrial, 50, SP'),
    ('Monroe Shock', '55500055500105', 'Roberto Monroe', '1133220005', 'roberto@monroe.com', 'Av. Faria Lima, 300, SP');

-- PEÇA-FORNECEDOR
INSERT INTO part_supplier (id_part, id_supplier, supply_price, lead_time_days)
VALUES
    (1, 1, 22.00, 1),
    (2, 1, 15.00, 1),
    (3, 1, 25.00, 1),
    (4, 3, 62.00, 2),
    (5, 3, 55.00, 2),
    (6, 3, 140.00, 3),
    (7, 4, 190.00, 3),
    (8, 5, 210.00, 4),
    (9, 5, 185.00, 4),
    (10, 2, 18.00, 2),
    (11, 1, 310.00, 1),
    (12, 3, 14.00, 2),
    (13, 2, 55.00, 3),
    (14, 2, 520.00, 5),
    (15, 1, 28.00, 2);

-- ORDENS DE SERVIÇO
INSERT INTO work_orders (id_vehicle, status, mileage_at_entry, notes, estimated_completion, completed_at, total_parts, total_labor, discount)
VALUES
    (1, 'Entregue',  75000, 'Revisão de rotina', '2026-01-05', '2026-01-05 17:00:00', 191.00, 180.00, 0),
    (2, 'Entregue',  42000, 'Freios com ruído', '2026-01-08', '2026-01-08 16:00:00', 620.00, 280.00, 50.00),
    (3, 'Entregue',  88000, 'Preventiva completa', '2026-01-12', '2026-01-12 15:30:00', 265.00, 420.00, 0),
    (4, 'Entregue',  30000, 'Barulho na suspensão', '2026-01-15', '2026-01-14 14:00:00', 820.00, 520.00, 100.00),
    (5, 'Entregue',  95000, 'Luz de check engine', '2026-01-18', '2026-01-17 12:00:00', 280.00, 450.00, 0),
    (6, 'Entregue',  18000, 'Revisão 20.000 km', '2026-01-22', '2026-01-22 11:00:00', 153.00, 500.00, 0),
    (7, 'Concluída', 55000, 'AC não resfria', '2026-02-02', '2026-02-01 16:00:00', 85.00, 280.00, 0),
    (8, 'Entregue',  120000, 'Embreagem patinando', '2026-02-05', '2026-02-05 14:00:00', 780.00, 650.00, 80.00),
    (9, 'Entregue',  210000, 'Manutenção frota', '2026-02-08', '2026-02-08 10:00:00', 496.00, 600.00, 200.00),
    (10, 'Entregue', 180000, 'Revisão preventiva', '2026-02-10', '2026-02-09 17:00:00', 153.00, 500.00, 0),
    (11, 'Em Andamento', 250000, 'Reparo motor', '2026-03-28', NULL, 504.00, 450.00, 0),
    (12, 'Aguardando Peças', 90000, 'Correia dentada', '2026-03-30', NULL, 280.00, 350.00, 0),
    (13, 'Aberta',  22000, 'Revisão 20.000 km', '2026-03-26', NULL, 0, 420.00, 0),
    (14, 'Em Andamento', 35000, 'Troca de pneus e alinhamento', '2026-03-25', NULL, 0, 120.00, 0),
    (15, 'Aberta',  12000, 'Revisão inicial', '2026-03-27', NULL, 0, 80.00, 0);

-- SERVIÇOS DAS ORDENS
INSERT INTO work_order_services (id_order, id_service, id_mechanic, hours_worked, charged_price, status)
VALUES
    (1, 1, 6, 0.75, 80.00, 'Concluído'),
    (1, 5, 2, 1.00, 100.00, 'Concluído'),
    (2, 2, 3, 2.00, 180.00, 'Concluído'),
    (2, 5, 2, 1.00, 100.00, 'Concluído'),
    (3, 6, 6, 4.00, 420.00, 'Concluído'),
    (4, 7, 3, 3.50, 400.00, 'Concluído'),
    (4, 3, 3, 1.50, 120.00, 'Concluído'),
    (5, 5, 2, 1.00, 100.00, 'Concluído'),
    (5, 4, 1, 3.00, 350.00, 'Concluído'),
    (6, 1, 6, 0.75, 80.00, 'Concluído'),
    (6, 6, 6, 4.00, 420.00, 'Concluído'),
    (7, 8, 5, 2.50, 280.00, 'Concluído'),
    (8, 11, 1, 5.00, 650.00, 'Concluído'),
    (9, 6, 6, 4.00, 420.00, 'Concluído'),
    (9, 2, 3, 2.00, 180.00, 'Concluído'),
    (10, 1, 6, 0.75, 80.00, 'Concluído'),
    (10, 6, 6, 4.00, 420.00, 'Concluído'),
    (11, 4, 1, 3.00, 350.00, 'Em Execução'),
    (11, 5, 2, 1.00, 100.00, 'Concluído'),
    (12, 4, 7, 3.00, 350.00, 'Pendente'),
    (13, 6, 6, 4.00, 420.00, 'Pendente'),
    (14, 3, 3, 1.50, 120.00, 'Em Execução'),
    (15, 1, 6, 0.75, 80.00, 'Pendente');

-- PEÇAS UTILIZADAS NAS ORDENS
INSERT INTO work_order_parts (id_order, id_part, quantity, unit_price)
VALUES
    (1, 1, 4, 32.00),  -- 4L óleo
    (1, 2, 1, 25.00),  -- filtro óleo
    (1, 3, 1, 38.00),  -- filtro ar
    (2, 4, 1, 95.00),  -- pastilha dianteira
    (2, 5, 1, 85.00),  -- pastilha traseira
    (2, 6, 2, 220.00), -- discos dianteiros
    (3, 1, 4, 32.00),
    (3, 2, 1, 25.00),
    (3, 10, 4, 28.00), -- velas
    (4, 8, 2, 320.00), -- amortecedores dianteiros
    (4, 15, 4, 45.00), -- buchas
    (5, 7, 1, 280.00), -- correia dentada
    (6, 1, 4, 32.00),
    (6, 2, 1, 25.00),
    (7, 13, 1, 85.00), -- gás AC
    (8, 14, 1, 780.00),-- kit embreagem
    (9, 1, 8, 32.00),  -- óleo (2 veículos)
    (9, 2, 2, 25.00),
    (9, 4, 2, 95.00),
    (10, 1, 4, 32.00),
    (10, 2, 1, 25.00),
    (11, 7, 1, 280.00),
    (11, 10, 8, 28.00),-- 8 velas
    (12, 7, 1, 280.00);-- correia dentada

-- PAGAMENTOS
INSERT INTO payments (id_order, payment_type, amount, status, paid_at)
VALUES
    (1, 'Pix', 371.00, 'Aprovado', '2026-01-05 17:30:00'),
    (2, 'Cartão Crédito', 850.00, 'Aprovado', '2026-01-08 16:30:00'),
    (3, 'Pix', 685.00, 'Aprovado', '2026-01-12 16:00:00'),
    (4, 'Cartão Débito', 1240.00, 'Aprovado', '2026-01-14 14:30:00'),
    (5, 'Dinheiro', 730.00, 'Aprovado', '2026-01-17 12:30:00'),
    (6, 'Pix', 653.00, 'Aprovado', '2026-01-22 11:30:00'),
    (7, 'Cartão Crédito', 365.00, 'Aprovado', '2026-02-01 16:30:00'),
    (8, 'Boleto', 1350.00, 'Aprovado', '2026-02-06 09:00:00'),
    (9, 'Boleto', 896.00, 'Aprovado', '2026-02-10 10:00:00'),
    (10, 'Pix', 653.00, 'Aprovado', '2026-02-09 17:30:00'),
    (11, 'Boleto', 954.00, 'Pendente', NULL),
    (12, 'Pix', 630.00, 'Pendente', NULL),
    (13, 'Pix', 420.00, 'Pendente', NULL),
    (14, 'Cartão Crédito', 120.00, 'Pendente', NULL),
    (15, 'Pix', 80.00, 'Pendente', NULL);

-- =============================================================
-- QUERIES DE CONSULTA
-- =============================================================

-- =============================================================
-- 1. SELECT SIMPLES
-- Quais são todos os veículos cadastrados e seus respectivos clientes?
-- =============================================================
SELECT
    v.plate AS placa,
    v.brand AS marca,
    v.model AS modelo,
    v.manufacture_year AS ano,
    v.fuel_type AS combustivel,
    v.mileage AS quilometragem,
    c.full_name AS proprietario
FROM vehicles v
JOIN clients c ON v.id_client = c.id_client
ORDER BY c.full_name, v.plate;

-- =============================================================
-- 2. FILTRO COM WHERE
-- Quais mecânicos ativos têm especialidade em Motor ou Elétrica?
-- =============================================================
SELECT
    full_name AS mecanico,
    specialty AS especialidade,
    hire_date AS data_contratacao,
    hourly_rate AS valor_hora
FROM mechanics
WHERE active = 1
  AND specialty IN ('Motor', 'Elétrica')
ORDER BY hourly_rate DESC;

-- =============================================================
-- 3. ATRIBUTO DERIVADO — Margem de lucro por peça
-- Qual a margem de lucro de cada peça em relação ao melhor fornecedor?
-- =============================================================
SELECT
    p.name AS peca,
    p.category AS categoria,
    p.unit_price AS preco_venda,
    MIN(ps.supply_price) AS menor_custo,
    ROUND(p.unit_price - MIN(ps.supply_price), 2) AS lucro_unitario,
    ROUND((p.unit_price - MIN(ps.supply_price)) / p.unit_price * 100, 2) AS margem_pct
FROM parts p
JOIN part_supplier ps ON p.id_part = ps.id_part
GROUP BY p.id_part, p.name, p.category, p.unit_price
ORDER BY margem_pct DESC;

-- =============================================================
-- 4. ORDER BY
-- Quais são as ordens de serviço ordenadas pelo valor total (peças + mão de obra - desconto)?
-- =============================================================
SELECT
    wo.id_order AS os,
    c.full_name AS cliente,
    v.plate AS placa,
    CONCAT(v.brand, ' ', v.model) AS veiculo,
    wo.status,
    wo.total_parts AS total_pecas,
    wo.total_labor AS total_mao_obra,
    wo.discount AS desconto,
    ROUND(wo.total_parts + wo.total_labor - wo.discount, 2) AS valor_final
FROM work_orders wo
JOIN vehicles v ON wo.id_vehicle = v.id_vehicle
JOIN clients c ON v.id_client = c.id_client
ORDER BY valor_final DESC;

-- =============================================================
-- 5. HAVING
-- Quais clientes geraram mais de R$ 1.000 em receita total com pagamentos aprovados?
-- =============================================================
SELECT
    c.full_name AS cliente,
    CASE
        WHEN c.cpf IS NOT NULL THEN 'Pessoa Física'
        ELSE 'Pessoa Jurídica'
    END AS tipo_cliente,
    COUNT(DISTINCT wo.id_order) AS total_os,
    SUM(pay.amount) AS receita_total
FROM clients c
JOIN vehicles v ON c.id_client = v.id_client
JOIN work_orders wo ON v.id_vehicle = wo.id_vehicle
JOIN payments pay ON wo.id_order = pay.id_order
WHERE pay.status = 'Aprovado'
GROUP BY c.id_client, c.full_name,
    CASE
        WHEN c.cpf IS NOT NULL THEN 'Pessoa Física'
        ELSE 'Pessoa Jurídica'
    END
HAVING receita_total > 1000
ORDER BY receita_total DESC;

-- =============================================================
-- 6. JUNÇÃO COMPLEXA — Detalhamento completo das ordens de serviço
-- Qual o detalhamento de cada OS com cliente, veículo, mecânicos envolvidos
-- e serviços executados?
-- =============================================================
SELECT
    wo.id_order AS os,
    c.full_name AS cliente,
    CONCAT(v.brand, ' ', v.model, ' (', v.plate, ')') AS veiculo,
    s.name AS servico,
    s.category AS categoria_servico,
    m.full_name AS mecanico,
    m.specialty AS especialidade,
    wos.hours_worked AS horas_trabalhadas,
    wos.charged_price AS valor_cobrado,
    wos.status AS status_servico,
    wo.status AS status_os
FROM work_orders wo
JOIN vehicles v ON wo.id_vehicle = v.id_vehicle
JOIN clients c ON v.id_client = c.id_client
JOIN work_order_services wos ON wo.id_order = wos.id_order
JOIN services s ON wos.id_service = s.id_service
JOIN mechanics m ON wos.id_mechanic = m.id_mechanic
ORDER BY wo.id_order, s.name;

-- =============================================================
-- 7. ATRIBUTO DERIVADO + WHERE — Veículos com quilometragem alta
-- Quais veículos têm mais de 80.000 km e ainda não têm OS em aberto?
-- =============================================================
SELECT
    v.plate AS placa,
    CONCAT(v.brand, ' ', v.model) AS veiculo,
    v.manufacture_year AS ano,
    v.mileage AS km_atual,
    YEAR(CURDATE()) - v.manufacture_year AS anos_uso,
    ROUND(v.mileage / NULLIF(YEAR(CURDATE()) - v.manufacture_year, 0), 0) AS km_medio_anual,
    c.full_name AS proprietario,
    c.phone AS telefone
FROM vehicles v
JOIN clients c ON v.id_client = c.id_client
WHERE v.mileage > 80000
  AND v.id_vehicle NOT IN (
      SELECT id_vehicle FROM work_orders
      WHERE status IN ('Aberta', 'Em Andamento', 'Aguardando Peças')
  )
ORDER BY v.mileage DESC;

-- =============================================================
-- 8. HAVING — Mecânicos com maior volume de serviços concluídos
-- Quais mecânicos executaram mais de 2 serviços concluídos e qual sua receita gerada?
-- =============================================================
SELECT
    m.full_name AS mecanico,
    m.specialty AS especialidade,
    m.hourly_rate AS valor_hora,
    COUNT(wos.id_order) AS servicos_concluidos,
    SUM(wos.hours_worked) AS total_horas,
    SUM(wos.charged_price) AS receita_gerada,
    ROUND(SUM(wos.charged_price) / SUM(wos.hours_worked), 2) AS receita_por_hora
FROM mechanics m
JOIN work_order_services wos ON m.id_mechanic = wos.id_mechanic
WHERE wos.status = 'Concluído'
GROUP BY m.id_mechanic, m.full_name, m.specialty, m.hourly_rate
HAVING servicos_concluidos > 2
ORDER BY receita_gerada DESC;

-- =============================================================
-- 9. JUNÇÃO + ATRIBUTO DERIVADO — Peças com estoque abaixo do mínimo
-- Quais peças estão abaixo do estoque mínimo e qual fornecedor pode
-- reabastecê-las mais barato?
-- =============================================================
SELECT
    p.name AS peca,
    p.part_number AS codigo,
    p.stock_qty AS estoque_atual,
    p.min_stock AS estoque_minimo,
    p.min_stock - p.stock_qty AS qtd_repor,
    sp.name AS melhor_fornecedor,
    ps.supply_price AS preco_fornecimento,
    ps.lead_time_days AS prazo_dias,
    ROUND((p.min_stock - p.stock_qty) * ps.supply_price, 2) AS custo_reposicao
FROM parts p
JOIN part_supplier ps ON p.id_part = ps.id_part
JOIN suppliers sp ON ps.id_supplier = sp.id_supplier
WHERE p.stock_qty < p.min_stock
  AND ps.supply_price = (
      SELECT MIN(ps2.supply_price)
      FROM part_supplier ps2
      WHERE ps2.id_part = p.id_part
  )
ORDER BY custo_reposicao DESC;

-- =============================================================
-- 10. SELECT SIMPLES com CASE — Distribuição de clientes por tipo
-- Quantos clientes PF e PJ estão cadastrados na oficina?
-- =============================================================
SELECT
    CASE
        WHEN cpf IS NOT NULL THEN 'Pessoa Física'
        WHEN cnpj IS NOT NULL THEN 'Pessoa Jurídica'
    END AS tipo_cliente,
    COUNT(*) AS total
FROM clients
GROUP BY tipo_cliente;

-- =============================================================
-- 11. ORDER BY + ATRIBUTO DERIVADO — Ranking de receita por categoria de serviço
-- Qual categoria de serviço gerou mais receita nas ordens concluídas ou entregues?
-- =============================================================
SELECT
    s.category AS categoria,
    COUNT(wos.id_order) AS qtd_execucoes,
    SUM(wos.hours_worked) AS total_horas,
    SUM(wos.charged_price) AS receita_total,
    ROUND(AVG(wos.charged_price), 2) AS ticket_medio,
    ROUND(SUM(wos.charged_price) / SUM(wos.hours_worked), 2) AS receita_por_hora
FROM work_order_services wos
JOIN services s ON wos.id_service = s.id_service
JOIN work_orders wo ON wos.id_order = wo.id_order
WHERE wo.status IN ('Concluída', 'Entregue')
  AND wos.status = 'Concluído'
GROUP BY s.category
ORDER BY receita_total DESC;

-- =============================================================
-- 12. JUNÇÃO COMPLEXA + HAVING — Ticket médio por forma de pagamento
-- Qual o volume e ticket médio de cada forma de pagamento (apenas aprovados)?
-- =============================================================
SELECT
    payment_type AS forma_pagamento,
    COUNT(*) AS total_transacoes,
    SUM(amount) AS volume_total,
    ROUND(AVG(amount), 2) AS ticket_medio,
    MIN(amount) AS menor_valor,
    MAX(amount) AS maior_valor
FROM payments
WHERE status = 'Aprovado'
GROUP BY payment_type
HAVING total_transacoes >= 1
ORDER BY ticket_medio DESC;

-- =============================================================
-- 13. FILTRO WHERE + EXISTS — OS com pagamento pendente e status ativo
-- Quais ordens de serviço ainda abertas/em andamento possuem pagamento pendente?
-- =============================================================
SELECT
    wo.id_order AS os,
    c.full_name AS cliente,
    c.phone AS telefone,
    CONCAT(v.brand, ' ', v.model) AS veiculo,
    v.plate AS placa,
    wo.status AS status_os,
    pay.amount AS valor_pendente,
    wo.estimated_completion AS previsao_conclusao
FROM work_orders wo
JOIN vehicles v ON wo.id_vehicle = v.id_vehicle
JOIN clients c ON v.id_client = c.id_client
JOIN payments pay ON wo.id_order = pay.id_order
WHERE wo.status NOT IN ('Entregue', 'Cancelada')
  AND pay.status = 'Pendente'
ORDER BY wo.estimated_completion ASC;

