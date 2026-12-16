-- =============================================================================
-- MaquiRent GT — Fase 2
-- Archivo: 02_carga.sql
-- Descripción: Transformación, limpieza y carga desde tablas staging hacia el
--              modelo definitivo en orden estricto de dependencias (Padre -> Hijo).
-- Prerrequisitos antes de ejecutar este script con F5:
--   1) Haber ejecutado sql/01_ddl.sql en un esquema vacío.
--   2) Haber ejecutado sql/02a_staging.sql.
--   3) Haber importado los CSV en SQL Developer (UTF8, delimitador ',',
--      Cabecera activada, Coincidir por: Posición):
--        - Carga directa (catálogos base):
--            01_departamento.csv -> DEPARTAMENTO (8)
--            02_municipio.csv    -> MUNICIPIO (13)
--            03_sucursal.csv     -> SUCURSAL (8)
--            06_categoria.csv    -> CATEGORIA (7)
--            07_marca.csv        -> MARCA (8)
--            08_modelo.csv       -> MODELO (19)
--        - Carga en staging:
--            04_empleado.csv          -> stg_empleado (32)
--            05_cliente.csv           -> stg_cliente (60)
--            09_unidad_maquinaria.csv -> stg_unidad_maquinaria (84)
--   4) Haber ejecutado sql/02b_diagnostico_staging.sql confirmando 0 anomalías.
-- Motor: Oracle Database 26ai Free
-- =============================================================================

ALTER SESSION SET NLS_NUMERIC_CHARACTERS = '.,';

-- =============================================================================
-- MÓDULO 1: CARGO, EMPLEADO, TIPO_DOCUMENTO y CLIENTE
-- =============================================================================

-- 1.1 Poblar catálogo CARGO a partir de los cargos distintos en stg_empleado (4 filas)
INSERT INTO CARGO (cod_cargo, nombre)
SELECT TO_CHAR(ROW_NUMBER() OVER (ORDER BY nombre_cargo)),
       nombre_cargo
FROM (
    SELECT DISTINCT TRIM(cargo) AS nombre_cargo
    FROM stg_empleado
);

-- 1.2 Poblar EMPLEADO resolviendo cod_cargo y convirtiendo fecha_contratacion (32 filas)
INSERT INTO EMPLEADO (
    cod_empleado, nombre, correo, telefono,
    fecha_contratacion, cod_sucursal, cod_cargo
)
SELECT TRIM(se.codigo_empleado),
       TRIM(se.nombre),
       LOWER(TRIM(se.correo_electronico)),
       TRIM(se.telefono),
       TO_DATE(TRIM(se.fecha_contratacion), 'YYYY-MM-DD'),
       TRIM(se.codigo_sucursal),
       c.cod_cargo
FROM stg_empleado se
JOIN CARGO c ON c.nombre = TRIM(se.cargo);

-- 1.3 Poblar catálogo TIPO_DOCUMENTO a partir de stg_cliente (2 filas: DPI, NIT)
INSERT INTO TIPO_DOCUMENTO (id_tipo_documento, nombre)
SELECT TO_CHAR(ROW_NUMBER() OVER (ORDER BY nombre_td)),
       nombre_td
FROM (
    SELECT DISTINCT UPPER(TRIM(tipo_documento)) AS nombre_td
    FROM stg_cliente
);

-- 1.4 Poblar CLIENTE normalizando tipo_cliente a mayúsculas y resolviendo id_tipo_documento (60 filas)
INSERT INTO CLIENTE (
    cod_cliente, tipo_cliente, num_documento, nombre_razon_social,
    direccion, telefono, correo, id_tipo_documento
)
SELECT TRIM(sc.codigo_cliente),
       UPPER(TRIM(sc.tipo_cliente)),
       TRIM(sc.numero_documento),
       TRIM(sc.nombre),
       TRIM(sc.direccion),
       TRIM(sc.telefono),
       LOWER(TRIM(sc.correo_electronico)),
       td.id_tipo_documento
FROM stg_cliente sc
JOIN TIPO_DOCUMENTO td ON td.nombre = UPPER(TRIM(sc.tipo_documento));

-- =============================================================================
-- MÓDULO 2: UNIDAD_MAQUINARIA
-- =============================================================================

-- 2.1 Poblar UNIDAD_MAQUINARIA normalizando estado_operativo y fecha_adquisicion (84 filas)
INSERT INTO UNIDAD_MAQUINARIA (
    cod_unidad, num_serie, fecha_adquisicion,
    estado_operativo, cod_modelo, cod_sucursal
)
SELECT TRIM(su.codigo_unidad),
       TRIM(su.numero_serie),
       TO_DATE(TRIM(su.fecha_adquisicion), 'YYYY-MM-DD'),
       REPLACE(UPPER(TRIM(su.estado_operativo)), ' ', '_'),
       TRIM(su.codigo_modelo),
       TRIM(su.codigo_sucursal)
FROM stg_unidad_maquinaria su;

COMMIT;
