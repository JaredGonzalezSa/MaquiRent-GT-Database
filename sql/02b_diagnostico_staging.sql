-- =============================================================================
-- MaquiRent GT — Fase 2
-- Archivo: 02b_diagnostico_staging.sql
-- Descripción: Consultas de diagnóstico e integridad previa sobre las tablas
--              auxiliares (staging) ANTES de migrar datos hacia el modelo
--              definitivo. Verifica duplicados de claves, dominios, nulos en
--              campos obligatorios y referencias huérfanas.
-- Momento de ejecución: Después de importar los CSV a las tablas stg_* y ANTES
--                       de ejecutar sql/02_carga.sql.
-- Motor: Oracle Database 26ai Free
-- =============================================================================

-- =============================================================================
-- MÓDULO 1: Diagnóstico de integridad en stg_empleado y stg_cliente
-- =============================================================================

-- 1.1 stg_empleado: detectar códigos de empleado duplicados (esperado: 0 filas)
SELECT TRIM(codigo_empleado) AS codigo_empleado, COUNT(*) AS repeticiones
FROM stg_empleado
GROUP BY TRIM(codigo_empleado)
HAVING COUNT(*) > 1;

-- 1.2 stg_empleado: detectar correos electrónicos duplicados (esperado: 0 filas)
SELECT LOWER(TRIM(correo_electronico)) AS correo, COUNT(*) AS repeticiones
FROM stg_empleado
GROUP BY LOWER(TRIM(correo_electronico))
HAVING COUNT(*) > 1;

-- 1.3 stg_empleado: detectar referencias huérfanas hacia SUCURSAL (esperado: 0 filas)
SELECT se.codigo_empleado, se.codigo_sucursal
FROM stg_empleado se
WHERE NOT EXISTS (
    SELECT 1 FROM SUCURSAL s WHERE s.cod_sucursal = TRIM(se.codigo_sucursal)
);

-- 1.4 stg_empleado: detectar nulos en columnas obligatorias (esperado: 0 filas)
SELECT *
FROM stg_empleado
WHERE TRIM(codigo_empleado) IS NULL
   OR TRIM(nombre) IS NULL
   OR TRIM(correo_electronico) IS NULL
   OR TRIM(telefono) IS NULL
   OR TRIM(fecha_contratacion) IS NULL
   OR TRIM(cargo) IS NULL
   OR TRIM(codigo_sucursal) IS NULL;

-- 1.5 stg_cliente: detectar códigos de cliente duplicados (esperado: 0 filas)
SELECT TRIM(codigo_cliente) AS codigo_cliente, COUNT(*) AS repeticiones
FROM stg_cliente
GROUP BY TRIM(codigo_cliente)
HAVING COUNT(*) > 1;

-- 1.6 stg_cliente: detectar documentos duplicados (tipo_documento + numero_documento) (esperado: 0 filas)
SELECT UPPER(TRIM(tipo_documento)) AS tipo_doc, TRIM(numero_documento) AS num_doc, COUNT(*) AS repeticiones
FROM stg_cliente
GROUP BY UPPER(TRIM(tipo_documento)), TRIM(numero_documento)
HAVING COUNT(*) > 1;

-- 1.7 stg_cliente: detectar valores de tipo_cliente fuera de dominio tras normalizar (esperado: 0 filas)
SELECT codigo_cliente, tipo_cliente
FROM stg_cliente
WHERE UPPER(TRIM(tipo_cliente)) NOT IN ('EMPRESA', 'INDIVIDUAL')
   OR TRIM(tipo_cliente) IS NULL;

-- 1.8 stg_cliente: detectar nulos en columnas obligatorias (correo sí es opcional) (esperado: 0 filas)
SELECT *
FROM stg_cliente
WHERE TRIM(codigo_cliente) IS NULL
   OR TRIM(tipo_documento) IS NULL
   OR TRIM(numero_documento) IS NULL
   OR TRIM(nombre) IS NULL
   OR TRIM(direccion) IS NULL
   OR TRIM(telefono) IS NULL;

-- =============================================================================
-- MÓDULO 2: Diagnóstico de integridad en stg_unidad_maquinaria
-- =============================================================================

-- 2.1 stg_unidad_maquinaria: detectar códigos de unidad duplicados (esperado: 0 filas)
SELECT TRIM(codigo_unidad) AS codigo_unidad, COUNT(*) AS repeticiones
FROM stg_unidad_maquinaria
GROUP BY TRIM(codigo_unidad)
HAVING COUNT(*) > 1;

-- 2.2 stg_unidad_maquinaria: detectar números de serie duplicados (esperado: 0 filas)
SELECT TRIM(numero_serie) AS numero_serie, COUNT(*) AS repeticiones
FROM stg_unidad_maquinaria
GROUP BY TRIM(numero_serie)
HAVING COUNT(*) > 1;

-- 2.3 stg_unidad_maquinaria: detectar valores de estado_operativo fuera de dominio tras normalizar (esperado: 0 filas)
SELECT codigo_unidad, estado_operativo
FROM stg_unidad_maquinaria
WHERE REPLACE(UPPER(TRIM(estado_operativo)), ' ', '_')
      NOT IN ('ALQUILADA', 'DISPONIBLE', 'EN_MANTENIMIENTO', 'FUERA_DE_SERVICIO')
   OR TRIM(estado_operativo) IS NULL;

-- 2.4 stg_unidad_maquinaria: detectar referencias huérfanas hacia MODELO o SUCURSAL (esperado: 0 filas)
SELECT su.codigo_unidad, su.codigo_modelo, su.codigo_sucursal
FROM stg_unidad_maquinaria su
WHERE NOT EXISTS (SELECT 1 FROM MODELO m   WHERE m.cod_modelo   = TRIM(su.codigo_modelo))
   OR NOT EXISTS (SELECT 1 FROM SUCURSAL s WHERE s.cod_sucursal = TRIM(su.codigo_sucursal));
