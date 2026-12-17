-- =============================================================================
-- MaquiRent GT — Fase 2
-- Consulta 11: Demanda superior al promedio
-- Enunciado:
--   "11. Demanda superior al promedio. Mostrar código y nombre del modelo,
--    categoría, cantidad de asignaciones a contratos no anulados y promedio
--    de asignaciones por modelo de su categoría. Incluir en el cálculo del
--    promedio los modelos sin alquileres, mostrar solo los que superen dicho
--    promedio."
-- Requisito técnico: Uso obligatorio de subconsulta.
-- Motor: Oracle Database 26ai Free
-- =============================================================================

WITH asignaciones_modelo AS (
    SELECT m.cod_modelo,
           m.nombre                 AS modelo,
           m.id_categoria,
           ca.nombre                AS categoria,
           COUNT(asig.num_contrato) AS asignaciones
    FROM MODELO m
    JOIN CATEGORIA ca
        ON ca.id_categoria = m.id_categoria
    LEFT JOIN UNIDAD_MAQUINARIA u
        ON u.cod_modelo = m.cod_modelo
    LEFT JOIN (
        SELECT dc.num_contrato, dc.cod_unidad
        FROM DETALLE_CONTRATO dc
        JOIN CONTRATO c
            ON c.num_contrato = dc.num_contrato
        WHERE c.estado <> 'ANULADO'
    ) asig
        ON asig.cod_unidad = u.cod_unidad
    GROUP BY m.cod_modelo,
             m.nombre,
             m.id_categoria,
             ca.nombre
)
SELECT am.cod_modelo   AS codigo_modelo,
       am.modelo       AS nombre_modelo,
       am.categoria    AS categoria,
       am.asignaciones AS cantidad_asignaciones,
       ROUND(
           (SELECT AVG(am2.asignaciones)
            FROM asignaciones_modelo am2
            WHERE am2.id_categoria = am.id_categoria),
           2
       )               AS promedio_categoria
FROM asignaciones_modelo am
WHERE am.asignaciones > (
    SELECT AVG(am2.asignaciones)
    FROM asignaciones_modelo am2
    WHERE am2.id_categoria = am.id_categoria
)
ORDER BY am.categoria ASC,
         am.asignaciones DESC,
         TO_NUMBER(am.cod_modelo) ASC;
