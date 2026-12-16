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

-- -----------------------------------------------------------------------------
-- MÓDULOS 3 Y 4: Tablas staging (10_contrato.csv a 15_mantenimiento.csv)
-- -----------------------------------------------------------------------------

-- Recibe data/10_contrato.csv (213 filas) -> alimenta CONTRATO (213)
CREATE TABLE stg_contrato (
    numero_contrato           VARCHAR2(250 CHAR),
    fecha_inicio              VARCHAR2(250 CHAR),
    fecha_prevista_devolucion VARCHAR2(250 CHAR),
    estado                    VARCHAR2(250 CHAR),
    codigo_cliente            VARCHAR2(250 CHAR),
    codigo_empleado           VARCHAR2(250 CHAR),
    codigo_sucursal           VARCHAR2(250 CHAR)
);

-- Recibe data/11_pago.csv (192 filas) -> alimenta PAGO (192)
CREATE TABLE stg_pago (
    codigo_pago     VARCHAR2(250 CHAR),
    fecha           VARCHAR2(250 CHAR),
    monto           VARCHAR2(250 CHAR),
    metodo_pago     VARCHAR2(250 CHAR),
    numero_contrato VARCHAR2(250 CHAR)
);

-- Recibe data/12_devolucion.csv (180 filas) -> alimenta DEVOLUCION (180)
-- Se incluye en staging para permitir importar todos los CSV una sola vez y
-- ejecutar 02_carga.sql de principio a fin en una sola corrida sin romper la FK a CONTRATO.
CREATE TABLE stg_devolucion (
    codigo_devolucion     VARCHAR2(250 CHAR),
    fecha_real_devolucion VARCHAR2(250 CHAR),
    numero_contrato       VARCHAR2(250 CHAR),
    codigo_empleado       VARCHAR2(250 CHAR)
);

-- Recibe data/13_contrato_unidad.csv (348 filas) -> alimenta DETALLE_CONTRATO (348)
CREATE TABLE stg_contrato_unidad (
    numero_contrato VARCHAR2(250 CHAR),
    numero_serie    VARCHAR2(250 CHAR),
    tarifa_aplicada VARCHAR2(250 CHAR)
);

-- Recibe data/14_devolucion_unidad.csv (314 filas) -> alimenta DETALLE_DEVOLUCION (314)
CREATE TABLE stg_devolucion_unidad (
    codigo_devolucion VARCHAR2(250 CHAR),
    numero_serie      VARCHAR2(250 CHAR),
    condicion         VARCHAR2(250 CHAR),
    observaciones     VARCHAR2(250 CHAR)
);

-- Recibe data/15_mantenimiento.csv (59 filas) -> alimenta MANTENIMIENTO (59)
CREATE TABLE stg_mantenimiento (
    codigo_mantenimiento VARCHAR2(250 CHAR),
    codigo_unidad        VARCHAR2(250 CHAR),
    tipo                 VARCHAR2(250 CHAR),
    fecha_inicio         VARCHAR2(250 CHAR),
    fecha_finalizacion   VARCHAR2(250 CHAR),
    descripcion          VARCHAR2(250 CHAR),
    costo                VARCHAR2(250 CHAR),
    estado               VARCHAR2(250 CHAR),
    codigo_empleado      VARCHAR2(250 CHAR),
    codigo_devolucion    VARCHAR2(250 CHAR)
);
