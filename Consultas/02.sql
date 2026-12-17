-- Consulta 02 Alquileres activos y vencidos
-- Revisar el retraso de los contratos activos al 30 de noviembre de 2026

SELECT
    contrato.num_contrato AS numero_contrato,
    cliente.nombre_razon_social AS cliente,
    contrato.fecha_prevista_devolucion AS fecha_prevista_devolucion,
    GREATEST(
        0,
        DATE '2026-11-30' - TRUNC(contrato.fecha_prevista_devolucion)
    ) AS dias_retraso,
    CASE
        WHEN TRUNC(contrato.fecha_prevista_devolucion) < DATE '2026-11-30'
            THEN 'VENCIDO'
        ELSE 'DENTRO DEL PLAZO'
    END AS condicion
FROM CONTRATO contrato
JOIN CLIENTE cliente
    ON cliente.cod_cliente = contrato.cod_cliente
WHERE contrato.estado = 'ACTIVO'
ORDER BY
    contrato.fecha_prevista_devolucion,
    contrato.num_contrato;