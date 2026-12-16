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
| 202500177 | Carlos Alfonzo Jared González Sagastume | Carga histórica mediante tablas `stg_*`, scripts `02_carga.sql` y `03_validacion.sql` (V1–V5), consultas 04, 05, 10, 11, vistas (`04_vistas.sql`) e integración final. |
| 202503934 | Diego Enrique Flores Ruiz | Consultas 01, 02, 06 y 09, validación cruzada de reportes y evidencias de ejecución. |
| 202506978 | Cesar Emmanuel Cipriano López | Consultas 03, 07, 08 y 12, validación cruzada de reportes y evidencias de ejecución. |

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

Antes de ejecutar cualquier `INSERT` hacia las tablas definitivas, se verifica la integridad de cada tabla `stg_*` mediante `sql/02b_diagnostico_staging.sql` (duplicados de claves primarias/únicas con `GROUP BY ... HAVING COUNT(*) > 1`, valores fuera de dominio `CHECK`, nulos en atributos obligatorios y referencias huérfanas con `NOT EXISTS`). Como ejemplo representativo sobre `stg_empleado`, `stg_cliente` y `stg_unidad_maquinaria`:

```sql
-- Duplicados de documento de negocio en stg_cliente (esperado: 0 filas)
SELECT UPPER(TRIM(tipo_documento)) AS tipo_doc, TRIM(numero_documento) AS num_doc, COUNT(*) AS repeticiones
FROM stg_cliente
GROUP BY UPPER(TRIM(tipo_documento)), TRIM(numero_documento)
HAVING COUNT(*) > 1;

-- Referencias huérfanas en stg_unidad_maquinaria hacia MODELO o SUCURSAL (esperado: 0 filas)
SELECT su.codigo_unidad, su.codigo_modelo, su.codigo_sucursal
FROM stg_unidad_maquinaria su
WHERE NOT EXISTS (SELECT 1 FROM MODELO m   WHERE m.cod_modelo   = TRIM(su.codigo_modelo))
   OR NOT EXISTS (SELECT 1 FROM SUCURSAL s WHERE s.cod_sucursal = TRIM(su.codigo_sucursal));
```

Todas las consultas de integridad devolvieron **0 anomalías** antes de la migración.

### 3.4 Módulos 3 y 4 — Contratos, Pagos, Devoluciones y Mantenimientos

Los 6 archivos operacionales (`10_contrato.csv` a `15_mantenimiento.csv`) se cargaron en tablas `stg_*` (`stg_contrato`, `stg_pago`, `stg_devolucion`, `stg_contrato_unidad`, `stg_devolucion_unidad` y `stg_mantenimiento`) para permitir la importación completa en una sola ronda y la ejecución íntegra de `sql/02_carga.sql` en una sola corrida:

* **`CONTRATO` (213 filas):** desde `stg_contrato`, convirtiendo fechas con `TO_DATE(..., 'YYYY-MM-DD')` y `UPPER(TRIM(estado))`. Se comprobó previamente en SQL (`02b_diagnostico_staging.sql`) que existen `0` discrepancias entre `stg_contrato.codigo_sucursal` y `EMPLEADO.cod_sucursal` / `UNIDAD_MAQUINARIA.cod_sucursal`.
* **`DETALLE_CONTRATO` (348 filas):** desde `stg_contrato_unidad`, resolviendo `cod_unidad` mediante `JOIN UNIDAD_MAQUINARIA u ON u.num_serie = TRIM(scu.numero_serie)` y convirtiendo `tarifa_aplicada` con `TO_NUMBER` bajo `NLS_NUMERIC_CHARACTERS = '.,'`.
* **`PAGO` (192 filas):** desde `stg_pago`, traduciendo `'transferencia bancaria'` → `'TRANSFERENCIA'` con `CASE` para ajustar longitud y dominio de `chk_metodo_pago`.
* **`DEVOLUCION` (180 filas):** desde `stg_devolucion`, convirtiendo `fecha_real_devolucion` a `DATE` y respetando la dependencia hacia `CONTRATO`.
* **`DETALLE_DEVOLUCION` (314 filas):** desde `stg_devolucion_unidad`, resolviendo `cod_unidad` vía `num_serie` y normalizando `condicion` (`'buena'` → `'BUENA'`, `'dañada'` → `'DANADA'`).
* **`MANTENIMIENTO` (59 filas):** desde `stg_mantenimiento`, normalizando `tipo` (`UPPER`) y `estado` mediante `CASE` (`'completado satisfactoriamente'` → `'COMPLETADO_EXITO'`, `'completado sin éxito'` → `'COMPLETADO_SIN_EXITO'`, `'en proceso'` → `'EN_PROCESO'`), y conservando en `NULL` los campos opcionales (`fecha_fin`, `costo`, `cod_devolucion`) cuando aplica.

![Figura 2. Diagnóstico SQL comprobando 0 discrepancias de sucursal entre contratos, empleados y unidades](imagenes/04_fase2/02_diagnostico_sucursal_contrato.png)

*(La sección 4 se completará con la ejecución y evidencias de `03_validacion.sql`.)*
