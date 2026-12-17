
-- ============================================================
-- Consulta 12: Registros sin actividad
-- Proyecto MaquiRent GT - Fase 2
-- ============================================================
-- Identifica clientes sin contratos no anulados y unidades
-- que nunca fueron asignadas a contratos no anulados.
-- Utiliza MINUS y UNION ALL como operaciones de conjuntos.
-- ============================================================

WITH clientes_sin_actividad AS (
    SELECT cod_cliente
    FROM cliente

    MINUS

    SELECT cod_cliente
    FROM contrato
    WHERE estado <> 'ANULADO'
),
unidades_sin_actividad AS (
    SELECT cod_unidad
    FROM unidad_maquinaria

    MINUS

    SELECT dc.cod_unidad
    FROM detalle_contrato dc
    INNER JOIN contrato c
        ON dc.num_contrato = c.num_contrato
    WHERE c.estado <> 'ANULADO'
)
SELECT
    'CLIENTE' AS tipo,
    cl.cod_cliente AS codigo,
    cl.nombre_razon_social AS nombre
FROM clientes_sin_actividad csa
INNER JOIN cliente cl
    ON csa.cod_cliente = cl.cod_cliente

UNION ALL

SELECT
    'UNIDAD' AS tipo,
    u.cod_unidad AS codigo,
    m.nombre AS nombre
FROM unidades_sin_actividad usa
INNER JOIN unidad_maquinaria u
    ON usa.cod_unidad = u.cod_unidad
INNER JOIN modelo m
    ON u.cod_modelo = m.cod_modelo

ORDER BY tipo, codigo;
