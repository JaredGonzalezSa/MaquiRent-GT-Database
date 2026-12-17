-- =============================================================================
-- MaquiRent GT - Fase 2
-- Consulta 04 Disponibilidad por sucursal
-- Enunciado
--   Mostrar codigo y nombre de cada sucursal junto con el total de unidades
--   y las cantidades disponibles alquiladas en mantenimiento y fuera de servicio
--   Incluir las sucursales que no tienen unidades
--
-- Explicacion
--   Se relacionan SUCURSAL y UNIDAD_MAQUINARIA usando LEFT JOIN
--   para conservar las sucursales sin unidades
--   COUNT obtiene el total de unidades y SUM con CASE cuenta cada estado
--   Se agrupa por sucursal y se ordena por nombre y codigo de sucursal

SELECT
    sucursal.cod_sucursal AS codigo_sucursal,
    sucursal.nombre AS sucursal,
    COUNT(unidad.cod_unidad) AS total_unidades,
    SUM(
        CASE WHEN unidad.estado_operativo = 'DISPONIBLE'
            THEN 1 ELSE 0 END
    ) AS disponibles,
    SUM(
        CASE WHEN unidad.estado_operativo = 'ALQUILADA'
            THEN 1 ELSE 0 END
    ) AS alquiladas,
    SUM(
        CASE WHEN unidad.estado_operativo = 'EN_MANTENIMIENTO'
            THEN 1 ELSE 0 END
    ) AS en_mantenimiento,
    SUM(
        CASE WHEN unidad.estado_operativo = 'FUERA_DE_SERVICIO'
            THEN 1 ELSE 0 END
    ) AS fuera_de_servicio
FROM SUCURSAL sucursal
LEFT JOIN UNIDAD_MAQUINARIA unidad
    ON unidad.cod_sucursal = sucursal.cod_sucursal
GROUP BY
    sucursal.cod_sucursal,
    sucursal.nombre
ORDER BY
    sucursal.nombre,
    sucursal.cod_sucursal;