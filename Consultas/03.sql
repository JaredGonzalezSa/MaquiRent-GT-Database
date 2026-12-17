-- ============================================================
-- Consulta 03: Duracion de alquileres
-- Proyecto MaquiRent GT - Fase 2
-- ============================================================
-- Muestra la duracion prevista de los contratos no anulados
-- y los clasifica en corto, medio o largo.
-- ============================================================

WITH duracion_contratos AS (
    SELECT
        c.num_contrato,
        c.fecha_inicio,
        c.fecha_prevista_devolucion,
        GREATEST(
            1,
            TRUNC(c.fecha_prevista_devolucion)
            - TRUNC(c.fecha_inicio)
        ) AS dias_contratados
    FROM contrato c
    WHERE c.estado <> 'ANULADO'
)
SELECT
    num_contrato,
    fecha_inicio,
    fecha_prevista_devolucion,
    dias_contratados,
    CASE
        WHEN dias_contratados <= 3 THEN 'CORTO'
        WHEN dias_contratados <= 7 THEN 'MEDIO'
        ELSE 'LARGO'
    END AS clasificacion
FROM duracion_contratos
ORDER BY TO_NUMBER(num_contrato);