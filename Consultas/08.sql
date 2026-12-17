
-- ============================================================
-- Consulta 08: Costos de mantenimiento
-- Proyecto MaquiRent GT - Fase 2
-- ============================================================
-- Muestra la cantidad de intervenciones completadas y su
-- costo total por categoria de maquinaria.
-- Incluye mantenimientos con exito y sin exito.
-- Incluye categorias sin intervenciones con valores en cero.
-- ============================================================

WITH costos_mantenimiento AS (
    SELECT
        m.id_categoria,
        COUNT(mt.cod_mantenimiento) AS total_intervenciones,
        SUM(mt.costo) AS costo_total
    FROM mantenimiento mt
    INNER JOIN unidad_maquinaria u
        ON mt.cod_unidad = u.cod_unidad
    INNER JOIN modelo m
        ON u.cod_modelo = m.cod_modelo
    WHERE mt.estado IN (
        'COMPLETADO_EXITO',
        'COMPLETADO_SIN_EXITO'
    )
    GROUP BY
        m.id_categoria
)
SELECT
    cat.nombre AS categoria,
    NVL(cm.total_intervenciones, 0) AS total_intervenciones,
    NVL(cm.costo_total, 0) AS costo_total
FROM categoria cat
LEFT JOIN costos_mantenimiento cm
    ON cat.id_categoria = cm.id_categoria
ORDER BY
    costo_total DESC,
    cat.nombre ASC;
