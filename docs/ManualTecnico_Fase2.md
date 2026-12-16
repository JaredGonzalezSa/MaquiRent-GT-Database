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
2. **`sql/02_carga.sql`** — Crea las tablas auxiliares de carga (`stg_*`), ejecuta la limpieza/transformación en SQL y migra los datos en orden de dependencia referencial hacia las 17 tablas definitivas.
3. **`sql/03_validacion.sql`** — Ejecuta las 5 validaciones obligatorias (`V1` a `V5`).
4. **`Consultas/01.sql` a `Consultas/12.sql`** — Ejecuta los 12 reportes solicitados con fecha de corte **30 de noviembre de 2026**.
5. **`sql/04_vistas.sql`** — Crea las tres vistas solicitadas (`vw_disponibilidad_sucursal`, `vw_equipos_mayor_demanda`, `vw_saldos_pendientes`) y comprueba su equivalencia con los reportes 04, 05 y 10.

*(Las secciones 3 a 6 se completarán progresivamente conforme se ejecute y verifique cada etapa.)*
