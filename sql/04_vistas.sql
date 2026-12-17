-- =============================================================================
-- MaquiRent GT — Fase 2
-- Archivo: 04_vistas.sql
-- Enunciado:
--   "Vistas. Crear tres vistas a partir de los reportes 04, 05 y 10, con los
--    nombres vw_disponibilidad_sucursal, vw_equipos_mayor_demanda y
--    vw_saldos_pendientes. El orden solicitado se aplicará al consultar las
--    vistas, no a su definición. Las vistas se reutilizarán en la Fase 3 con
--    los datos vigentes."
-- Motor: Oracle Database 26ai Free
-- =============================================================================

-- =============================================================================
-- 1. Vista vw_disponibilidad_sucursal (basada en Consulta 04)
--    Sin ORDER BY en la definición. Incluye sucursales sin unidades.
-- =============================================================================
CREATE OR REPLACE VIEW vw_disponibilidad_sucursal AS
SELECT
    sucursal.cod_sucursal AS codigo_sucursal,
    sucursal.nombre       AS sucursal,
    COUNT(unidad.cod_unidad) AS total_unidades,
    SUM(CASE WHEN unidad.estado_operativo = 'DISPONIBLE'        THEN 1 ELSE 0 END) AS disponibles,
    SUM(CASE WHEN unidad.estado_operativo = 'ALQUILADA'         THEN 1 ELSE 0 END) AS alquiladas,
    SUM(CASE WHEN unidad.estado_operativo = 'EN_MANTENIMIENTO'  THEN 1 ELSE 0 END) AS en_mantenimiento,
    SUM(CASE WHEN unidad.estado_operativo = 'FUERA_DE_SERVICIO' THEN 1 ELSE 0 END) AS fuera_de_servicio
FROM SUCURSAL sucursal
LEFT JOIN UNIDAD_MAQUINARIA unidad
    ON unidad.cod_sucursal = sucursal.cod_sucursal
GROUP BY
    sucursal.cod_sucursal,
    sucursal.nombre;

-- =============================================================================
-- 2. Vista vw_equipos_mayor_demanda (basada en Consulta 05)
--    Sin ORDER BY en la definición. Excluye contratos anulados y modelos sin demanda.
-- =============================================================================
CREATE OR REPLACE VIEW vw_equipos_mayor_demanda AS
SELECT
    m.cod_modelo                     AS cod_modelo,
    m.nombre                         AS nombre_modelo,
    cat.nombre                       AS categoria,
    ma.nombre                        AS marca,
    COUNT(DISTINCT c.num_contrato)   AS total_contratos,
    COUNT(*)                         AS total_asignaciones,
    SUM(
        GREATEST(
            1,
            TRUNC(c.fecha_prevista_devolucion) - TRUNC(c.fecha_inicio)
        )
    )                                AS dias_acumulados
FROM CONTRATO c
INNER JOIN DETALLE_CONTRATO dc
    ON c.num_contrato = dc.num_contrato
INNER JOIN UNIDAD_MAQUINARIA u
    ON dc.cod_unidad = u.cod_unidad
INNER JOIN MODELO m
    ON u.cod_modelo = m.cod_modelo
INNER JOIN CATEGORIA cat
    ON m.id_categoria = cat.id_categoria
INNER JOIN MARCA ma
    ON m.id_marca = ma.id_marca
WHERE c.estado <> 'ANULADO'
GROUP BY
    m.cod_modelo,
    m.nombre,
    cat.nombre,
    ma.nombre;

-- =============================================================================
-- 3. Vista vw_saldos_pendientes (basada en Consulta 10)
--    Sin ORDER BY en la definición. Excluye anulados, incluye contratos sin pagos
--    y muestra únicamente saldos mayores que cero.
-- =============================================================================
CREATE OR REPLACE VIEW vw_saldos_pendientes AS
WITH importe_contrato AS (
    SELECT c.num_contrato,
           c.cod_cliente,
           c.estado,
           ROUND(
               GREATEST(1, TRUNC(c.fecha_prevista_devolucion) - TRUNC(c.fecha_inicio))
               * SUM(dc.tarifa_aplicada),
               2
           ) AS importe_contratado
    FROM CONTRATO c
    JOIN DETALLE_CONTRATO dc
        ON dc.num_contrato = c.num_contrato
    WHERE c.estado <> 'ANULADO'
    GROUP BY c.num_contrato,
             c.cod_cliente,
             c.estado,
             c.fecha_inicio,
             c.fecha_prevista_devolucion
),
pagos_contrato AS (
    SELECT num_contrato,
           ROUND(SUM(monto), 2) AS total_abonado
    FROM PAGO
    GROUP BY num_contrato
)
SELECT ic.num_contrato                                            AS numero_contrato,
       cl.nombre_razon_social                                     AS cliente,
       ic.estado                                                  AS estado,
       ic.importe_contratado                                      AS importe_contratado,
       NVL(pc.total_abonado, 0)                                   AS total_abonado,
       ROUND(ic.importe_contratado - NVL(pc.total_abonado, 0), 2) AS saldo_pendiente
FROM importe_contrato ic
JOIN CLIENTE cl
    ON cl.cod_cliente = ic.cod_cliente
LEFT JOIN pagos_contrato pc
    ON pc.num_contrato = ic.num_contrato
WHERE (ic.importe_contratado - NVL(pc.total_abonado, 0)) > 0;

-- =============================================================================
-- COMPROBACIÓN DE VISTAS (El ORDER BY se aplica al consultar las vistas)
-- =============================================================================

-- Verificar que las 3 vistas existen y están válidas en el diccionario de datos
SELECT view_name, text_length
FROM user_views
WHERE view_name IN (
    'VW_DISPONIBILIDAD_SUCURSAL',
    'VW_EQUIPOS_MAYOR_DEMANDA',
    'VW_SALDOS_PENDIENTES'
)
ORDER BY view_name;

-- Comprobación 1: vw_disponibilidad_sucursal (esperado: 8 filas, coincide con Consulta 04)
SELECT *
FROM vw_disponibilidad_sucursal
ORDER BY sucursal ASC, TO_NUMBER(codigo_sucursal) ASC;

-- Comprobación 2: vw_equipos_mayor_demanda (esperado: 17 filas, coincide con Consulta 05)
SELECT *
FROM vw_equipos_mayor_demanda
ORDER BY total_asignaciones DESC, TO_NUMBER(cod_modelo) ASC;

-- Comprobación 3: vw_saldos_pendientes (esperado: 85 filas, coincide con Consulta 10)
SELECT *
FROM vw_saldos_pendientes
ORDER BY saldo_pendiente DESC, TO_NUMBER(numero_contrato) ASC;
