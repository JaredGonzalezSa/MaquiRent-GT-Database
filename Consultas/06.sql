-- =============================================================================
-- MaquiRent GT - Fase 2
-- Consulta 06 Ingresos mensuales
-- Enunciado
--   Mostrar sucursal anio mes cantidad de pagos y total recibido en quetzales
--   segun la fecha del pago excluyendo contratos anulados
--   Ordenar por sucursal anio y mes
--
-- Explicacion
--   Se relacionan PAGO CONTRATO EMPLEADO y SUCURSAL para ubicar cada ingreso
--   Se incluyen los pagos hasta el 30 de noviembre de 2026
--   EXTRACT obtiene el anio y el mes de cada pago
--   COUNT cuenta los pagos y SUM calcula el total recibido
--   Se agrupa por sucursal anio y mes y se ordena de la misma manera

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