-- =============================================================================
-- MaquiRent GT - Fase 2
-- Consulta 02 Alquileres activos y vencidos
-- Enunciado
--   Mostrar numero de contrato cliente fecha prevista de devolucion
--   dias de retraso y condicion de los contratos activos
--   Los dias de retraso deben ser cero si el contrato aun no vence
--
-- Explicacion
--   Se relacionan CONTRATO y CLIENTE para mostrar los datos del alquiler
--   Se calcula el retraso tomando como fecha de corte el 30 de noviembre de 2026
--   GREATEST evita que los dias de retraso sean negativos
--   CASE indica si el contrato esta vencido o dentro del plazo
--   Se ordena por fecha prevista de devolucion y numero de contrato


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