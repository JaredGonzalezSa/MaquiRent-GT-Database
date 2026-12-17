-- =============================================================================
-- MaquiRent GT - Fase 2
-- Consulta 01 Directorio de maquinaria
-- Enunciado
--   Listar las unidades disponibles con codigo numero de serie modelo
--   marca categoria sucursal y tarifa diaria vigente
--   Ordenar por sucursal categoria y codigo de unidad
--
-- Explicacion
--   Se parte de UNIDAD_MAQUINARIA y se relaciona con MODELO para obtener
--   el nombre del modelo y su tarifa diaria vigente
--   Desde MODELO se relacionan MARCA y CATEGORIA para completar los datos
--   Tambien se relaciona SUCURSAL para mostrar donde se encuentra cada unidad
--   Se muestran solamente las unidades con estado DISPONIBLE
--   El resultado se ordena por sucursal categoria y codigo de unidad
--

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