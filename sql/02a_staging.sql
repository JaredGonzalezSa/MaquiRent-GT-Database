-- =============================================================================
-- MaquiRent GT — Fase 2
-- Archivo: 02a_staging.sql
-- Descripción: Creación de tablas auxiliares (staging) para los CSV que
--              requieren desdoblamiento de entidades, normalización de dominios
--              o resolución de claves por número de serie antes de la carga final.
-- Orden de ejecución:
--   1) Ejecutar sql/01_ddl.sql en un esquema vacío (ej. MAQUIRENT_F2).
--   2) Ejecutar este script (sql/02a_staging.sql) con F5.
--   3) Importar los CSV mediante el Asistente de SQL Developer (UTF8, coma,
--      Coincidir por: Posición) según la guía documentada en ManualTecnico.
--   4) Ejecutar sql/02_carga.sql completo con F5.
-- Motor: Oracle Database 26ai Free
-- =============================================================================

-- -----------------------------------------------------------------------------
-- MÓDULO 1: Tablas staging (04_empleado.csv y 05_cliente.csv)
-- -----------------------------------------------------------------------------

-- Recibe data/04_empleado.csv (32 filas) -> alimenta CARGO (4) y EMPLEADO (32)
CREATE TABLE stg_empleado (
    codigo_empleado    VARCHAR2(250 CHAR),
    nombre             VARCHAR2(250 CHAR),
    correo_electronico VARCHAR2(250 CHAR),
    telefono           VARCHAR2(250 CHAR),
    fecha_contratacion VARCHAR2(250 CHAR),
    cargo              VARCHAR2(250 CHAR),
    codigo_sucursal    VARCHAR2(250 CHAR)
);

-- Recibe data/05_cliente.csv (60 filas) -> alimenta TIPO_DOCUMENTO (2) y CLIENTE (60)
CREATE TABLE stg_cliente (
    codigo_cliente     VARCHAR2(250 CHAR),
    tipo_cliente       VARCHAR2(250 CHAR),
    tipo_documento     VARCHAR2(250 CHAR),
    numero_documento   VARCHAR2(250 CHAR),
    nombre             VARCHAR2(250 CHAR),
    direccion          VARCHAR2(250 CHAR),
    telefono           VARCHAR2(250 CHAR),
    correo_electronico VARCHAR2(250 CHAR)
);

-- -----------------------------------------------------------------------------
-- MÓDULO 2: Tabla staging (09_unidad_maquinaria.csv)
-- -----------------------------------------------------------------------------

-- Recibe data/09_unidad_maquinaria.csv (84 filas) -> alimenta UNIDAD_MAQUINARIA (84)
CREATE TABLE stg_unidad_maquinaria (
    codigo_unidad     VARCHAR2(250 CHAR),
    numero_serie      VARCHAR2(250 CHAR),
    fecha_adquisicion VARCHAR2(250 CHAR),
    estado_operativo  VARCHAR2(250 CHAR),
    codigo_modelo     VARCHAR2(250 CHAR),
    codigo_sucursal   VARCHAR2(250 CHAR)
);
