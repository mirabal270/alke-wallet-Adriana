-- ============================================
-- Proyecto: Alke Wallet
-- Módulo: Fundamentos de Bases de Datos Relacionales
-- Autor: Adriana Mirabal
-- ============================================

-- 1. Creación de la base de datos
CREATE DATABASE AlkeWallet;
USE AlkeWallet;
SHOW DATABASES;

-- 2. Definición de tablas (DDL)
DROP TABLE IF EXISTS transaccion;
DROP TABLE IF EXISTS usuario;
DROP TABLE IF EXISTS moneda;

CREATE TABLE usuario (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    correo_electronico VARCHAR(100) NOT NULL UNIQUE,
    contrasena VARCHAR(100) NOT NULL,
    saldo DECIMAL(10,2) NOT NULL DEFAULT 0
);

CREATE TABLE moneda (
    currency_id INT AUTO_INCREMENT PRIMARY KEY,
    currency_name VARCHAR(50) NOT NULL,
    currency_symbol VARCHAR(5) NOT NULL
);

CREATE TABLE transaccion (
    transaction_id INT AUTO_INCREMENT PRIMARY KEY,
    sender_user_id INT NOT NULL,
    receiver_user_id INT NOT NULL,
    currency_id INT NOT NULL,
    importe DECIMAL(10,2) NOT NULL,
    transaction_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (sender_user_id) REFERENCES usuario(user_id),
    FOREIGN KEY (receiver_user_id) REFERENCES usuario(user_id),
    FOREIGN KEY (currency_id) REFERENCES moneda(currency_id)
);

-- 3. Carga de datos de prueba (DML)
INSERT INTO moneda (currency_name, currency_symbol) VALUES
('Peso Chileno', 'CLP'),
('Dólar', 'USD'),
('Euro', 'EUR');

INSERT INTO usuario (nombre, correo_electronico, contrasena, saldo) VALUES
('Adriana Mirabal', 'adriana@correo.com', 'clave123', 50000),
('Carlos Pérez', 'carlos@correo.com', 'clave456', 30000),
('María López', 'maria@correo.com', 'clave789', 75000);

INSERT INTO transaccion (sender_user_id, receiver_user_id, currency_id, importe) VALUES
(1, 2, 1, 10000),
(2, 3, 1, 5000),
(3, 1, 1, 15000);

-- 4. Consultas (Lección 2)
SELECT * FROM usuario;

SELECT nombre, saldo FROM usuario WHERE saldo > 40000;

SELECT t.transaction_id, u.nombre AS remitente, t.importe, t.transaction_date
FROM transaccion t
INNER JOIN usuario u ON t.sender_user_id = u.user_id;

SELECT nombre,
    (SELECT COUNT(*) FROM transaccion WHERE sender_user_id = usuario.user_id) AS total_transacciones
FROM usuario;

-- 5. Transaccionalidad y ACID (Lección 3)
START TRANSACTION;
UPDATE usuario SET saldo = saldo - 5000 WHERE user_id = 1;
UPDATE usuario SET saldo = saldo + 5000 WHERE user_id = 2;
SELECT user_id, nombre, saldo FROM usuario WHERE user_id IN (1,2);
COMMIT;

START TRANSACTION;
UPDATE usuario SET saldo = saldo - 100000 WHERE user_id = 3;
-- Se detecta un problema (ej: saldo insuficiente)
ROLLBACK;
SELECT user_id, nombre, saldo FROM usuario WHERE user_id = 3;

-- 6. Consultas finales requeridas por el entregable
-- 6.1 Moneda elegida por un usuario específico
SELECT u.nombre, m.currency_name
FROM usuario u
JOIN transaccion t ON u.user_id = t.sender_user_id
JOIN moneda m ON t.currency_id = m.currency_id
WHERE u.user_id = 1;

-- 6.2 Todas las transacciones registradas
SELECT * FROM transaccion;

-- 6.3 Transacciones de un usuario específico
SELECT * FROM transaccion WHERE sender_user_id = 1 OR receiver_user_id = 1;

-- 6.4 Modificar correo electrónico de un usuario
UPDATE usuario SET correo_electronico = 'adriana.mirabal@correo.com' WHERE user_id = 1;

-- 6.5 Eliminar una transacción completa
DELETE FROM transaccion WHERE transaction_id = 3;
