-- =============================================================================
-- MaquiRent GT - Fase 2
-- Consulta 09 Historial por cliente
-- Enunciado
--   Mostrar cliente numero de contrato sucursal fechas de inicio
--   devolucion prevista y real estado e importe contratado
--   Excluir anulados y conservar contratos sin devolucion registrada
--
-- Explicacion
--   Se relacionan CONTRATO CLIENTE EMPLEADO y SUCURSAL para mostrar el historial
--   Una subconsulta calcula el importe con los dias contratados
--   y la suma de las tarifas historicas de las unidades
--   GREATEST asegura que se cobre al menos un dia
--   LEFT JOIN conserva los contratos que aun no tienen devolucion
--   Se ordena por cliente fecha de inicio y numero de contrato

SELECT
    cliente.nombre_razon_social AS cliente,
    contrato.num_contrato AS numero_contrato,
    sucursal.nombre AS sucursal,
    contrato.fecha_inicio AS fecha_inicio,
    contrato.fecha_prevista_devolucion AS fecha_prevista_devolucion,
    devolucion.fecha_devolucion AS fecha_real_devolucion,
    contrato.estado AS estado,
    importe.importe_contratado AS importe_contratado
FROM CONTRATO contrato
JOIN CLIENTE cliente
    ON cliente.cod_cliente = contrato.cod_cliente
JOIN EMPLEADO empleado
    ON empleado.cod_empleado = contrato.cod_empleado
JOIN SUCURSAL sucursal
    ON sucursal.cod_sucursal = empleado.cod_sucursal
JOIN (
    -- Calcular el importe usando los dias y las tarifas historicas

    SELECT
        contrato.num_contrato,
        GREATEST(
            1,
            TRUNC(contrato.fecha_prevista_devolucion)
                - TRUNC(contrato.fecha_inicio)
        ) * SUM(detalle.tarifa_aplicada) AS importe_contratado
    FROM CONTRATO contrato
    JOIN DETALLE_CONTRATO detalle
        ON detalle.num_contrato = contrato.num_contrato
    GROUP BY
        contrato.num_contrato,
        contrato.fecha_inicio,
        contrato.fecha_prevista_devolucion
) importe
    ON importe.num_contrato = contrato.num_contrato
LEFT JOIN DEVOLUCION devolucion
    ON devolucion.num_contrato = contrato.num_contrato
WHERE contrato.estado <> 'ANULADO'
ORDER BY
    cliente.nombre_razon_social,
    cliente.cod_cliente,
    contrato.fecha_inicio,
    contrato.num_contrato;