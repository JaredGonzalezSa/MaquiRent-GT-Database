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
--        - Carga en staging (9 tablas auxiliares):
--            04_empleado.csv          -> stg_empleado (32)
--            05_cliente.csv           -> stg_cliente (60)
--            09_unidad_maquinaria.csv -> stg_unidad_maquinaria (84)
--            10_contrato.csv          -> stg_contrato (213)
--            11_pago.csv              -> stg_pago (192)
--            12_devolucion.csv        -> stg_devolucion (180)
--            13_contrato_unidad.csv   -> stg_contrato_unidad (348)
--            14_devolucion_unidad.csv -> stg_devolucion_unidad (314)
--            15_mantenimiento.csv     -> stg_mantenimiento (59)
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

-- =============================================================================
-- MÓDULO 3: CONTRATO, DETALLE_CONTRATO y PAGO
-- =============================================================================

-- 3.1 Poblar CONTRATO normalizando estado y fechas (213 filas)
INSERT INTO CONTRATO (
    num_contrato, fecha_inicio, fecha_prevista_devolucion,
    estado, cod_cliente, cod_empleado
)
SELECT TRIM(sc.numero_contrato),
       TO_DATE(TRIM(sc.fecha_inicio), 'YYYY-MM-DD'),
       TO_DATE(TRIM(sc.fecha_prevista_devolucion), 'YYYY-MM-DD'),
       UPPER(TRIM(sc.estado)),
       TRIM(sc.codigo_cliente),
       TRIM(sc.codigo_empleado)
FROM stg_contrato sc;

-- 3.2 Poblar DETALLE_CONTRATO resolviendo cod_unidad mediante num_serie (348 filas)
INSERT INTO DETALLE_CONTRATO (tarifa_aplicada, num_contrato, cod_unidad)
SELECT TO_NUMBER(TRIM(scu.tarifa_aplicada)),
       TRIM(scu.numero_contrato),
       u.cod_unidad
FROM stg_contrato_unidad scu
JOIN UNIDAD_MAQUINARIA u ON u.num_serie = TRIM(scu.numero_serie);

-- 3.3 Poblar PAGO normalizando metodo_pago ('transferencia bancaria' -> 'TRANSFERENCIA') (192 filas)
INSERT INTO PAGO (cod_pago, fecha_pago, monto, metodo_pago, num_contrato)
SELECT TRIM(sp.codigo_pago),
       TO_DATE(TRIM(sp.fecha), 'YYYY-MM-DD'),
       TO_NUMBER(TRIM(sp.monto)),
       CASE UPPER(TRIM(sp.metodo_pago))
            WHEN 'TRANSFERENCIA BANCARIA' THEN 'TRANSFERENCIA'
            ELSE UPPER(TRIM(sp.metodo_pago))
       END,
       TRIM(sp.numero_contrato)
FROM stg_pago sp;

-- =============================================================================
-- MÓDULO 4: DEVOLUCION, DETALLE_DEVOLUCION y MANTENIMIENTO
-- =============================================================================

-- 4.1 Poblar DEVOLUCION convirtiendo fecha_real_devolucion (180 filas)
INSERT INTO DEVOLUCION (cod_devolucion, fecha_devolucion, num_contrato, cod_empleado)
SELECT TRIM(sd.codigo_devolucion),
       TO_DATE(TRIM(sd.fecha_real_devolucion), 'YYYY-MM-DD'),
       TRIM(sd.numero_contrato),
       TRIM(sd.codigo_empleado)
FROM stg_devolucion sd;

-- 4.2 Poblar DETALLE_DEVOLUCION resolviendo cod_unidad y normalizando condicion ('dañada' -> 'DANADA') (314 filas)
INSERT INTO DETALLE_DEVOLUCION (condicion, observaciones, cod_devolucion, cod_unidad)
SELECT CASE LOWER(TRIM(sdu.condicion))
            WHEN 'buena'  THEN 'BUENA'
            WHEN 'dañada' THEN 'DANADA'
       END,
       TRIM(sdu.observaciones),
       TRIM(sdu.codigo_devolucion),
       u.cod_unidad
FROM stg_devolucion_unidad sdu
JOIN UNIDAD_MAQUINARIA u ON u.num_serie = TRIM(sdu.numero_serie);

-- 4.3 Poblar MANTENIMIENTO normalizando tipo, estado y campos opcionales de cierre/devolucion (59 filas)
INSERT INTO MANTENIMIENTO (
    cod_mantenimiento, tipo, fecha_inicio, fecha_fin, descripcion,
    costo, estado, cod_empleado, cod_devolucion, cod_unidad
)
SELECT TRIM(sm.codigo_mantenimiento),
       UPPER(TRIM(sm.tipo)),
       TO_DATE(TRIM(sm.fecha_inicio), 'YYYY-MM-DD'),
       TO_DATE(TRIM(sm.fecha_finalizacion), 'YYYY-MM-DD'),
       TRIM(sm.descripcion),
       TO_NUMBER(TRIM(sm.costo)),
       CASE LOWER(TRIM(sm.estado))
            WHEN 'completado satisfactoriamente' THEN 'COMPLETADO_EXITO'
            WHEN 'completado sin éxito'          THEN 'COMPLETADO_SIN_EXITO'
            WHEN 'en proceso'                    THEN 'EN_PROCESO'
       END,
       TRIM(sm.codigo_empleado),
       TRIM(sm.codigo_devolucion),
       TRIM(sm.codigo_unidad)
FROM stg_mantenimiento sm;

COMMIT;
