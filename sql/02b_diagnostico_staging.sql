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

-- =============================================================================
-- MÓDULOS 3 Y 4: Diagnóstico de integridad en contratos, pagos, devoluciones y mantenimientos
-- =============================================================================

ALTER SESSION SET NLS_NUMERIC_CHARACTERS = '.,';

-- 3.1 Comprobación de diseño: contratos en stg_contrato cuya codigo_sucursal difiere de EMPLEADO (esperado: 0)
SELECT COUNT(*) AS discrepancias_sucursal_empleado
FROM stg_contrato sc
JOIN stg_empleado se ON TRIM(se.codigo_empleado) = TRIM(sc.codigo_empleado)
WHERE TRIM(sc.codigo_sucursal) <> TRIM(se.codigo_sucursal);

-- 3.2 Comprobación de diseño: unidades asignadas cuya sucursal difiere de la del contrato (esperado: 0)
SELECT COUNT(*) AS discrepancias_sucursal_unidad
FROM stg_contrato_unidad scu
JOIN stg_contrato sc          ON TRIM(sc.numero_contrato) = TRIM(scu.numero_contrato)
JOIN stg_unidad_maquinaria su ON TRIM(su.numero_serie)    = TRIM(scu.numero_serie)
WHERE TRIM(sc.codigo_sucursal) <> TRIM(su.codigo_sucursal);

-- 3.3 Duplicados en PKs/UKs de contratos, pagos, devoluciones y mantenimientos (esperado: 0 filas)
SELECT TRIM(numero_contrato)      AS pk_dup, COUNT(*) AS repeticiones FROM stg_contrato      GROUP BY TRIM(numero_contrato)      HAVING COUNT(*) > 1;
SELECT TRIM(codigo_pago)          AS pk_dup, COUNT(*) AS repeticiones FROM stg_pago          GROUP BY TRIM(codigo_pago)          HAVING COUNT(*) > 1;
SELECT TRIM(codigo_devolucion)    AS pk_dup, COUNT(*) AS repeticiones FROM stg_devolucion    GROUP BY TRIM(codigo_devolucion)    HAVING COUNT(*) > 1;
SELECT TRIM(numero_contrato)      AS uk_dup, COUNT(*) AS repeticiones FROM stg_devolucion    GROUP BY TRIM(numero_contrato)      HAVING COUNT(*) > 1;
SELECT TRIM(codigo_mantenimiento) AS pk_dup, COUNT(*) AS repeticiones FROM stg_mantenimiento GROUP BY TRIM(codigo_mantenimiento) HAVING COUNT(*) > 1;

-- 3.4 Duplicados en claves compuestas de detalles (esperado: 0 filas)
SELECT TRIM(numero_contrato) AS num_con, TRIM(numero_serie) AS sn, COUNT(*) AS repeticiones
FROM stg_contrato_unidad
GROUP BY TRIM(numero_contrato), TRIM(numero_serie)
HAVING COUNT(*) > 1;

SELECT TRIM(codigo_devolucion) AS cod_dev, TRIM(numero_serie) AS sn, COUNT(*) AS repeticiones
FROM stg_devolucion_unidad
GROUP BY TRIM(codigo_devolucion), TRIM(numero_serie)
HAVING COUNT(*) > 1;

-- 3.5 Referencias huérfanas por numero_serie hacia stg_unidad_maquinaria (esperado: 0 filas)
SELECT scu.numero_contrato, scu.numero_serie
FROM stg_contrato_unidad scu
WHERE NOT EXISTS (SELECT 1 FROM stg_unidad_maquinaria su WHERE TRIM(su.numero_serie) = TRIM(scu.numero_serie));

SELECT sdu.codigo_devolucion, sdu.numero_serie
FROM stg_devolucion_unidad sdu
WHERE NOT EXISTS (SELECT 1 FROM stg_unidad_maquinaria su WHERE TRIM(su.numero_serie) = TRIM(sdu.numero_serie));

-- 3.6 Validación de fechas, montos, tarifas y reglas CHECK antes de insertar (esperado: 0 filas)
SELECT * FROM stg_contrato
WHERE TO_DATE(TRIM(fecha_prevista_devolucion), 'YYYY-MM-DD') < TO_DATE(TRIM(fecha_inicio), 'YYYY-MM-DD')
   OR UPPER(TRIM(estado)) NOT IN ('ACTIVO', 'ANULADO', 'FINALIZADO');

SELECT * FROM stg_pago
WHERE TO_NUMBER(TRIM(monto)) <= 0
   OR UPPER(TRIM(metodo_pago)) NOT IN ('EFECTIVO', 'TARJETA', 'TRANSFERENCIA BANCARIA');

SELECT * FROM stg_contrato_unidad
WHERE TO_NUMBER(TRIM(tarifa_aplicada)) <= 0;

SELECT * FROM stg_devolucion_unidad
WHERE LOWER(TRIM(condicion)) NOT IN ('buena', 'dañada');

SELECT * FROM stg_mantenimiento
WHERE LOWER(TRIM(tipo)) NOT IN ('correctivo', 'preventivo')
   OR LOWER(TRIM(estado)) NOT IN ('completado satisfactoriamente', 'completado sin éxito', 'en proceso')
   OR (LOWER(TRIM(tipo)) = 'preventivo' AND TRIM(codigo_devolucion) IS NOT NULL)
   OR (LOWER(TRIM(estado)) = 'en proceso' AND (TRIM(fecha_finalizacion) IS NOT NULL OR TRIM(costo) IS NOT NULL))
   OR (LOWER(TRIM(estado)) <> 'en proceso' AND (TRIM(fecha_finalizacion) IS NULL OR TRIM(costo) IS NULL));
