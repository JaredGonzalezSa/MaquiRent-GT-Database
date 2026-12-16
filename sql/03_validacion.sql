-- =============================================================================
-- MaquiRent GT — Fase 2
-- Archivo: 03_validacion.sql
-- Descripción: Cinco validaciones obligatorias posteriores a la carga histórica
--              (V1 a V5) sobre las 17 tablas definitivas del esquema MAQUIRENT_F2.
--   V1. Conciliación de conteos por bloque contra los archivos CSV de origen.
--   V2. Ausencia de duplicados en identificadores de negocio (PK / UNIQUE).
--   V3. Ausencia de referencias huérfanas en todas las claves foráneas (20 FKs).
--   V4. Coherencia de estados, alquileres activos y mantenimientos en proceso.
--   V5. Pagos dentro del importe contratado y devoluciones completas.
-- Motor: Oracle Database 26ai Free
-- =============================================================================

-- =============================================================================
-- V1. CONCILIACIÓN DE CONTEOS POR BLOQUE CON EL ORIGEN
-- Resultado esperado: diferencia = 0 y estado = 'OK' en las 17 tablas.
-- =============================================================================
SELECT bloque,
       tabla,
       filas_origen,
       filas_cargadas,
       (filas_cargadas - filas_origen) AS diferencia,
       CASE WHEN filas_cargadas = filas_origen THEN 'OK' ELSE 'DIFERENCIA' END AS estado
FROM (
    SELECT '01. Ubicación y sucursales' AS bloque, 'DEPARTAMENTO'       AS tabla,   8 AS filas_origen, (SELECT COUNT(*) FROM DEPARTAMENTO)       AS filas_cargadas FROM dual UNION ALL
    SELECT '01. Ubicación y sucursales',           'MUNICIPIO',                     13,                (SELECT COUNT(*) FROM MUNICIPIO)                            FROM dual UNION ALL
    SELECT '01. Ubicación y sucursales',           'SUCURSAL',                       8,                (SELECT COUNT(*) FROM SUCURSAL)                             FROM dual UNION ALL
    SELECT '02. Personal',                         'CARGO (derivado)',               4,                (SELECT COUNT(*) FROM CARGO)                                FROM dual UNION ALL
    SELECT '02. Personal',                         'EMPLEADO',                      32,                (SELECT COUNT(*) FROM EMPLEADO)                             FROM dual UNION ALL
    SELECT '03. Clientes',                         'TIPO_DOCUMENTO (derivado)',      2,                (SELECT COUNT(*) FROM TIPO_DOCUMENTO)                       FROM dual UNION ALL
    SELECT '03. Clientes',                         'CLIENTE',                       60,                (SELECT COUNT(*) FROM CLIENTE)                              FROM dual UNION ALL
    SELECT '04. Catálogo y maquinaria',            'CATEGORIA',                      7,                (SELECT COUNT(*) FROM CATEGORIA)                            FROM dual UNION ALL
    SELECT '04. Catálogo y maquinaria',            'MARCA',                          8,                (SELECT COUNT(*) FROM MARCA)                                FROM dual UNION ALL
    SELECT '04. Catálogo y maquinaria',            'MODELO',                        19,                (SELECT COUNT(*) FROM MODELO)                               FROM dual UNION ALL
    SELECT '04. Catálogo y maquinaria',            'UNIDAD_MAQUINARIA',             84,                (SELECT COUNT(*) FROM UNIDAD_MAQUINARIA)                    FROM dual UNION ALL
    SELECT '05. Contratos y pagos',                'CONTRATO',                     213,                (SELECT COUNT(*) FROM CONTRATO)                             FROM dual UNION ALL
    SELECT '05. Contratos y pagos',                'DETALLE_CONTRATO',             348,                (SELECT COUNT(*) FROM DETALLE_CONTRATO)                     FROM dual UNION ALL
    SELECT '05. Contratos y pagos',                'PAGO',                         192,                (SELECT COUNT(*) FROM PAGO)                                 FROM dual UNION ALL
    SELECT '06. Devoluciones y mantenimiento',     'DEVOLUCION',                   180,                (SELECT COUNT(*) FROM DEVOLUCION)                           FROM dual UNION ALL
    SELECT '06. Devoluciones y mantenimiento',     'DETALLE_DEVOLUCION',           314,                (SELECT COUNT(*) FROM DETALLE_DEVOLUCION)                   FROM dual UNION ALL
    SELECT '06. Devoluciones y mantenimiento',     'MANTENIMIENTO',                 59,                (SELECT COUNT(*) FROM MANTENIMIENTO)                        FROM dual
);

-- =============================================================================
-- V2. VERIFICACIÓN DE AUSENCIA DE DUPLICADOS EN IDENTIFICADORES DE NEGOCIO
-- Resultado esperado: duplicados = 0 y estado = 'OK' en todas las reglas.
-- =============================================================================
SELECT identificador_negocio,
       duplicados,
       CASE WHEN duplicados = 0 THEN 'OK' ELSE 'ERROR' END AS estado
FROM (
    SELECT 'DEPARTAMENTO (nombre)'                         AS identificador_negocio, (SELECT COUNT(*) FROM (SELECT nombre FROM DEPARTAMENTO GROUP BY nombre HAVING COUNT(*) > 1))                                         AS duplicados FROM dual UNION ALL
    SELECT 'MUNICIPIO (cod_departamento, nombre_municipio)',                         (SELECT COUNT(*) FROM (SELECT cod_departamento, nombre_municipio FROM MUNICIPIO GROUP BY cod_departamento, nombre_municipio HAVING COUNT(*) > 1)) FROM dual UNION ALL
    SELECT 'CARGO (nombre)',                                                         (SELECT COUNT(*) FROM (SELECT nombre FROM CARGO GROUP BY nombre HAVING COUNT(*) > 1))                                                FROM dual UNION ALL
    SELECT 'EMPLEADO (correo)',                                                      (SELECT COUNT(*) FROM (SELECT correo FROM EMPLEADO GROUP BY correo HAVING COUNT(*) > 1))                                             FROM dual UNION ALL
    SELECT 'TIPO_DOCUMENTO (nombre)',                                                (SELECT COUNT(*) FROM (SELECT nombre FROM TIPO_DOCUMENTO GROUP BY nombre HAVING COUNT(*) > 1))                                       FROM dual UNION ALL
    SELECT 'CLIENTE (id_tipo_documento, num_documento)',                             (SELECT COUNT(*) FROM (SELECT id_tipo_documento, num_documento FROM CLIENTE GROUP BY id_tipo_documento, num_documento HAVING COUNT(*) > 1)) FROM dual UNION ALL
    SELECT 'CATEGORIA (nombre)',                                                     (SELECT COUNT(*) FROM (SELECT nombre FROM CATEGORIA GROUP BY nombre HAVING COUNT(*) > 1))                                            FROM dual UNION ALL
    SELECT 'MARCA (nombre)',                                                         (SELECT COUNT(*) FROM (SELECT nombre FROM MARCA GROUP BY nombre HAVING COUNT(*) > 1))                                                FROM dual UNION ALL
    SELECT 'UNIDAD_MAQUINARIA (num_serie)',                                          (SELECT COUNT(*) FROM (SELECT num_serie FROM UNIDAD_MAQUINARIA GROUP BY num_serie HAVING COUNT(*) > 1))                             FROM dual UNION ALL
    SELECT 'DEVOLUCION (num_contrato)',                                              (SELECT COUNT(*) FROM (SELECT num_contrato FROM DEVOLUCION GROUP BY num_contrato HAVING COUNT(*) > 1))                               FROM dual UNION ALL
    SELECT 'DETALLE_CONTRATO (num_contrato, cod_unidad)',                            (SELECT COUNT(*) FROM (SELECT num_contrato, cod_unidad FROM DETALLE_CONTRATO GROUP BY num_contrato, cod_unidad HAVING COUNT(*) > 1)) FROM dual UNION ALL
    SELECT 'DETALLE_DEVOLUCION (cod_devolucion, cod_unidad)',                        (SELECT COUNT(*) FROM (SELECT cod_devolucion, cod_unidad FROM DETALLE_DEVOLUCION GROUP BY cod_devolucion, cod_unidad HAVING COUNT(*) > 1)) FROM dual
);

-- =============================================================================
-- V3. VERIFICACIÓN DE AUSENCIA DE REFERENCIAS HUÉRFANAS (TODAS LAS 20 FKs)
-- Resultado esperado: huerfanos = 0 y estado = 'OK' en todas las relaciones.
-- =============================================================================
SELECT relacion_fk,
       huerfanos,
       CASE WHEN huerfanos = 0 THEN 'OK' ELSE 'ERROR' END AS estado
FROM (
    SELECT 'MUNICIPIO -> DEPARTAMENTO'               AS relacion_fk, (SELECT COUNT(*) FROM MUNICIPIO m          WHERE NOT EXISTS (SELECT 1 FROM DEPARTAMENTO d     WHERE d.cod_departamento  = m.cod_departamento))  AS huerfanos FROM dual UNION ALL
    SELECT 'SUCURSAL -> MUNICIPIO',                                  (SELECT COUNT(*) FROM SUCURSAL s           WHERE NOT EXISTS (SELECT 1 FROM MUNICIPIO m        WHERE m.id_municipio      = s.id_municipio))      FROM dual UNION ALL
    SELECT 'EMPLEADO -> SUCURSAL',                                   (SELECT COUNT(*) FROM EMPLEADO e           WHERE NOT EXISTS (SELECT 1 FROM SUCURSAL s         WHERE s.cod_sucursal      = e.cod_sucursal))      FROM dual UNION ALL
    SELECT 'EMPLEADO -> CARGO',                                      (SELECT COUNT(*) FROM EMPLEADO e           WHERE NOT EXISTS (SELECT 1 FROM CARGO c            WHERE c.cod_cargo         = e.cod_cargo))         FROM dual UNION ALL
    SELECT 'CLIENTE -> TIPO_DOCUMENTO',                              (SELECT COUNT(*) FROM CLIENTE cl           WHERE NOT EXISTS (SELECT 1 FROM TIPO_DOCUMENTO td  WHERE td.id_tipo_documento = cl.id_tipo_documento)) FROM dual UNION ALL
    SELECT 'MODELO -> CATEGORIA',                                    (SELECT COUNT(*) FROM MODELO mo            WHERE NOT EXISTS (SELECT 1 FROM CATEGORIA ca       WHERE ca.id_categoria     = mo.id_categoria))     FROM dual UNION ALL
    SELECT 'MODELO -> MARCA',                                        (SELECT COUNT(*) FROM MODELO mo            WHERE NOT EXISTS (SELECT 1 FROM MARCA ma           WHERE ma.id_marca         = mo.id_marca))         FROM dual UNION ALL
    SELECT 'UNIDAD_MAQUINARIA -> MODELO',                            (SELECT COUNT(*) FROM UNIDAD_MAQUINARIA u  WHERE NOT EXISTS (SELECT 1 FROM MODELO mo          WHERE mo.cod_modelo       = u.cod_modelo))        FROM dual UNION ALL
    SELECT 'UNIDAD_MAQUINARIA -> SUCURSAL',                          (SELECT COUNT(*) FROM UNIDAD_MAQUINARIA u  WHERE NOT EXISTS (SELECT 1 FROM SUCURSAL s         WHERE s.cod_sucursal      = u.cod_sucursal))      FROM dual UNION ALL
    SELECT 'CONTRATO -> CLIENTE',                                    (SELECT COUNT(*) FROM CONTRATO co          WHERE NOT EXISTS (SELECT 1 FROM CLIENTE cl         WHERE cl.cod_cliente      = co.cod_cliente))      FROM dual UNION ALL
    SELECT 'CONTRATO -> EMPLEADO',                                   (SELECT COUNT(*) FROM CONTRATO co          WHERE NOT EXISTS (SELECT 1 FROM EMPLEADO e         WHERE e.cod_empleado      = co.cod_empleado))     FROM dual UNION ALL
    SELECT 'DETALLE_CONTRATO -> CONTRATO',                           (SELECT COUNT(*) FROM DETALLE_CONTRATO dc  WHERE NOT EXISTS (SELECT 1 FROM CONTRATO co        WHERE co.num_contrato     = dc.num_contrato))     FROM dual UNION ALL
    SELECT 'DETALLE_CONTRATO -> UNIDAD_MAQUINARIA',                  (SELECT COUNT(*) FROM DETALLE_CONTRATO dc  WHERE NOT EXISTS (SELECT 1 FROM UNIDAD_MAQUINARIA u WHERE u.cod_unidad       = dc.cod_unidad))       FROM dual UNION ALL
    SELECT 'PAGO -> CONTRATO',                                       (SELECT COUNT(*) FROM PAGO p               WHERE NOT EXISTS (SELECT 1 FROM CONTRATO co        WHERE co.num_contrato     = p.num_contrato))      FROM dual UNION ALL
    SELECT 'DEVOLUCION -> CONTRATO',                                 (SELECT COUNT(*) FROM DEVOLUCION dv        WHERE NOT EXISTS (SELECT 1 FROM CONTRATO co        WHERE co.num_contrato     = dv.num_contrato))     FROM dual UNION ALL
    SELECT 'DEVOLUCION -> EMPLEADO',                                 (SELECT COUNT(*) FROM DEVOLUCION dv        WHERE NOT EXISTS (SELECT 1 FROM EMPLEADO e         WHERE e.cod_empleado      = dv.cod_empleado))     FROM dual UNION ALL
    SELECT 'DETALLE_DEVOLUCION -> DEVOLUCION',                       (SELECT COUNT(*) FROM DETALLE_DEVOLUCION dd WHERE NOT EXISTS (SELECT 1 FROM DEVOLUCION dv     WHERE dv.cod_devolucion   = dd.cod_devolucion))   FROM dual UNION ALL
    SELECT 'DETALLE_DEVOLUCION -> UNIDAD_MAQUINARIA',                (SELECT COUNT(*) FROM DETALLE_DEVOLUCION dd WHERE NOT EXISTS (SELECT 1 FROM UNIDAD_MAQUINARIA u WHERE u.cod_unidad      = dd.cod_unidad))       FROM dual UNION ALL
    SELECT 'MANTENIMIENTO -> UNIDAD_MAQUINARIA',                     (SELECT COUNT(*) FROM MANTENIMIENTO mt     WHERE NOT EXISTS (SELECT 1 FROM UNIDAD_MAQUINARIA u WHERE u.cod_unidad       = mt.cod_unidad))       FROM dual UNION ALL
    SELECT 'MANTENIMIENTO -> EMPLEADO',                              (SELECT COUNT(*) FROM MANTENIMIENTO mt     WHERE NOT EXISTS (SELECT 1 FROM EMPLEADO e         WHERE e.cod_empleado      = mt.cod_empleado))     FROM dual UNION ALL
    SELECT 'MANTENIMIENTO -> DEVOLUCION (opcional)',                 (SELECT COUNT(*) FROM MANTENIMIENTO mt     WHERE mt.cod_devolucion IS NOT NULL AND NOT EXISTS (SELECT 1 FROM DEVOLUCION dv WHERE dv.cod_devolucion = mt.cod_devolucion)) FROM dual
);

-- =============================================================================
-- V4. COHERENCIA DE ESTADOS, ALQUILERES ACTIVOS Y MANTENIMIENTOS EN PROCESO
-- Resultado esperado: anomalias = 0 y estado = 'OK' en todas las reglas.
-- =============================================================================
SELECT regla_coherencia,
       anomalias,
       CASE WHEN anomalias = 0 THEN 'OK' ELSE 'ERROR' END AS estado
FROM (
    -- V4.1 Toda unidad en un contrato ACTIVO debe tener estado_operativo = 'ALQUILADA'
    SELECT 'V4.1 Unidades en contrato ACTIVO que NO estan ALQUILADA' AS regla_coherencia,
           (SELECT COUNT(*)
            FROM CONTRATO c
            JOIN DETALLE_CONTRATO dc ON dc.num_contrato = c.num_contrato
            JOIN UNIDAD_MAQUINARIA u ON u.cod_unidad    = dc.cod_unidad
            WHERE c.estado = 'ACTIVO'
              AND u.estado_operativo <> 'ALQUILADA') AS anomalias
    FROM dual
    UNION ALL
    -- V4.2 Toda unidad marcada ALQUILADA debe pertenecer a un contrato ACTIVO
    SELECT 'V4.2 Unidades marcadas ALQUILADA sin contrato ACTIVO',
           (SELECT COUNT(*)
            FROM UNIDAD_MAQUINARIA u
            WHERE u.estado_operativo = 'ALQUILADA'
              AND NOT EXISTS (
                  SELECT 1
                  FROM CONTRATO c
                  JOIN DETALLE_CONTRATO dc ON dc.num_contrato = c.num_contrato
                  WHERE c.estado = 'ACTIVO'
                    AND dc.cod_unidad = u.cod_unidad
              ))
    FROM dual
    UNION ALL
    -- V4.3 Ninguna unidad puede estar en dos contratos ACTIVO simultáneamente
    SELECT 'V4.3 Unidades en mas de un contrato ACTIVO simultaneo',
           (SELECT COUNT(*)
            FROM (
                SELECT dc.cod_unidad
                FROM CONTRATO c
                JOIN DETALLE_CONTRATO dc ON dc.num_contrato = c.num_contrato
                WHERE c.estado = 'ACTIVO'
                GROUP BY dc.cod_unidad
                HAVING COUNT(*) > 1
            ))
    FROM dual
    UNION ALL
    -- V4.4 Toda unidad con mantenimiento EN_PROCESO debe estar EN_MANTENIMIENTO
    SELECT 'V4.4 Unidades con mantenimiento EN_PROCESO que NO estan EN_MANTENIMIENTO',
           (SELECT COUNT(*)
            FROM MANTENIMIENTO m
            JOIN UNIDAD_MAQUINARIA u ON u.cod_unidad = m.cod_unidad
            WHERE m.estado = 'EN_PROCESO'
              AND u.estado_operativo <> 'EN_MANTENIMIENTO')
    FROM dual
    UNION ALL
    -- V4.5 Toda unidad EN_MANTENIMIENTO debe tener un mantenimiento EN_PROCESO
    SELECT 'V4.5 Unidades marcadas EN_MANTENIMIENTO sin mantenimiento EN_PROCESO',
           (SELECT COUNT(*)
            FROM UNIDAD_MAQUINARIA u
            WHERE u.estado_operativo = 'EN_MANTENIMIENTO'
              AND NOT EXISTS (
                  SELECT 1
                  FROM MANTENIMIENTO m
                  WHERE m.cod_unidad = u.cod_unidad
                    AND m.estado = 'EN_PROCESO'
              ))
    FROM dual
    UNION ALL
    -- V4.6 Ninguna unidad puede tener dos mantenimientos EN_PROCESO a la vez
    SELECT 'V4.6 Unidades con mas de un mantenimiento EN_PROCESO simultaneo',
           (SELECT COUNT(*)
            FROM (
                SELECT cod_unidad
                FROM MANTENIMIENTO
                WHERE estado = 'EN_PROCESO'
                GROUP BY cod_unidad
                HAVING COUNT(*) > 1
            ))
    FROM dual
    UNION ALL
    -- V4.7 Todo contrato FINALIZADO debe tener devolución registrada
    SELECT 'V4.7 Contratos FINALIZADO sin devolucion registrada',
           (SELECT COUNT(*)
            FROM CONTRATO c
            WHERE c.estado = 'FINALIZADO'
              AND NOT EXISTS (SELECT 1 FROM DEVOLUCION d WHERE d.num_contrato = c.num_contrato))
    FROM dual
    UNION ALL
    -- V4.8 Ningún contrato ACTIVO o ANULADO debe tener devolución registrada
    SELECT 'V4.8 Contratos ACTIVO o ANULADO con devolucion registrada',
           (SELECT COUNT(*)
            FROM CONTRATO c
            JOIN DEVOLUCION d ON d.num_contrato = c.num_contrato
            WHERE c.estado IN ('ACTIVO', 'ANULADO'))
    FROM dual
    UNION ALL
    -- V4.9 Toda unidad devuelta DANADA debe tener su mantenimiento CORRECTIVO asociado
    SELECT 'V4.9 Unidades devueltas DANADA sin mantenimiento CORRECTIVO asociado',
           (SELECT COUNT(*)
            FROM DETALLE_DEVOLUCION dd
            WHERE dd.condicion = 'DANADA'
              AND NOT EXISTS (
                  SELECT 1
                  FROM MANTENIMIENTO m
                  WHERE m.cod_devolucion = dd.cod_devolucion
                    AND m.cod_unidad     = dd.cod_unidad
                    AND m.tipo           = 'CORRECTIVO'
              ))
    FROM dual
    UNION ALL
    -- V4.10 Toda unidad con mantenimiento COMPLETADO_SIN_EXITO debe quedar FUERA_DE_SERVICIO
    SELECT 'V4.10 Unidades con mantenimiento COMPLETADO_SIN_EXITO que NO estan FUERA_DE_SERVICIO',
           (SELECT COUNT(*)
            FROM MANTENIMIENTO m
            JOIN UNIDAD_MAQUINARIA u ON u.cod_unidad = m.cod_unidad
            WHERE m.estado = 'COMPLETADO_SIN_EXITO'
              AND u.estado_operativo <> 'FUERA_DE_SERVICIO')
    FROM dual
);

-- =============================================================================
-- V5. PAGOS DENTRO DEL IMPORTE CONTRATADO Y DEVOLUCIONES COMPLETAS
-- Regla de días contratados: GREATEST(1, fecha_prevista_devolucion - fecha_inicio)
-- Resultado esperado: anomalias = 0 y estado = 'OK' en todas las reglas.
-- =============================================================================
WITH importe_contrato AS (
    SELECT c.num_contrato,
           GREATEST(1, TRUNC(c.fecha_prevista_devolucion) - TRUNC(c.fecha_inicio)) * SUM(dc.tarifa_aplicada) AS importe_contratado
    FROM CONTRATO c
    JOIN DETALLE_CONTRATO dc ON dc.num_contrato = c.num_contrato
    WHERE c.estado <> 'ANULADO'
    GROUP BY c.num_contrato, c.fecha_inicio, c.fecha_prevista_devolucion
),
pagos_contrato AS (
    SELECT num_contrato, SUM(monto) AS total_pagado
    FROM PAGO
    GROUP BY num_contrato
)
SELECT regla_negocio,
       anomalias,
       CASE WHEN anomalias = 0 THEN 'OK' ELSE 'ERROR' END AS estado
FROM (
    -- V5.1 Pagos totales de un contrato no anulado nunca deben superar su importe contratado
    SELECT 'V5.1 Contratos no anulados con pagos superiores al importe contratado' AS regla_negocio,
           (SELECT COUNT(*)
            FROM importe_contrato ic
            JOIN pagos_contrato pc ON pc.num_contrato = ic.num_contrato
            WHERE pc.total_pagado > ic.importe_contratado) AS anomalias
    FROM dual
    UNION ALL
    -- V5.2 Ningún contrato ANULADO debe registrar pagos
    SELECT 'V5.2 Pagos asociados a contratos ANULADO',
           (SELECT COUNT(*)
            FROM PAGO p
            JOIN CONTRATO c ON c.num_contrato = p.num_contrato
            WHERE c.estado = 'ANULADO')
    FROM dual
    UNION ALL
    -- V5.3 Todo contrato no anulado debe tener al menos una unidad asignada
    SELECT 'V5.3 Contratos no anulados sin unidades en DETALLE_CONTRATO',
           (SELECT COUNT(*)
            FROM CONTRATO c
            WHERE c.estado <> 'ANULADO'
              AND NOT EXISTS (SELECT 1 FROM DETALLE_CONTRATO dc WHERE dc.num_contrato = c.num_contrato))
    FROM dual
    UNION ALL
    -- V5.4 Devoluciones completas (faltantes): toda unidad contratada debe figurar en DETALLE_DEVOLUCION
    SELECT 'V5.4 Unidades contratadas faltantes en DETALLE_DEVOLUCION',
           (SELECT COUNT(*)
            FROM DEVOLUCION d
            JOIN DETALLE_CONTRATO dc ON dc.num_contrato = d.num_contrato
            WHERE NOT EXISTS (
                SELECT 1
                FROM DETALLE_DEVOLUCION dd
                WHERE dd.cod_devolucion = d.cod_devolucion
                  AND dd.cod_unidad     = dc.cod_unidad
            ))
    FROM dual
    UNION ALL
    -- V5.5 Devoluciones completas (sobrantes): ninguna unidad devuelta puede estar fuera del contrato
    SELECT 'V5.5 Unidades devueltas sobrantes que no figuran en DETALLE_CONTRATO',
           (SELECT COUNT(*)
            FROM DEVOLUCION d
            JOIN DETALLE_DEVOLUCION dd ON dd.cod_devolucion = d.cod_devolucion
            WHERE NOT EXISTS (
                SELECT 1
                FROM DETALLE_CONTRATO dc
                WHERE dc.num_contrato = d.num_contrato
                  AND dc.cod_unidad   = dd.cod_unidad
            ))
    FROM dual
);
