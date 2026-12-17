-- Consulta 01 Directorio de maquinaria
-- Mostrar las unidades disponibles con sus datos y tarifa vigente

SELECT
    unidad.cod_unidad AS codigo_unidad,
    unidad.num_serie AS numero_serie,
    modelo.nombre AS modelo,
    marca.nombre AS marca,
    categoria.nombre AS categoria,
    sucursal.nombre AS sucursal,
    modelo.tarifa_diaria AS tarifa_diaria_vigente
FROM UNIDAD_MAQUINARIA unidad
JOIN MODELO modelo
    ON modelo.cod_modelo = unidad.cod_modelo
JOIN MARCA marca
    ON marca.id_marca = modelo.id_marca
JOIN CATEGORIA categoria
    ON categoria.id_categoria = modelo.id_categoria
JOIN SUCURSAL sucursal
    ON sucursal.cod_sucursal = unidad.cod_sucursal
WHERE unidad.estado_operativo = 'DISPONIBLE'
ORDER BY
    sucursal.nombre,
    categoria.nombre,
    unidad.cod_unidad;