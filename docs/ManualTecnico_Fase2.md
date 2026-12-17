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

Para cargar los 15 archivos históricos de `data/` sin alterar manualmente los CSV originales en Excel, se utilizó el Asistente de Importación de Oracle SQL Developer con la siguiente configuración común: **Formato** `csv`, **Codificación** `UTF8`, **Delimitador** coma (`,`), **Cabecera** activada (`Omitir Filas: 0`), **Método** `Insertar` y **`Coincidir por: Posición`** (necesario porque los 15 archivos incluyen marca BOM UTF-8 al inicio del primer encabezado).

| Bloque | Archivos CSV (`data/`) | Destino de importación | Tipo de carga |
| :--- | :--- | :--- | :--- |
| Catálogos base (6) | `01_departamento`, `02_municipio`, `03_sucursal`, `06_categoria`, `07_marca`, `08_modelo` | Tablas definitivas (`DEPARTAMENTO`, `MUNICIPIO`, `SUCURSAL`, `CATEGORIA`, `MARCA`, `MODELO`) | Directa (orden Padre → Hijo) |
| Tablas con transformación o dependencia (9) | `04_empleado`, `05_cliente`, `09_unidad_maquinaria`, `10_contrato`, `11_pago`, `12_devolucion`, `13_contrato_unidad`, `14_devolucion_unidad`, `15_mantenimiento` | Tablas auxiliares `stg_*` (`02a_staging.sql`) → migradas por `02_carga.sql` | Staging + limpieza SQL |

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

Antes de migrar datos desde las tablas `stg_*` hacia el modelo definitivo, `sql/02b_diagnostico_staging.sql` ejecuta controles de integridad previa para evitar errores de carga y detectar posibles anomalías en los CSV de origen. Las comprobaciones más relevantes se resumen a continuación:

| Tipo de verificación | Qué evalúa en staging | Resultado |
| :--- | :--- | :---: |
| **Unicidad de claves** | Duplicados en códigos primarios, `correo_electronico` (`stg_empleado`), `(tipo_documento, numero_documento)` (`stg_cliente`), `numero_serie` (`stg_unidad_maquinaria`) y claves compuestas de detalles. | `0` filas |
| **Referencias huérfanas** | Códigos de sucursal, modelo o `numero_serie` inexistentes en sus tablas padre mediante `NOT EXISTS`. | `0` filas |
| **Dominios y reglas `CHECK`** | Valores fuera de catálogo tras normalización en `tipo_cliente`, `estado_operativo`, `estado`, `metodo_pago`, `condicion`, `tipo` de mantenimiento, fechas invertidas, montos `<= 0` y cierres inconsistentes. | `0` filas |
| **Coherencia de sucursal** | Discrepancias entre `stg_contrato.codigo_sucursal` vs. `stg_empleado.codigo_sucursal` y `stg_unidad_maquinaria.codigo_sucursal`. | `0` filas |

Consultas más representativas de `sql/02b_diagnostico_staging.sql`:

```sql
-- 1. Duplicados de documento de negocio en stg_cliente (esperado: 0 filas)
SELECT UPPER(TRIM(tipo_documento)) AS tipo_doc, TRIM(numero_documento) AS num_doc, COUNT(*) AS repeticiones
FROM stg_cliente
GROUP BY UPPER(TRIM(tipo_documento)), TRIM(numero_documento)
HAVING COUNT(*) > 1;

-- 2. Referencias huérfanas en stg_empleado y stg_contrato_unidad (esperado: 0 filas)
SELECT se.codigo_empleado, se.codigo_sucursal
FROM stg_empleado se
WHERE NOT EXISTS (SELECT 1 FROM SUCURSAL s WHERE s.cod_sucursal = TRIM(se.codigo_sucursal));

SELECT scu.numero_contrato, scu.numero_serie
FROM stg_contrato_unidad scu
WHERE NOT EXISTS (SELECT 1 FROM stg_unidad_maquinaria su WHERE TRIM(su.numero_serie) = TRIM(scu.numero_serie));

-- 3. Dominios y reglas de cierre/tipo en stg_unidad_maquinaria y stg_mantenimiento (esperado: 0 filas)
SELECT codigo_unidad, estado_operativo
FROM stg_unidad_maquinaria
WHERE REPLACE(UPPER(TRIM(estado_operativo)), ' ', '_')
      NOT IN ('ALQUILADA', 'DISPONIBLE', 'EN_MANTENIMIENTO', 'FUERA_DE_SERVICIO');

SELECT * FROM stg_mantenimiento
WHERE (LOWER(TRIM(tipo)) = 'preventivo' AND TRIM(codigo_devolucion) IS NOT NULL)
   OR (LOWER(TRIM(estado)) = 'en proceso' AND (TRIM(fecha_finalizacion) IS NOT NULL OR TRIM(costo) IS NOT NULL))
   OR (LOWER(TRIM(estado)) <> 'en proceso' AND (TRIM(fecha_finalizacion) IS NULL OR TRIM(costo) IS NULL));
```

Todas las consultas de diagnóstico devolvieron **0 anomalías** antes de ejecutar `sql/02_carga.sql`.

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

Una vez confirmada la carga de las 17 tablas mediante `COMMIT`, se ejecutaron las cinco validaciones obligatorias definidas en la rúbrica (`V1` a `V5`), cuyas sentencias completas y comentadas se encuentran en `sql/03_validacion.sql`. Todas las comprobaciones finalizaron en estado **`OK`** con **`0` diferencias y `0` anomalías**.

### 4.1 V1 — Conciliación de conteos por bloque con el origen

Compara las filas cargadas en cada una de las 17 tablas definitivas contra el total de filas de los 15 archivos CSV de origen (incluyendo los dos catálogos derivados: `CARGO` con 4 filas y `TIPO_DOCUMENTO` con 2 filas). Resultado: `diferencia = 0` y `OK` en las 17 tablas.

![Figura 3. Resultado de la validación V1 — Conciliación de conteos en las 17 tablas](imagenes/04_fase2/03_validacion_V1.png)

### 4.2 V2 — Ausencia de duplicados en identificadores de negocio

Verifica mediante `GROUP BY ... HAVING COUNT(*) > 1` que no existan valores repetidos en los 12 identificadores únicos de negocio (`nombre` en catálogos, `correo` de empleado, `(id_tipo_documento, num_documento)` en cliente, `num_serie` en unidad, `num_contrato` en devolución y claves compuestas de detalles). Resultado: `0` duplicados.

![Figura 4. Resultado de la validación V2 — Ausencia de duplicados en identificadores de negocio](imagenes/04_fase2/04_validacion_V2.png)

### 4.3 V3 — Ausencia de referencias huérfanas

Evalúa mediante `NOT EXISTS` las 21 relaciones referenciales del esquema (20 claves foráneas obligatorias y la referencia opcional `MANTENIMIENTO.cod_devolucion` cuando no es nula). Resultado: `0` registros huérfanos.

![Figura 5. Resultado de la validación V3 — Ausencia de referencias huérfanas en todas las FKs](imagenes/04_fase2/05_validacion_V3.png)

### 4.4 V4 — Coherencia de estados, alquileres activos y mantenimientos en proceso

Comprueba 10 reglas de coherencia operativa: correspondencia bidireccional entre contratos `ACTIVO` y unidades `ALQUILADA` (28 unidades), ausencia de solapamientos de una misma unidad en múltiples contratos activos o mantenimientos `EN_PROCESO`, correspondencia entre mantenimientos `EN_PROCESO` y unidades `EN_MANTENIMIENTO` (6 unidades), correspondencia entre contratos `FINALIZADO` y devoluciones registradas (180), existencia de mantenimiento `CORRECTIVO` para las 42 unidades devueltas en condición `DANADA`, y estado `FUERA_DE_SERVICIO` para las 2 unidades con mantenimiento `COMPLETADO_SIN_EXITO`. Resultado: `0` anomalías.

![Figura 6. Resultado de la validación V4 — Coherencia de estados y operaciones activas](imagenes/04_fase2/06_validacion_V4.png)

### 4.5 V5 — Pagos dentro del importe contratado y devoluciones completas

Utiliza expresiones de tabla comunes (`WITH`) separadas para el importe contratado y el total pagado (evitando multiplicación de filas al cruzar `DETALLE_CONTRATO` y `PAGO`) con la regla de días contratados `GREATEST(1, TRUNC(fecha_prevista_devolucion) - TRUNC(fecha_inicio))`. Confirma `0` contratos sobrepagados, `0` pagos sobre contratos `ANULADO`, `0` contratos no anulados sin detalle, y `0` unidades faltantes o sobrantes entre `DETALLE_CONTRATO` y `DETALLE_DEVOLUCION`. Resultado: `0` anomalías.

![Figura 7. Resultado de la validación V5 — Pagos dentro del importe contratado y devoluciones completas](imagenes/04_fase2/07_validacion_V5.png)

---

## 5. Consultas SQL — Reportes de Gerencia (`Consultas/01.sql` a `12.sql`)

Todas las consultas se desarrollaron sobre el esquema histórico `MAQUIRENT_F2` tomando como fecha de corte el **30 de noviembre de 2026** (`DATE '2026-11-30'`) y aplicando la regla de días contratados `GREATEST(1, TRUNC(fecha_prevista_devolucion) - TRUNC(fecha_inicio))`.

> **Guía de formato para completar esta sección (Diego y César):** seguir exactamente el mismo formato usado en las secciones **5.10** y **5.11** (enunciado literal + explicación técnica breve de tablas/JOINs/filtros + resumen de resultado + captura en `imagenes/04_fase2/consultas/`).

### 5.1 Consulta 01 — Directorio de maquinaria (`Consultas/01.sql`) — *Responsable: Diego*

> **Requerimiento:** Listar las unidades disponibles con código, número de serie, modelo, marca, categoría, sucursal y tarifa diaria vigente. Ordenar por sucursal, categoría y código de unidad.

- **Solucion tecnica:** Se parte de `UNIDAD_MAQUINARIA` y se utiliza `JOIN` con `MODELO`, `MARCA`, `CATEGORIA` y `SUCURSAL` para obtener los datos de cada unidad y su ubicacion La tarifa diaria vigente se toma de `MODELO.tarifa_diaria` Se filtra por `estado_operativo = 'DISPONIBLE'` y se ordena por nombre de sucursal, categoria y codigo de unidad
- **Resultado verificado:** **48 unidades disponibles** con sus datos de modelo, marca, categoria, sucursal y tarifa diaria vigente

![Figura 8. Resultado de la Consulta 01 — Directorio de maquinaria](imagenes/04_fase2/consultas/C01.png)

### 5.2 Consulta 02 — Alquileres activos y vencidos (`Consultas/02.sql`) — *Responsable: Diego*

> **Requerimiento:** Mostrar número de contrato, cliente, fecha prevista de devolución, días de retraso y condición (vencido o dentro del plazo). Considerar únicamente contratos activos, los días de retraso serán cero si aún no vencen.

- **Solucion tecnica:** Se relacionan `CONTRATO` y `CLIENTE` mediante `JOIN` y se consideran solamente los contratos con estado `ACTIVO` Los dias de retraso se calculan con `GREATEST(0, DATE '2026-11-30' - TRUNC(fecha_prevista_devolucion))` para evitar valores negativos Un `CASE` muestra `VENCIDO` cuando la fecha prevista es anterior al corte y `DENTRO DEL PLAZO` en los demas casos Se ordena por fecha prevista de devolucion y numero de contrato
- **Resultado verificado:** **21 contratos activos**, de los cuales **7 estan vencidos** con 2 dias de retraso y **14 estan dentro del plazo** con cero dias de retraso

![Figura 9. Resultado de la Consulta 02 — Alquileres activos y vencidos](imagenes/04_fase2/consultas/C02.png)

### 5.3 Consulta 03 — Duración de alquileres (`Consultas/03.sql`) — *Responsable: César*

> **Requerimiento:** Mostrar número de contrato, fechas contratadas, días contratados y clasificación: corto (1 a 3 días), medio (4 a 7) o largo (8 o más). Excluir anulados.

* **Solución técnica:** Se utiliza el CTE `duracion_contratos` para calcular los días contratados a partir de `CONTRATO`, excluyendo los registros con estado `ANULADO`. La expresión `GREATEST(1, TRUNC(fecha_prevista_devolucion) - TRUNC(fecha_inicio))` elimina la componente horaria y garantiza un mínimo de un día. En la consulta principal se utiliza `CASE` para clasificar los alquileres en `CORTO` (1 a 3 días), `MEDIO` (4 a 7 días) y `LARGO` (8 días o más). Se ordena numéricamente por contrato mediante `TO_NUMBER(num_contrato)`.
* **Resultado verificado:** **201 contratos no anulados** con sus fechas, duración contratada y clasificación correspondiente.

![Figura 10. Resultado de la Consulta 03 — Duración de alquileres](imagenes/04_fase2/consultas/C03.png)

### 5.4 Consulta 04 — Disponibilidad por sucursal (`Consultas/04.sql`) — *Responsable: Diego*

> **Requerimiento:** Mostrar código y nombre de cada sucursal, cantidad total de unidades y cantidades disponibles, alquiladas, en mantenimiento y fuera de servicio. Incluir sucursales sin unidades.

- **Solucion tecnica:** Se parte de `SUCURSAL` y se aplica `LEFT JOIN` con `UNIDAD_MAQUINARIA` para incluir las sucursales que no tienen unidades `COUNT(unidad.cod_unidad)` obtiene el total y `SUM` con `CASE` cuenta las unidades de cada estado Se agrupa por codigo y nombre de sucursal y se ordena por nombre y codigo
- **Resultado verificado:** **8 sucursales** con **84 unidades** en total distribuidas en **48 disponibles**, **28 alquiladas**, **6 en mantenimiento** y **2 fuera de servicio** La sucursal `MaquiRent Flores` aparece con todos sus conteos en cero

![Figura 11. Resultado de la Consulta 04 — Disponibilidad por sucursal](imagenes/04_fase2/consultas/C04.png)

### 5.5 Consulta 05 — Demanda de maquinaria (`Consultas/05.sql`) — *Responsable: César*

> **Requerimiento:** Mostrar código y nombre del modelo, categoría, marca, cantidad de contratos distintos, cantidad total de asignaciones de unidades a contratos y días contratados acumulados por asignación. Excluir contratos anulados, incluir modelos con demanda. Ordenar por cantidad de asignaciones de mayor a menor.

* **Solución técnica:** Se relacionan `CONTRATO`, `DETALLE_CONTRATO`, `UNIDAD_MAQUINARIA`, `MODELO`, `CATEGORIA` y `MARCA` mediante `INNER JOIN`, excluyendo los contratos `ANULADO`. Se agrupa por código y nombre del modelo, categoría y marca. `COUNT(DISTINCT c.num_contrato)` cuenta los contratos distintos, mientras que `COUNT(*)` contabiliza las asignaciones de unidades. `SUM` acumula los días contratados por cada asignación, aplicando la regla de mínimo un día. Se ordena por cantidad de asignaciones descendente y código de modelo ascendente.
* **Resultado verificado:** **17 modelos con demanda**. Los modelos `PC200` y `S45` encabezan el reporte con **28 asignaciones** cada uno.

![Figura 12. Resultado de la Consulta 05 — Demanda de maquinaria](imagenes/04_fase2/consultas/C05.png)

### 5.6 Consulta 06 — Ingresos mensuales (`Consultas/06.sql`) — *Responsable: Diego*

> **Requerimiento:** Mostrar sucursal, año, mes, cantidad de pagos y total recibido en quetzales, según la fecha del pago. Excluir contratos anulados. Ordenar por sucursal, año y mes.

- **Solucion tecnica:** Se relaciona `PAGO` con `CONTRATO`, `EMPLEADO` y `SUCURSAL` mediante `JOIN` para identificar la sucursal que atendio cada contrato Se excluyen los contratos `ANULADO` y se consideran los pagos con fecha anterior a `DATE '2026-12-01'` para incluir todo el dia de corte `EXTRACT` obtiene el anio y mes de la fecha de pago mientras `COUNT(*)` cuenta los pagos y `SUM(pago.monto)` calcula el ingreso Se agrupa por sucursal, anio y mes y se ordena por nombre de sucursal, anio y mes
- **Resultado verificado:** **76 registros mensuales por sucursal** que agrupan **192 pagos** entre enero y noviembre de 2026 con un total recibido de **Q1,168,167**

![Figura 13. Resultado de la Consulta 06 — Ingresos mensuales parte 1 de 2](imagenes/04_fase2/consultas/C06_1.png)

![Figura 14. Resultado de la Consulta 06 — Ingresos mensuales parte 2 de 2](imagenes/04_fase2/consultas/C06_2.png)

### 5.7 Consulta 07 — Desempeño de empleados (`Consultas/07.sql`) — *Responsable: César*

> **Requerimiento:** Mostrar código, nombre, cargo, sucursal, cantidad de contratos atendidos y monto contratado total, excluyendo anulados. Incluir empleados sin contratos, con totales en cero.

* **Solución técnica:** Se utilizan dos CTEs: `importe_contratos` relaciona `CONTRATO` con `DETALLE_CONTRATO`, excluye los anulados y calcula el importe de cada contrato multiplicando los días contratados por la suma de las tarifas históricas (`tarifa_aplicada`). `desempeno_empleados` agrupa estos importes por empleado y obtiene la cantidad de contratos mediante `COUNT(*)` y el monto total mediante `SUM`. La consulta principal relaciona `EMPLEADO` con `CARGO` y `SUCURSAL`, utilizando `LEFT JOIN` y `NVL` para conservar los empleados sin contratos con valores en cero. Se ordena por monto contratado descendente y código de empleado.
* **Resultado verificado:** El reporte incluye empleados con contratos atendidos y empleados sin actividad, cuyos conteos e importes aparecen en cero. `Ana Pérez` encabeza el resultado con **26 contratos**.

![Figura 15. Resultado de la Consulta 07 — Desempeño de empleados](imagenes/04_fase2/consultas/C07.png)

### 5.8 Consulta 08 — Costos de mantenimiento (`Consultas/08.sql`) — *Responsable: César*

> **Requerimiento:** Mostrar categoría, cantidad de intervenciones completadas y costo total de estas, independientemente del resultado de la intervención. Incluir categorías sin intervenciones completadas, con cantidad y costo en cero.

* **Solución técnica:** El CTE `costos_mantenimiento` relaciona `MANTENIMIENTO`, `UNIDAD_MAQUINARIA` y `MODELO` mediante `INNER JOIN`. Se filtran los estados `COMPLETADO_EXITO` y `COMPLETADO_SIN_EXITO`, excluyendo las intervenciones en proceso. Se agrupa por categoría y se utiliza `COUNT(mt.cod_mantenimiento)` para contabilizar las intervenciones y `SUM(mt.costo)` para calcular su costo total. La consulta principal parte de `CATEGORIA` y aplica `LEFT JOIN` y `NVL` para incluir las categorías sin intervenciones completadas. Se ordena por costo descendente y nombre de categoría.
* **Resultado verificado:** **7 categorías** con **53 intervenciones completadas**. Excavación presenta el mayor costo, con **Q22,275** en 16 intervenciones, mientras que Herramientas presenta cantidad y costo en cero.

![Figura 16. Resultado de la Consulta 08 — Costos de mantenimiento](imagenes/04_fase2/consultas/C08.png)

### 5.9 Consulta 09 — Historial por cliente (`Consultas/09.sql`) — *Responsable: Diego*

> **Requerimiento:** Mostrar cliente, número de contrato, sucursal, fechas de inicio, devolución prevista y real, estado e importe contratado. Excluir anulados, conservar los contratos sin devolución registrada.

- **Solucion tecnica:** Se relacionan `CONTRATO`, `CLIENTE`, `EMPLEADO` y `SUCURSAL` mediante `JOIN` Una subconsulta agrupa `DETALLE_CONTRATO` por contrato y calcula el importe con `GREATEST(1, TRUNC(fecha_prevista_devolucion) - TRUNC(fecha_inicio)) * SUM(tarifa_aplicada)` para usar las tarifas historicas y un minimo de un dia El `LEFT JOIN` con `DEVOLUCION` conserva los contratos sin devolucion registrada dejando su fecha real en `NULL` Se excluyen los contratos `ANULADO` y se ordena por nombre y codigo de cliente, fecha de inicio y numero de contrato
- **Resultado verificado:** **201 contratos no anulados** correspondientes a **48 clientes** El historial incluye **180 contratos finalizados** y **21 activos sin devolucion registrada**

![Figura 17. Resultado de la Consulta 09 — Historial por cliente parte 1 de 4](imagenes/04_fase2/consultas/C09_1.png)

![Figura 18. Resultado de la Consulta 09 — Historial por cliente parte 2 de 4](imagenes/04_fase2/consultas/C09_2.png)

![Figura 19. Resultado de la Consulta 09 — Historial por cliente parte 3 de 4](imagenes/04_fase2/consultas/C09_3.png)

![Figura 20. Resultado de la Consulta 09 — Historial por cliente parte 4 de 4](imagenes/04_fase2/consultas/C09_4.png)

### 5.10 Consulta 10 — Saldos pendientes (`Consultas/10.sql`) — *Responsable: Jared*

> **Requerimiento:** Mostrar número de contrato, cliente, estado, importe contratado, total abonado y saldo pendiente. Incluir contratos sin pagos, excluir anulados y mostrar únicamente saldos mayores que cero.

* **Solución técnica:** Se utilizan dos expresiones de tabla comunes (`WITH`) independientes: `importe_contrato` calcula el importe histórico de cada contrato no anulado (`GREATEST(1, TRUNC(fecha_prevista_devolucion) - TRUNC(fecha_inicio)) * SUM(tarifa_aplicada)`) y `pagos_contrato` suma `PAGO.monto` por contrato. Separar ambas agregaciones evita la multiplicación cartesiana entre detalles de contrato y pagos. Posteriormente se enlaza `CLIENTE` con `JOIN`, `pagos_contrato` con `LEFT JOIN` y `NVL(pc.total_abonado, 0)` para conservar contratos sin abonos, filtrando `saldo_pendiente > 0` y ordenando de mayor a menor saldo (`ORDER BY saldo_pendiente DESC, TO_NUMBER(ic.num_contrato) ASC`).
* **Resultado verificado:** **85 contratos** con saldo pendiente mayor a cero (40 contratos sin pagos registrados y 45 con abonos parciales). Encabezan los contratos `39` (Q36,900.00), `150` (Q35,200.00) y `97` (Q28,975.00).

![Figura 21. Resultado de la Consulta 10 — Saldos pendientes](imagenes/04_fase2/consultas/C10.png)

### 5.11 Consulta 11 — Demanda superior al promedio (`Consultas/11.sql`) — *Responsable: Jared*

> **Requerimiento:** Mostrar código y nombre del modelo, categoría, cantidad de asignaciones a contratos no anulados y promedio de asignaciones por modelo de su categoría. Incluir en el cálculo del promedio los modelos sin alquileres, mostrar solo los que superen dicho promedio.

* **Solución técnica:** El CTE `asignaciones_modelo` parte de `MODELO` unido con `CATEGORIA` y aplica `LEFT JOIN` hacia `UNIDAD_MAQUINARIA` y hacia una subconsulta de `DETALLE_CONTRATO` filtrado por `CONTRATO.estado <> 'ANULADO'`. Esto garantiza que los modelos sin alquileres (como `DWE560` y `DCD996` en *Herramientas*) aparezcan con `0` asignaciones y entren correctamente en el cálculo del promedio de su categoría (`1.67` en *Herramientas*). En la consulta principal se emplea una **subconsulta correlacionada** tanto en el `SELECT` (para mostrar el promedio redondeado a 2 decimales de la categoría correspondiente) como en el `WHERE` (`am.asignaciones > (SELECT AVG(...) ...)`), ordenando por categoría, asignaciones descendentes y `TO_NUMBER(am.cod_modelo)`.
* **Resultado verificado:** **11 modelos** que superan el promedio de su respectiva categoría a lo largo de las 7 categorías (entre ellos `PC200` y `3CX` en *Excavación*, `S45` en *Elevación* y `D25980` en *Herramientas*).

![Figura 22. Resultado de la Consulta 11 — Demanda superior al promedio](imagenes/04_fase2/consultas/C11.png)

### 5.12 Consulta 12 — Registros sin actividad (`Consultas/12.sql`) — *Responsable: César*

> **Requerimiento:** Obtener mediante operaciones de conjuntos los clientes sin contratos no anulados y las unidades nunca asignadas a un contrato no anulado. Presentar un solo resultado con tipo de registro, código y nombre (cliente o modelo de la unidad).

* **Solución técnica:** Se utilizan los CTEs `clientes_sin_actividad` y `unidades_sin_actividad` con la operación de conjuntos `MINUS`. El primero resta del conjunto de clientes aquellos asociados a contratos no anulados; el segundo resta del conjunto de unidades aquellas registradas en `DETALLE_CONTRATO` y vinculadas a contratos no anulados. Posteriormente se recuperan los nombres de los clientes y los modelos de las unidades mediante `INNER JOIN`. Se combinan ambos resultados con `UNION ALL`, identificando cada registro como `CLIENTE` o `UNIDAD`, y se ordena por tipo y código.
* **Resultado verificado:** **21 registros sin actividad**, correspondientes a **12 clientes** y **9 unidades de maquinaria**.

![Figura 23. Resultado de la Consulta 12 — Registros sin actividad](imagenes/04_fase2/consultas/C12.png)

---

## 6. Vistas Reutilizables (`sql/04_vistas.sql`)

> **Requerimiento:** Crear tres vistas a partir de los reportes 04, 05 y 10, con los nombres `vw_disponibilidad_sucursal`, `vw_equipos_mayor_demanda` y `vw_saldos_pendientes`. El orden solicitado se aplicará al consultar las vistas, no a su definición. Las vistas se reutilizarán en la Fase 3 con los datos vigentes.

Las tres vistas se definieron mediante `CREATE OR REPLACE VIEW` en `sql/04_vistas.sql` **sin cláusula `ORDER BY` interna**, aplicando el ordenamiento únicamente en las sentencias `SELECT` de comprobación. Al consultarlas en tiempo real sobre las tablas definitivas, quedan listas para reflejar automáticamente los cambios de la Fase 3.

| Vista | Reporte base | Filas verificadas | Coincidencia con reporte |
| :--- | :---: | :---: | :---: |
| `vw_disponibilidad_sucursal` | Consulta 04 (`04.sql`) | **8** | Exacta (incluye `MaquiRent Flores` en `0`) |
| `vw_equipos_mayor_demanda` | Consulta 05 (`05.sql`) | **17** | Exacta (excluye contratos anulados y modelos sin demanda) |
| `vw_saldos_pendientes` | Consulta 10 (`10.sql`) | **85** | Exacta (incluye contratos sin pagos, solo saldos > 0) |

### 6.1 Creación y registro en `USER_VIEWS`

![Figura 24. Creación de las tres vistas y confirmación en USER_VIEWS](imagenes/04_fase2/vistas/01_creacion_vistas.png)

### 6.2 `vw_disponibilidad_sucursal` (equivalente a Consulta 04)

Consultada mediante `SELECT * FROM vw_disponibilidad_sucursal ORDER BY sucursal ASC, TO_NUMBER(codigo_sucursal) ASC;`, devuelve exactamente las **8 sucursales** y las **84 unidades** distribuidas por estado operativo.

![Figura 25. Resultado de consulta sobre vw_disponibilidad_sucursal](imagenes/04_fase2/vistas/02_vw_disponibilidad_sucursal.png)

### 6.3 `vw_equipos_mayor_demanda` (equivalente a Consulta 05)

Consultada mediante `SELECT * FROM vw_equipos_mayor_demanda ORDER BY total_asignaciones DESC, TO_NUMBER(cod_modelo) ASC;`, devuelve exactamente los **17 modelos** con demanda ordenada de mayor a menor cantidad de asignaciones.

![Figura 26. Resultado de consulta sobre vw_equipos_mayor_demanda](imagenes/04_fase2/vistas/03_vw_equipos_mayor_demanda.png)

### 6.4 `vw_saldos_pendientes` (equivalente a Consulta 10)

Consultada mediante `SELECT * FROM vw_saldos_pendientes ORDER BY saldo_pendiente DESC, TO_NUMBER(numero_contrato) ASC;`, devuelve exactamente los **85 contratos** no anulados con saldo mayor a cero (encabezados por los contratos `39`, `150` y `97`).

![Figura 27. Resultado de consulta sobre vw_saldos_pendientes](imagenes/04_fase2/vistas/04_vw_saldos_pendientes.png)
