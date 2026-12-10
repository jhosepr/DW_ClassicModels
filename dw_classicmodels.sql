/* =====================================================================
   PROYECTO FINAL DATA WAREHOUSING - ClassicModels
   Modelo físico (DDL) - Modelo estrella
   Motor: MySQL / MariaDB (XAMPP)
   Hechos: fact_venta, fact_pago
   Dimensiones: dim_tiempo, dim_cliente, dim_producto, dim_empleado,
                dim_oficina, dim_estado_pedido
   ===================================================================== */

DROP DATABASE IF EXISTS dw_classicmodels;
CREATE DATABASE dw_classicmodels
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_general_ci;

USE dw_classicmodels;

/* ---------------------------------------------------------------------
   DIMENSIONES
   Cada dimensión tiene una llave sustituta (PK propia del DW) y guarda
   el código original del OLTP como atributo para el proceso ETL.
   --------------------------------------------------------------------- */

-- Dimensión Tiempo: un registro por día (2003-2005), generada por el ETL.
-- tiempo_key usa el formato AAAAMMDD (ej. 20030116).
CREATE TABLE dim_tiempo (
  tiempo_key     INT          NOT NULL,
  fecha          DATE         NOT NULL,
  dia            TINYINT      NOT NULL,
  mes            TINYINT      NOT NULL,
  nombre_mes     VARCHAR(15)  NOT NULL,
  trimestre      TINYINT      NOT NULL,
  semestre       TINYINT      NOT NULL,
  anio           SMALLINT     NOT NULL,
  PRIMARY KEY (tiempo_key),
  UNIQUE KEY uk_dim_tiempo_fecha (fecha)
) ENGINE = InnoDB;

-- Dimensión Cliente (origen: customers)
CREATE TABLE dim_cliente (
  cliente_key      INT            NOT NULL AUTO_INCREMENT,
  codigo_cliente   INT            NOT NULL,
  cliente          VARCHAR(50)    NOT NULL,
  ciudad           VARCHAR(50)    NOT NULL,
  pais             VARCHAR(50)    NOT NULL,
  limite_credito   DECIMAL(10,2)  NULL,
  PRIMARY KEY (cliente_key),
  UNIQUE KEY uk_dim_cliente_codigo (codigo_cliente)
) ENGINE = InnoDB;

-- Dimensión Producto (origen: products + productlines)
CREATE TABLE dim_producto (
  producto_key      INT          NOT NULL AUTO_INCREMENT,
  codigo_producto   VARCHAR(15)  NOT NULL,
  producto          VARCHAR(70)  NOT NULL,
  escala            VARCHAR(10)  NOT NULL,
  proveedor         VARCHAR(50)  NOT NULL,
  linea_producto    VARCHAR(50)  NOT NULL,
  PRIMARY KEY (producto_key),
  UNIQUE KEY uk_dim_producto_codigo (codigo_producto)
) ENGINE = InnoDB;

-- Dimensión Empleado (origen: employees)
-- Incluye un registro "Sin vendedor" para clientes sin representante.
CREATE TABLE dim_empleado (
  empleado_key      INT           NOT NULL AUTO_INCREMENT,
  codigo_empleado   INT           NULL,
  empleado          VARCHAR(101)  NOT NULL,
  cargo             VARCHAR(50)   NOT NULL,
  PRIMARY KEY (empleado_key),
  UNIQUE KEY uk_dim_empleado_codigo (codigo_empleado)
) ENGINE = InnoDB;

-- Dimensión Oficina (origen: offices)
-- Incluye un registro "Sin oficina" para clientes sin representante.
CREATE TABLE dim_oficina (
  oficina_key      INT          NOT NULL AUTO_INCREMENT,
  codigo_oficina   VARCHAR(10)  NULL,
  oficina          VARCHAR(50)  NOT NULL,
  pais             VARCHAR(50)  NOT NULL,
  territorio       VARCHAR(10)  NOT NULL,
  PRIMARY KEY (oficina_key),
  UNIQUE KEY uk_dim_oficina_codigo (codigo_oficina)
) ENGINE = InnoDB;

-- Dimensión Estado de Pedido (origen: orders.status)
CREATE TABLE dim_estado_pedido (
  estado_key   INT          NOT NULL AUTO_INCREMENT,
  estado       VARCHAR(15)  NOT NULL,
  PRIMARY KEY (estado_key),
  UNIQUE KEY uk_dim_estado (estado)
) ENGINE = InnoDB;

/* ---------------------------------------------------------------------
   HECHOS
   --------------------------------------------------------------------- */

-- Hecho Venta: una fila por cada línea de pedido (orderdetails)
CREATE TABLE fact_venta (
  venta_id       INT            NOT NULL AUTO_INCREMENT,
  tiempo_key     INT            NOT NULL,
  cliente_key    INT            NOT NULL,
  producto_key   INT            NOT NULL,
  empleado_key   INT            NOT NULL,
  oficina_key    INT            NOT NULL,
  estado_key     INT            NOT NULL,
  cantidad       INT            NOT NULL,   -- quantityOrdered
  monto_venta    DECIMAL(12,2)  NOT NULL,   -- quantityOrdered * priceEach
  costo          DECIMAL(12,2)  NOT NULL,   -- quantityOrdered * buyPrice
  margen         DECIMAL(12,2)  NOT NULL,   -- monto_venta - costo
  PRIMARY KEY (venta_id),
  CONSTRAINT fk_venta_tiempo   FOREIGN KEY (tiempo_key)   REFERENCES dim_tiempo (tiempo_key),
  CONSTRAINT fk_venta_cliente  FOREIGN KEY (cliente_key)  REFERENCES dim_cliente (cliente_key),
  CONSTRAINT fk_venta_producto FOREIGN KEY (producto_key) REFERENCES dim_producto (producto_key),
  CONSTRAINT fk_venta_empleado FOREIGN KEY (empleado_key) REFERENCES dim_empleado (empleado_key),
  CONSTRAINT fk_venta_oficina  FOREIGN KEY (oficina_key)  REFERENCES dim_oficina (oficina_key),
  CONSTRAINT fk_venta_estado   FOREIGN KEY (estado_key)   REFERENCES dim_estado_pedido (estado_key)
) ENGINE = InnoDB;

-- Hecho Pago: una fila por cada pago (payments)
CREATE TABLE fact_pago (
  pago_id          INT            NOT NULL AUTO_INCREMENT,
  tiempo_key       INT            NOT NULL,
  cliente_key      INT            NOT NULL,
  empleado_key     INT            NOT NULL,
  oficina_key      INT            NOT NULL,
  monto_pagado     DECIMAL(12,2)  NOT NULL,              -- amount
  cantidad_pagos   TINYINT        NOT NULL DEFAULT 1,    -- 1 por pago
  PRIMARY KEY (pago_id),
  CONSTRAINT fk_pago_tiempo   FOREIGN KEY (tiempo_key)   REFERENCES dim_tiempo (tiempo_key),
  CONSTRAINT fk_pago_cliente  FOREIGN KEY (cliente_key)  REFERENCES dim_cliente (cliente_key),
  CONSTRAINT fk_pago_empleado FOREIGN KEY (empleado_key) REFERENCES dim_empleado (empleado_key),
  CONSTRAINT fk_pago_oficina  FOREIGN KEY (oficina_key)  REFERENCES dim_oficina (oficina_key)
) ENGINE = InnoDB;

/* ---------------------------------------------------------------------
   VERIFICACIÓN
   Debe listar 8 tablas: 6 dimensiones y 2 hechos.
   --------------------------------------------------------------------- */
SHOW TABLES;
