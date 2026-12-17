-- Consulta 06 Ingresos mensuales
-- Sumar los pagos por sucursal y mes excluyendo contratos anulados

SELECT
    sucursal.nombre AS sucursal,
    EXTRACT(YEAR FROM pago.fecha_pago) AS anio,
    EXTRACT(MONTH FROM pago.fecha_pago) AS mes,
    COUNT(*) AS cantidad_pagos,
    SUM(pago.monto) AS total_recibido_quetzales
FROM PAGO pago
JOIN CONTRATO contrato
    ON contrato.num_contrato = pago.num_contrato
JOIN EMPLEADO empleado
    ON empleado.cod_empleado = contrato.cod_empleado
JOIN SUCURSAL sucursal
    ON sucursal.cod_sucursal = empleado.cod_sucursal
WHERE contrato.estado <> 'ANULADO'
    AND pago.fecha_pago < DATE '2026-12-01'
GROUP BY
    sucursal.cod_sucursal,
    sucursal.nombre,
    EXTRACT(YEAR FROM pago.fecha_pago),
    EXTRACT(MONTH FROM pago.fecha_pago)
ORDER BY
    sucursal.nombre,
    anio,
    mes;