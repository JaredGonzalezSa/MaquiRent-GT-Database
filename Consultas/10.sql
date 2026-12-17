-- =============================================================================
-- MaquiRent GT — Fase 2
-- Consulta 10: Saldos pendientes
-- Enunciado:
--   "10. Saldos pendientes. Mostrar número de contrato, cliente, estado,
--    importe contratado, total abonado y saldo pendiente. Incluir contratos
--    sin pagos, excluir anulados y mostrar únicamente saldos mayores que cero."
-- Base de la vista: vw_saldos_pendientes (sql/04_vistas.sql)
-- Motor: Oracle Database 26ai Free
-- =============================================================================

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
SELECT ic.num_contrato                                             AS numero_contrato,
       cl.nombre_razon_social                                      AS cliente,
       ic.estado                                                   AS estado,
       ic.importe_contratado                                       AS importe_contratado,
       NVL(pc.total_abonado, 0)                                    AS total_abonado,
       ROUND(ic.importe_contratado - NVL(pc.total_abonado, 0), 2)  AS saldo_pendiente
FROM importe_contrato ic
JOIN CLIENTE cl
    ON cl.cod_cliente = ic.cod_cliente
LEFT JOIN pagos_contrato pc
    ON pc.num_contrato = ic.num_contrato
WHERE (ic.importe_contratado - NVL(pc.total_abonado, 0)) > 0
ORDER BY saldo_pendiente DESC,
         TO_NUMBER(ic.num_contrato) ASC;
