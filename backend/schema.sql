-- PrecioGas: esquema para TiDB (compatible con MySQL).
-- Ejecutar en la consola SQL de TiDB Cloud o con el cliente mysql. Se puede volver a correr:
-- solo crea lo que falta. Si la base ya existía, correr también los ALTER del final.

CREATE DATABASE IF NOT EXISTS preciogas CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE preciogas;

-- Catálogo de combustibles. La clave es la misma del contrato de la API; clave_cne es como
-- viene en el XML de la CNE. Mismo ENUM que precio/mi_precio para que la llave foránea cuadre.
CREATE TABLE IF NOT EXISTS combustible (
    clave     ENUM('magna','premium','diesel') NOT NULL PRIMARY KEY,
    nombre    VARCHAR(40)  NOT NULL,
    clave_cne VARCHAR(20)  NOT NULL
);

INSERT IGNORE INTO combustible (clave, nombre, clave_cne) VALUES
    ('magna',   'Magna',   'regular'),
    ('premium', 'Premium', 'premium'),
    ('diesel',  'Diésel',  'diesel');

-- Estaciones de la competencia (datos de la CNE). El permiso es único y sirve
-- para unir el archivo de estaciones con el de precios.
CREATE TABLE IF NOT EXISTS estacion (
    id          BIGINT       NOT NULL AUTO_INCREMENT PRIMARY KEY,
    permiso     VARCHAR(64)  NOT NULL,
    nombre      VARCHAR(255) NOT NULL,
    marca       VARCHAR(120),
    latitud     DECIMAL(9,6) NOT NULL,
    longitud    DECIMAL(9,6) NOT NULL,
    municipio   VARCHAR(120),
    actualizado DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE KEY uk_estacion_permiso (permiso),
    KEY idx_estacion_municipio (municipio),
    KEY idx_estacion_coordenadas (latitud, longitud)
);

-- Historial de precios de la competencia: una fila por estación, combustible y fecha.
CREATE TABLE IF NOT EXISTS precio (
    id           BIGINT       NOT NULL AUTO_INCREMENT PRIMARY KEY,
    estacion_id  BIGINT       NOT NULL,
    combustible  ENUM('magna','premium','diesel') NOT NULL,
    precio       DECIMAL(6,2) NOT NULL,
    fecha        DATE         NOT NULL,
    UNIQUE KEY uk_precio_dia (estacion_id, combustible, fecha),
    KEY idx_precio_fecha (fecha),
    CONSTRAINT fk_precio_estacion FOREIGN KEY (estacion_id) REFERENCES estacion (id),
    CONSTRAINT fk_precio_combustible FOREIGN KEY (combustible) REFERENCES combustible (clave)
);

-- Precios de nuestra gasolinera (actuales e historial).
CREATE TABLE IF NOT EXISTS mi_precio (
    id          BIGINT       NOT NULL AUTO_INCREMENT PRIMARY KEY,
    combustible ENUM('magna','premium','diesel') NOT NULL,
    precio      DECIMAL(6,2) NOT NULL,
    fecha       DATE         NOT NULL,
    KEY idx_mi_precio_combustible_fecha (combustible, fecha),
    CONSTRAINT fk_mi_precio_combustible FOREIGN KEY (combustible) REFERENCES combustible (clave)
);

-- Bitácora del colector: una fila por cada carga exitosa de la CNE (se escribe en la misma
-- transacción que los precios; si la carga falla, no queda registro).
CREATE TABLE IF NOT EXISTS carga_cne (
    id          BIGINT      NOT NULL AUTO_INCREMENT PRIMARY KEY,
    creado      DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    fecha       DATE        NOT NULL,   -- fecha con la que se guardaron los precios
    origen      VARCHAR(10) NOT NULL,   -- descarga | archivo (las pruebas usan 'prueba')
    estaciones  INT         NOT NULL,
    precios     INT         NOT NULL,
    descartadas INT         NOT NULL,   -- estaciones del archivo que no pasaron los filtros
    KEY idx_carga_cne_creado (creado)
);

-- Solo si la base se creó antes de que existiera la tabla combustible (CREATE TABLE IF NOT
-- EXISTS no modifica tablas que ya están). Correr una vez:
-- ALTER TABLE precio    ADD CONSTRAINT fk_precio_combustible    FOREIGN KEY (combustible) REFERENCES combustible (clave);
-- ALTER TABLE mi_precio ADD CONSTRAINT fk_mi_precio_combustible FOREIGN KEY (combustible) REFERENCES combustible (clave);
