
-- ============================================================
-- Consulta 07: Desempeno de empleados
-- Proyecto MaquiRent GT - Fase 2
-- ============================================================
-- Muestra la cantidad de contratos y el monto total contratado
-- por empleado, excluyendo los contratos anulados.
-- Incluye empleados sin contratos con valores en cero.
-- ============================================================

WITH importe_contratos AS (
    SELECT
        c.num_contrato,
        c.cod_empleado,
        GREATEST(
            1,
            TRUNC(c.fecha_prevista_devolucion)
            - TRUNC(c.fecha_inicio)
        ) * SUM(dc.tarifa_aplicada) AS importe_contratado
    FROM contrato c
    INNER JOIN detalle_contrato dc
        ON c.num_contrato = dc.num_contrato
    WHERE c.estado <> 'ANULADO'
    GROUP BY
        c.num_contrato,
        c.cod_empleado,
        c.fecha_inicio,
        c.fecha_prevista_devolucion
),
desempeno_empleados AS (
    SELECT
        cod_empleado,
        COUNT(*) AS total_contratos,
        SUM(importe_contratado) AS monto_total_contratado
    FROM importe_contratos
    GROUP BY cod_empleado
)
SELECT
    e.cod_empleado,
    e.nombre AS nombre_empleado,
    ca.nombre AS cargo,
    s.nombre AS sucursal,
    NVL(de.total_contratos, 0) AS total_contratos,
    NVL(de.monto_total_contratado, 0) AS monto_total_contratado
FROM empleado e
INNER JOIN cargo ca
    ON e.cod_cargo = ca.cod_cargo
INNER JOIN sucursal s
    ON e.cod_sucursal = s.cod_sucursal
LEFT JOIN desempeno_empleados de
    ON e.cod_empleado = de.cod_empleado
ORDER BY
    monto_total_contratado DESC,
    e.cod_empleado ASC;
