
-- ============================================================
-- Consulta 05: Demanda de maquinaria
-- Proyecto MaquiRent GT - Fase 2
-- ============================================================
-- Muestra la demanda por modelo, contabilizando contratos
-- distintos, asignaciones de unidades y dias acumulados.
-- Excluye los contratos anulados y los modelos sin demanda.
-- ============================================================

SELECT
    m.cod_modelo,
    m.nombre AS nombre_modelo,
    cat.nombre AS categoria,
    ma.nombre AS marca,
    COUNT(DISTINCT c.num_contrato) AS total_contratos,
    COUNT(*) AS total_asignaciones,
    SUM(
        GREATEST(
            1,
            TRUNC(c.fecha_prevista_devolucion)
            - TRUNC(c.fecha_inicio)
        )
    ) AS dias_acumulados
FROM contrato c
INNER JOIN detalle_contrato dc
    ON c.num_contrato = dc.num_contrato
INNER JOIN unidad_maquinaria u
    ON dc.cod_unidad = u.cod_unidad
INNER JOIN modelo m
    ON u.cod_modelo = m.cod_modelo
INNER JOIN categoria cat
    ON m.id_categoria = cat.id_categoria
INNER JOIN marca ma
    ON m.id_marca = ma.id_marca
WHERE c.estado <> 'ANULADO'
GROUP BY
    m.cod_modelo,
    m.nombre,
    cat.nombre,
    ma.nombre
ORDER BY
    total_asignaciones DESC,
    m.cod_modelo ASC;
