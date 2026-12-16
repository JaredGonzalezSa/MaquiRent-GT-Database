# Manual Técnico — Fase 2: MaquiRent GT

**Universidad de San Carlos de Guatemala**  
Facultad de Ingeniería — Escuela de Ciencias y Sistemas  
**Curso:** 0774 Sistemas de Bases de Datos 1 · Sección N  
**Período:** Escuela de Vacaciones, diciembre 2026  
**Docente:** Ing. Mildred Madai Caballeros Morales  
**Tutor Académico:** Diego Guevara  
**Grupo:** 14 (`SBD1_G14_2V2026`)

| Carné | Integrante | Aportes en Fase 2 |
| :---: | :--- | :--- |
| 202500177 | Carlos Alfonzo Jared González Sagastume | Auditoría de CSVs, carga histórica con tablas `stg_*`, scripts `02a_staging.sql`, `02b_diagnostico_staging.sql`, `02_carga.sql` y `03_validacion.sql` (V1–V5), consultas 10 y 11, vistas (`04_vistas.sql`) e integración final. |
| 202503934 | Diego Enrique Flores Ruiz | Consultas 01, 02, 04, 06 y 09, validación cruzada de reportes y evidencias de ejecución. |
| 202506978 | Cesar Emmanuel Cipriano López | Consultas 03, 05, 07, 08 y 12, validación cruzada de reportes y evidencias de ejecución. |

---

## 1. Revisión de Fase 1 y Estado del Esquema

Durante la revisión y defensa de la Fase 1 no se solicitaron modificaciones estructurales sobre el modelo de 17 tablas en 3FN. Al auditar los 15 archivos CSV históricos de la Fase 2 contra el script `sql/01_ddl.sql`, se comprobó compatibilidad estructural completa:

* Las 17 tablas y 63 restricciones declarativas de `01_ddl.sql` permanecen vigentes sin alteraciones, al igual que el diccionario de datos (`Diccionario.pdf`) y los diagramas editables de `Modelo/`.
* En el archivo `10_contrato.csv` se incluye el atributo `codigo_sucursal`. En lugar de asumir manualmente su coincidencia, al cargar `stg_contrato` y `stg_contrato_unidad` se ejecutan dos consultas SQL de comprobación contra `EMPLEADO` y `UNIDAD_MAQUINARIA`:

```sql
-- Comprobación 1: contratos cuya sucursal de origen difiere de la sucursal del empleado
SELECT COUNT(*) AS discrepancias_sucursal_empleado
FROM stg_contrato sc
JOIN EMPLEADO e ON e.cod_empleado = TRIM(sc.codigo_empleado)
WHERE TRIM(sc.codigo_sucursal) <> e.cod_sucursal;

-- Comprobación 2: unidades asignadas cuya sucursal difiere de la sucursal del contrato
SELECT COUNT(*) AS discrepancias_sucursal_unidad
FROM stg_contrato_unidad scu
JOIN stg_contrato sc ON TRIM(sc.numero_contrato) = TRIM(scu.numero_contrato)
JOIN UNIDAD_MAQUINARIA u ON u.num_serie = TRIM(scu.numero_serie)
WHERE TRIM(sc.codigo_sucursal) <> u.cod_sucursal;
```

Ambas consultas devuelven `0` discrepancias sobre la totalidad de los registros históricos, confirmando que la derivación de sucursal mediante `CONTRATO.cod_empleado → EMPLEADO.cod_sucursal` definida en Fase 1 preserva la integridad sin duplicar `cod_sucursal` en `CONTRATO`.

---

## 2. Preparación del Entorno y Orden de Ejecución

Para garantizar reproducibilidad desde un esquema vacío y evitar mezclar los datos de prueba de Fase 1 con los datos históricos de Fase 2, se creó el esquema limpio **`MAQUIRENT_F2`** en Oracle Database 26ai Free (`FREEPDB1`) y se ejecutó `sql/01_ddl.sql`, creando las 17 tablas sin errores.

![Figura 1. Creación de las 17 tablas del esquema MAQUIRENT_F2 desde cero](imagenes/04_fase2/01_ddl_f2.png)

### Orden oficial de ejecución de scripts

1. **`sql/01_ddl.sql`** — Crea las 17 tablas y sus restricciones declarativas en un esquema vacío.
2. **`sql/02a_staging.sql`** — Crea las tablas auxiliares (`stg_*`) para los archivos CSV que requieren desdoblamiento de entidades, normalización de dominios, resolución de claves por `numero_serie` o dependencia posterior a una tabla cargada desde staging.
3. **Importación de archivos CSV (`data/`)** — Carga desde Oracle SQL Developer (`UTF8`, delimitador `,`, cabecera activada, `Coincidir por: Posición` debido a la marca BOM UTF-8 presente en los 15 archivos) hacia las tablas directas y hacia las tablas `stg_*`.
4. **`sql/02b_diagnostico_staging.sql`** — Ejecuta consultas de integridad previa sobre las tablas `stg_*` (duplicados de claves, nulos en campos obligatorios, dominios válidos y referencias huérfanas) antes de insertar en el modelo definitivo.
5. **`sql/02_carga.sql`** — Ejecuta las transformaciones SQL y migra los registros desde las tablas `stg_*` hacia las tablas definitivas en orden estricto de dependencia referencial (ejecutable en una sola corrida).
6. **`sql/03_validacion.sql`** — Ejecuta las 5 validaciones obligatorias (`V1` a `V5`).
7. **`Consultas/01.sql` a `Consultas/12.sql`** — Ejecuta los 12 reportes solicitados con fecha de corte **30 de noviembre de 2026**.
8. **`sql/04_vistas.sql`** — Crea las tres vistas solicitadas (`vw_disponibilidad_sucursal`, `vw_equipos_mayor_demanda`, `vw_saldos_pendientes`) y comprueba su equivalencia con los reportes 04, 05 y 10.

---

## 3. Procedimiento de Carga y Limpieza de Datos

### 3.1 Módulo 1 — Ubicación, Sucursales, Empleados y Clientes

* **Carga directa por asistente (sin transformación):**
  * `01_departamento.csv` → `DEPARTAMENTO` (**8 filas**).
  * `02_municipio.csv` → `MUNICIPIO` (**13 filas**).
  * `03_sucursal.csv` → `SUCURSAL` (**8 filas**).
* **Carga mediante staging + transformación SQL:**
  * `04_empleado.csv` → `stg_empleado` (32 filas): el archivo incluye el cargo como texto repetido en cada empleado. Se extrajeron los 4 cargos distintos mediante `SELECT DISTINCT TRIM(cargo)` numerados secuencialmente (`'1'` a `'4'`) con `TO_CHAR(ROW_NUMBER() OVER (ORDER BY nombre_cargo))` hacia `CARGO` (**4 filas**), y luego se cargó `EMPLEADO` (**32 filas**) enlazando `cod_cargo` vía `JOIN CARGO` y convirtiendo `fecha_contratacion` con `TO_DATE(..., 'YYYY-MM-DD')`.
  * `05_cliente.csv` → `stg_cliente` (60 filas): el archivo incluye `tipo_documento` como texto y `tipo_cliente` en minúsculas (`individual`/`empresa`). Se pobló `TIPO_DOCUMENTO` (**2 filas**: `'1'` DPI, `'2'` NIT) y se migró `CLIENTE` (**60 filas**) aplicando `UPPER(TRIM(tipo_cliente))` para cumplir `CHK_CLIENTE_TIPO`, `LOWER(TRIM(correo_electronico))` (conservando como `NULL` los 15 clientes sin correo) y `JOIN TIPO_DOCUMENTO`.

### 3.2 Módulo 2 — Catálogo y Unidades de Maquinaria

* **Carga directa por asistente (sin transformación):**
  * `06_categoria.csv` → `CATEGORIA` (**7 filas**).
  * `07_marca.csv` → `MARCA` (**8 filas**).
  * `08_modelo.csv` → `MODELO` (**19 filas**).
* **Carga mediante staging + transformación SQL:**
  * `09_unidad_maquinaria.csv` → `stg_unidad_maquinaria` (84 filas): la columna `estado_operativo` viene en minúsculas y con espacios (`disponible`, `alquilada`, `en mantenimiento`, `fuera de servicio`). Tras comprobar en `02b_diagnostico_staging.sql` ausencia de duplicados en `codigo_unidad`/`numero_serie` y de referencias huérfanas hacia `MODELO` y `SUCURSAL`, se migró hacia `UNIDAD_MAQUINARIA` (**84 filas**) aplicando `REPLACE(UPPER(TRIM(estado_operativo)), ' ', '_')` y `TO_DATE(TRIM(fecha_adquisicion), 'YYYY-MM-DD')`.

### 3.3 Diagnóstico previo de integridad en staging (`sql/02b_diagnostico_staging.sql`)

Antes de ejecutar cualquier `INSERT` hacia las tablas definitivas, se verifica la integridad de cada tabla `stg_*` mediante `sql/02b_diagnostico_staging.sql` (duplicados de claves primarias/únicas con `GROUP BY ... HAVING COUNT(*) > 1`, valores fuera de dominio `CHECK`, nulos en atributos obligatorios y referencias huérfanas con `NOT EXISTS`). A continuación se presentan las comprobaciones principales por bloque:

```sql
-- Módulo 1: Duplicados de código o correo en stg_empleado (esperado: 0 filas)
SELECT TRIM(codigo_empleado) AS codigo_empleado, COUNT(*) AS repeticiones
FROM stg_empleado
GROUP BY TRIM(codigo_empleado)
HAVING COUNT(*) > 1;

-- Módulo 1: Referencias huérfanas en stg_empleado hacia SUCURSAL (esperado: 0 filas)
SELECT se.codigo_empleado, se.codigo_sucursal
FROM stg_empleado se
WHERE NOT EXISTS (
    SELECT 1 FROM SUCURSAL s WHERE s.cod_sucursal = TRIM(se.codigo_sucursal)
);

-- Módulo 1: Duplicados de documento de negocio en stg_cliente (esperado: 0 filas)
SELECT UPPER(TRIM(tipo_documento)) AS tipo_doc, TRIM(numero_documento) AS num_doc, COUNT(*) AS repeticiones
FROM stg_cliente
GROUP BY UPPER(TRIM(tipo_documento)), TRIM(numero_documento)
HAVING COUNT(*) > 1;

-- Módulo 2: Referencias huérfanas y dominios inválidos en stg_unidad_maquinaria (esperado: 0 filas)
SELECT su.codigo_unidad, su.codigo_modelo, su.codigo_sucursal
FROM stg_unidad_maquinaria su
WHERE NOT EXISTS (SELECT 1 FROM MODELO m   WHERE m.cod_modelo   = TRIM(su.codigo_modelo))
   OR NOT EXISTS (SELECT 1 FROM SUCURSAL s WHERE s.cod_sucursal = TRIM(su.codigo_sucursal));

SELECT codigo_unidad, estado_operativo
FROM stg_unidad_maquinaria
WHERE REPLACE(UPPER(TRIM(estado_operativo)), ' ', '_')
      NOT IN ('ALQUILADA', 'DISPONIBLE', 'EN_MANTENIMIENTO', 'FUERA_DE_SERVICIO')
   OR TRIM(estado_operativo) IS NULL;

-- Módulos 3 y 4: Referencias huérfanas por numero_serie en detalles (esperado: 0 filas)
SELECT scu.numero_contrato, scu.numero_serie
FROM stg_contrato_unidad scu
WHERE NOT EXISTS (SELECT 1 FROM stg_unidad_maquinaria su WHERE TRIM(su.numero_serie) = TRIM(scu.numero_serie));

SELECT sdu.codigo_devolucion, sdu.numero_serie
FROM stg_devolucion_unidad sdu
WHERE NOT EXISTS (SELECT 1 FROM stg_unidad_maquinaria su WHERE TRIM(su.numero_serie) = TRIM(sdu.numero_serie));

-- Módulos 3 y 4: Validación previa de reglas CHECK en stg_mantenimiento (esperado: 0 filas)
SELECT * FROM stg_mantenimiento
WHERE LOWER(TRIM(tipo)) NOT IN ('correctivo', 'preventivo')
   OR LOWER(TRIM(estado)) NOT IN ('completado satisfactoriamente', 'completado sin éxito', 'en proceso')
   OR (LOWER(TRIM(tipo)) = 'preventivo' AND TRIM(codigo_devolucion) IS NOT NULL)
   OR (LOWER(TRIM(estado)) = 'en proceso' AND (TRIM(fecha_finalizacion) IS NOT NULL OR TRIM(costo) IS NOT NULL))
   OR (LOWER(TRIM(estado)) <> 'en proceso' AND (TRIM(fecha_finalizacion) IS NULL OR TRIM(costo) IS NULL));
```

Todas las consultas de integridad de `sql/02b_diagnostico_staging.sql` devolvieron **0 anomalías** antes de iniciar la migración.

### 3.4 Módulos 3 y 4 — Contratos, Pagos, Devoluciones y Mantenimientos

Los 6 archivos operacionales (`10_contrato.csv` a `15_mantenimiento.csv`) se cargaron en tablas `stg_*` (`stg_contrato`, `stg_pago`, `stg_devolucion`, `stg_contrato_unidad`, `stg_devolucion_unidad` y `stg_mantenimiento`) para permitir la importación completa en una sola ronda y la ejecución íntegra de `sql/02_carga.sql` en una sola corrida:

* **`CONTRATO` (213 filas):** desde `stg_contrato`, convirtiendo fechas con `TO_DATE(..., 'YYYY-MM-DD')` y `UPPER(TRIM(estado))`. Se comprobó previamente en SQL (`02b_diagnostico_staging.sql`) que existen `0` discrepancias entre `stg_contrato.codigo_sucursal` y `EMPLEADO.cod_sucursal` / `UNIDAD_MAQUINARIA.cod_sucursal`.
* **`DETALLE_CONTRATO` (348 filas):** desde `stg_contrato_unidad`, resolviendo `cod_unidad` mediante `JOIN UNIDAD_MAQUINARIA u ON u.num_serie = TRIM(scu.numero_serie)` y convirtiendo `tarifa_aplicada` con `TO_NUMBER` bajo `NLS_NUMERIC_CHARACTERS = '.,'`.
* **`PAGO` (192 filas):** desde `stg_pago`, traduciendo `'transferencia bancaria'` → `'TRANSFERENCIA'` con `CASE` para ajustar longitud y dominio de `chk_metodo_pago`.
* **`DEVOLUCION` (180 filas):** desde `stg_devolucion`, convirtiendo `fecha_real_devolucion` a `DATE` y respetando la dependencia hacia `CONTRATO`.
* **`DETALLE_DEVOLUCION` (314 filas):** desde `stg_devolucion_unidad`, resolviendo `cod_unidad` vía `num_serie` y normalizando `condicion` (`'buena'` → `'BUENA'`, `'dañada'` → `'DANADA'`).
* **`MANTENIMIENTO` (59 filas):** desde `stg_mantenimiento`, normalizando `tipo` (`UPPER`) y `estado` mediante `CASE` (`'completado satisfactoriamente'` → `'COMPLETADO_EXITO'`, `'completado sin éxito'` → `'COMPLETADO_SIN_EXITO'`, `'en proceso'` → `'EN_PROCESO'`), y conservando en `NULL` los campos opcionales (`fecha_fin`, `costo`, `cod_devolucion`) cuando aplica.

![Figura 2. Diagnóstico SQL comprobando 0 discrepancias de sucursal entre contratos, empleados y unidades](imagenes/04_fase2/02_diagnostico_sucursal_contrato.png)

> **Nota sobre tablas auxiliares:** Las 9 tablas `stg_*` se conservan en el esquema `MAQUIRENT_F2` como respaldo auditable de los datos crudos de origen; no tienen llaves foráneas hacia las 17 tablas definitivas y pueden eliminarse en cualquier momento sin afectar el modelo.

---

## 4. Validaciones Posteriores a la Carga (`sql/03_validacion.sql`)

Una vez confirmada la carga de las 17 tablas mediante `COMMIT`, se ejecutaron las cinco validaciones obligatorias definidas en la rúbrica (`V1` a `V5`). Todas las comprobaciones finalizaron en estado **`OK`** con **`0` diferencias y `0` anomalías**.

### 4.1 V1 — Conciliación de conteos por bloque con el origen

Compara las filas cargadas en cada una de las 17 tablas definitivas contra el total de filas de los 15 archivos CSV de origen (incluyendo los dos catálogos derivados: `CARGO` con 4 filas y `TIPO_DOCUMENTO` con 2 filas).

```sql
SELECT bloque, tabla, filas_origen, filas_cargadas,
       (filas_cargadas - filas_origen) AS diferencia,
       CASE WHEN filas_cargadas = filas_origen THEN 'OK' ELSE 'DIFERENCIA' END AS estado
FROM (
    SELECT '01. Ubicación y sucursales' AS bloque, 'DEPARTAMENTO'       AS tabla,   8 AS filas_origen, (SELECT COUNT(*) FROM DEPARTAMENTO)       AS filas_cargadas FROM dual UNION ALL
    SELECT '01. Ubicación y sucursales',           'MUNICIPIO',                     13,                (SELECT COUNT(*) FROM MUNICIPIO)                            FROM dual UNION ALL
    SELECT '01. Ubicación y sucursales',           'SUCURSAL',                       8,                (SELECT COUNT(*) FROM SUCURSAL)                             FROM dual UNION ALL
    SELECT '02. Personal',                         'CARGO (derivado)',               4,                (SELECT COUNT(*) FROM CARGO)                                FROM dual UNION ALL
    SELECT '02. Personal',                         'EMPLEADO',                      32,                (SELECT COUNT(*) FROM EMPLEADO)                             FROM dual UNION ALL
    SELECT '03. Clientes',                         'TIPO_DOCUMENTO (derivado)',      2,                (SELECT COUNT(*) FROM TIPO_DOCUMENTO)                       FROM dual UNION ALL
    SELECT '03. Clientes',                         'CLIENTE',                       60,                (SELECT COUNT(*) FROM CLIENTE)                              FROM dual UNION ALL
    SELECT '04. Catálogo y maquinaria',            'CATEGORIA',                      7,                (SELECT COUNT(*) FROM CATEGORIA)                            FROM dual UNION ALL
    SELECT '04. Catálogo y maquinaria',            'MARCA',                          8,                (SELECT COUNT(*) FROM MARCA)                                FROM dual UNION ALL
    SELECT '04. Catálogo y maquinaria',            'MODELO',                        19,                (SELECT COUNT(*) FROM MODELO)                               FROM dual UNION ALL
    SELECT '04. Catálogo y maquinaria',            'UNIDAD_MAQUINARIA',             84,                (SELECT COUNT(*) FROM UNIDAD_MAQUINARIA)                    FROM dual UNION ALL
    SELECT '05. Contratos y pagos',                'CONTRATO',                     213,                (SELECT COUNT(*) FROM CONTRATO)                             FROM dual UNION ALL
    SELECT '05. Contratos y pagos',                'DETALLE_CONTRATO',             348,                (SELECT COUNT(*) FROM DETALLE_CONTRATO)                     FROM dual UNION ALL
    SELECT '05. Contratos y pagos',                'PAGO',                         192,                (SELECT COUNT(*) FROM PAGO)                                 FROM dual UNION ALL
    SELECT '06. Devoluciones y mantenimiento',     'DEVOLUCION',                   180,                (SELECT COUNT(*) FROM DEVOLUCION)                           FROM dual UNION ALL
    SELECT '06. Devoluciones y mantenimiento',     'DETALLE_DEVOLUCION',           314,                (SELECT COUNT(*) FROM DETALLE_DEVOLUCION)                   FROM dual UNION ALL
    SELECT '06. Devoluciones y mantenimiento',     'MANTENIMIENTO',                 59,                (SELECT COUNT(*) FROM MANTENIMIENTO)                        FROM dual
);
```

![Figura 3. Resultado de la validación V1 — Conciliación de conteos en las 17 tablas](imagenes/04_fase2/03_validacion_V1.png)

### 4.2 V2 — Ausencia de duplicados en identificadores de negocio

Verifica mediante `GROUP BY ... HAVING COUNT(*) > 1` que no existan valores repetidos en los 12 identificadores únicos de negocio (`nombre` en catálogos, `correo` de empleado, `(id_tipo_documento, num_documento)` en cliente, `num_serie` en unidad, `num_contrato` en devolución y claves compuestas de detalles).

```sql
-- Extracto representativo de V2 (el bloque completo de 12 reglas reside en sql/03_validacion.sql)
SELECT identificador_negocio, duplicados,
       CASE WHEN duplicados = 0 THEN 'OK' ELSE 'ERROR' END AS estado
FROM (
    SELECT 'EMPLEADO (correo)'                         AS identificador_negocio, (SELECT COUNT(*) FROM (SELECT correo FROM EMPLEADO GROUP BY correo HAVING COUNT(*) > 1))                                             AS duplicados FROM dual UNION ALL
    SELECT 'CLIENTE (id_tipo_documento, num_documento)',                         (SELECT COUNT(*) FROM (SELECT id_tipo_documento, num_documento FROM CLIENTE GROUP BY id_tipo_documento, num_documento HAVING COUNT(*) > 1)) FROM dual UNION ALL
    SELECT 'UNIDAD_MAQUINARIA (num_serie)',                                      (SELECT COUNT(*) FROM (SELECT num_serie FROM UNIDAD_MAQUINARIA GROUP BY num_serie HAVING COUNT(*) > 1))                             FROM dual UNION ALL
    SELECT 'DEVOLUCION (num_contrato)',                                          (SELECT COUNT(*) FROM (SELECT num_contrato FROM DEVOLUCION GROUP BY num_contrato HAVING COUNT(*) > 1))                               FROM dual UNION ALL
    SELECT 'DETALLE_CONTRATO (num_contrato, cod_unidad)',                        (SELECT COUNT(*) FROM (SELECT num_contrato, cod_unidad FROM DETALLE_CONTRATO GROUP BY num_contrato, cod_unidad HAVING COUNT(*) > 1)) FROM dual UNION ALL
    SELECT 'DETALLE_DEVOLUCION (cod_devolucion, cod_unidad)',                    (SELECT COUNT(*) FROM (SELECT cod_devolucion, cod_unidad FROM DETALLE_DEVOLUCION GROUP BY cod_devolucion, cod_unidad HAVING COUNT(*) > 1)) FROM dual
);
```

![Figura 4. Resultado de la validación V2 — Ausencia de duplicados en identificadores de negocio](imagenes/04_fase2/04_validacion_V2.png)

### 4.3 V3 — Ausencia de referencias huérfanas

Evalúa mediante `NOT EXISTS` las 21 relaciones referenciales del esquema (20 claves foráneas obligatorias y la referencia opcional `MANTENIMIENTO.cod_devolucion` cuando no es nula), confirmando `0` registros huérfanos.

```sql
-- Extracto representativo de V3 (las 21 relaciones FK completas residen en sql/03_validacion.sql)
SELECT relacion_fk, huerfanos,
       CASE WHEN huerfanos = 0 THEN 'OK' ELSE 'ERROR' END AS estado
FROM (
    SELECT 'UNIDAD_MAQUINARIA -> MODELO'             AS relacion_fk, (SELECT COUNT(*) FROM UNIDAD_MAQUINARIA u  WHERE NOT EXISTS (SELECT 1 FROM MODELO mo          WHERE mo.cod_modelo       = u.cod_modelo))        AS huerfanos FROM dual UNION ALL
    SELECT 'CONTRATO -> CLIENTE',                                    (SELECT COUNT(*) FROM CONTRATO co          WHERE NOT EXISTS (SELECT 1 FROM CLIENTE cl         WHERE cl.cod_cliente      = co.cod_cliente))      FROM dual UNION ALL
    SELECT 'DETALLE_CONTRATO -> UNIDAD_MAQUINARIA',                  (SELECT COUNT(*) FROM DETALLE_CONTRATO dc  WHERE NOT EXISTS (SELECT 1 FROM UNIDAD_MAQUINARIA u WHERE u.cod_unidad       = dc.cod_unidad))       FROM dual UNION ALL
    SELECT 'PAGO -> CONTRATO',                                       (SELECT COUNT(*) FROM PAGO p               WHERE NOT EXISTS (SELECT 1 FROM CONTRATO co        WHERE co.num_contrato     = p.num_contrato))      FROM dual UNION ALL
    SELECT 'DETALLE_DEVOLUCION -> DEVOLUCION',                       (SELECT COUNT(*) FROM DETALLE_DEVOLUCION dd WHERE NOT EXISTS (SELECT 1 FROM DEVOLUCION dv     WHERE dv.cod_devolucion   = dd.cod_devolucion))   FROM dual UNION ALL
    SELECT 'MANTENIMIENTO -> DEVOLUCION (opcional)',                 (SELECT COUNT(*) FROM MANTENIMIENTO mt     WHERE mt.cod_devolucion IS NOT NULL AND NOT EXISTS (SELECT 1 FROM DEVOLUCION dv WHERE dv.cod_devolucion = mt.cod_devolucion)) FROM dual
);
```

![Figura 5. Resultado de la validación V3 — Ausencia de referencias huérfanas en todas las FKs](imagenes/04_fase2/05_validacion_V3.png)

### 4.4 V4 — Coherencia de estados, alquileres activos y mantenimientos en proceso

Comprueba 10 reglas de coherencia operativa: correspondencia bidireccional entre contratos `ACTIVO` y unidades `ALQUILADA` (28 unidades), ausencia de solapamientos de una misma unidad en múltiples contratos activos o mantenimientos `EN_PROCESO`, correspondencia entre mantenimientos `EN_PROCESO` y unidades `EN_MANTENIMIENTO` (6 unidades), correspondencia entre contratos `FINALIZADO` y devoluciones registradas (180), existencia de mantenimiento `CORRECTIVO` para las 42 unidades devueltas en condición `DANADA`, y estado `FUERA_DE_SERVICIO` para las 2 unidades con mantenimiento `COMPLETADO_SIN_EXITO`.

```sql
-- Extracto representativo de V4 (las 10 reglas completas residen en sql/03_validacion.sql)
SELECT regla_coherencia, anomalias,
       CASE WHEN anomalias = 0 THEN 'OK' ELSE 'ERROR' END AS estado
FROM (
    SELECT 'V4.1 Unidades en contrato ACTIVO que NO estan ALQUILADA' AS regla_coherencia,
           (SELECT COUNT(*) FROM CONTRATO c
            JOIN DETALLE_CONTRATO dc ON dc.num_contrato = c.num_contrato
            JOIN UNIDAD_MAQUINARIA u ON u.cod_unidad    = dc.cod_unidad
            WHERE c.estado = 'ACTIVO' AND u.estado_operativo <> 'ALQUILADA') AS anomalias FROM dual UNION ALL
    SELECT 'V4.3 Unidades en mas de un contrato ACTIVO simultaneo',
           (SELECT COUNT(*) FROM (
                SELECT dc.cod_unidad FROM CONTRATO c
                JOIN DETALLE_CONTRATO dc ON dc.num_contrato = c.num_contrato
                WHERE c.estado = 'ACTIVO' GROUP BY dc.cod_unidad HAVING COUNT(*) > 1)) FROM dual UNION ALL
    SELECT 'V4.4 Unidades con mantenimiento EN_PROCESO que NO estan EN_MANTENIMIENTO',
           (SELECT COUNT(*) FROM MANTENIMIENTO m
            JOIN UNIDAD_MAQUINARIA u ON u.cod_unidad = m.cod_unidad
            WHERE m.estado = 'EN_PROCESO' AND u.estado_operativo <> 'EN_MANTENIMIENTO') FROM dual UNION ALL
    SELECT 'V4.9 Unidades devueltas DANADA sin mantenimiento CORRECTIVO asociado',
           (SELECT COUNT(*) FROM DETALLE_DEVOLUCION dd
            WHERE dd.condicion = 'DANADA' AND NOT EXISTS (
                SELECT 1 FROM MANTENIMIENTO m
                WHERE m.cod_devolucion = dd.cod_devolucion
                  AND m.cod_unidad     = dd.cod_unidad
                  AND m.tipo           = 'CORRECTIVO')) FROM dual
);
```

![Figura 6. Resultado de la validación V4 — Coherencia de estados y operaciones activas](imagenes/04_fase2/06_validacion_V4.png)

### 4.5 V5 — Pagos dentro del importe contratado y devoluciones completas

Utiliza expresiones de tabla comunes (`WITH`) separadas para el importe contratado y el total pagado (evitando multiplicación de filas al cruzar `DETALLE_CONTRATO` y `PAGO`) con la regla de días contratados `GREATEST(1, TRUNC(fecha_prevista_devolucion) - TRUNC(fecha_inicio))`. Confirma `0` contratos sobrepagados, `0` pagos sobre contratos `ANULADO`, `0` contratos no anulados sin detalle, y `0` unidades faltantes o sobrantes entre `DETALLE_CONTRATO` y `DETALLE_DEVOLUCION`.

```sql
WITH importe_contrato AS (
    SELECT c.num_contrato,
           GREATEST(1, TRUNC(c.fecha_prevista_devolucion) - TRUNC(c.fecha_inicio)) * SUM(dc.tarifa_aplicada) AS importe_contratado
    FROM CONTRATO c
    JOIN DETALLE_CONTRATO dc ON dc.num_contrato = c.num_contrato
    WHERE c.estado <> 'ANULADO'
    GROUP BY c.num_contrato, c.fecha_inicio, c.fecha_prevista_devolucion
),
pagos_contrato AS (
    SELECT num_contrato, SUM(monto) AS total_pagado
    FROM PAGO
    GROUP BY num_contrato
)
SELECT regla_negocio, anomalias,
       CASE WHEN anomalias = 0 THEN 'OK' ELSE 'ERROR' END AS estado
FROM (
    SELECT 'V5.1 Contratos no anulados con pagos superiores al importe contratado' AS regla_negocio,
           (SELECT COUNT(*) FROM importe_contrato ic
            JOIN pagos_contrato pc ON pc.num_contrato = ic.num_contrato
            WHERE pc.total_pagado > ic.importe_contratado) AS anomalias FROM dual UNION ALL
    SELECT 'V5.2 Pagos asociados a contratos ANULADO',
           (SELECT COUNT(*) FROM PAGO p JOIN CONTRATO c ON c.num_contrato = p.num_contrato
            WHERE c.estado = 'ANULADO') FROM dual UNION ALL
    SELECT 'V5.4 Unidades contratadas faltantes en DETALLE_DEVOLUCION',
           (SELECT COUNT(*) FROM DEVOLUCION d JOIN DETALLE_CONTRATO dc ON dc.num_contrato = d.num_contrato
            WHERE NOT EXISTS (SELECT 1 FROM DETALLE_DEVOLUCION dd
                              WHERE dd.cod_devolucion = d.cod_devolucion AND dd.cod_unidad = dc.cod_unidad)) FROM dual UNION ALL
    SELECT 'V5.5 Unidades devueltas sobrantes que no figuran en DETALLE_CONTRATO',
           (SELECT COUNT(*) FROM DEVOLUCION d JOIN DETALLE_DEVOLUCION dd ON dd.cod_devolucion = d.cod_devolucion
            WHERE NOT EXISTS (SELECT 1 FROM DETALLE_CONTRATO dc
                              WHERE dc.num_contrato = d.num_contrato AND dc.cod_unidad = dd.cod_unidad)) FROM dual
);
```

![Figura 7. Resultado de la validación V5 — Pagos dentro del importe contratado y devoluciones completas](imagenes/04_fase2/07_validacion_V5.png)

---

*(Las secciones 5 y 6 se completarán con las 12 consultas SQL y las 3 vistas solicitadas.)*
