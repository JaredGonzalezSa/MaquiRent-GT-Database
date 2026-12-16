# MaquiRent GT — Base de Datos (Fases 1 y 2)

**Universidad de San Carlos de Guatemala**  
Facultad de Ingeniería — Escuela de Ciencias y Sistemas  
**Curso:** 0774 — Sistemas de Bases de Datos 1 · Sección N  
**Período:** Escuela de Vacaciones, diciembre 2026  
**Docente:** Ing. Mildred Madai Caballeros Morales  
**Tutor Académico:** Diego Josué Guevara Abaj  
**Grupo:** 14 (`SBD1_G14_2V2026`)

---

## Integrantes

| Carné | Nombre Completo |
|---|---|
| `202500177` | Carlos Alfonzo Jared González Sagastume |
| `202503934` | Diego Enrique Flores Ruiz |
| `202506978` | Cesar Emmanuel Cipriano López |

---

## Descripción General

Proyecto integrador para **MaquiRent GT** en **Oracle Database 26ai Free**, desarrollado en fases progresivas:

- **Fase 1 (Completada):** Diseño conceptual, lógico y relacional normalizado hasta Tercera Forma Normal (3FN) con **17 tablas** y 63 restricciones declarativas (`PK`, `UNIQUE`, `CHECK`, `FK`), implementado mediante `sql/01_ddl.sql` y validado con pruebas positivas (`P1–P5`) y negativas (`N1–N5`).
- **Fase 2 (En curso — Etapa 1 completada):** Carga reproducible de los **15 archivos CSV históricos** en un esquema limpio (`MAQUIRENT_F2`) utilizando tablas auxiliares de preparación (`stg_*`), diagnóstico de integridad previa en SQL, validación integral (`V1–V5`), desarrollo de **12 consultas de reporte** (con fecha de corte **30 de noviembre de 2026**) y **3 vistas reutilizables** para la Fase 3.

### Módulos del Modelo (17 tablas)

- **Ubicación, Sucursales, Personal y Clientes:** `DEPARTAMENTO`, `MUNICIPIO`, `SUCURSAL`, `CARGO`, `EMPLEADO`, `TIPO_DOCUMENTO`, `CLIENTE`.
- **Catálogo y Unidades de Maquinaria:** `CATEGORIA`, `MARCA`, `MODELO`, `UNIDAD_MAQUINARIA`.
- **Contratos de Alquiler y Pagos:** `CONTRATO`, `DETALLE_CONTRATO`, `PAGO`.
- **Devoluciones y Mantenimientos:** `DEVOLUCION`, `DETALLE_DEVOLUCION`, `MANTENIMIENTO`.

---

## Estructura del Repositorio

```text
.
├── Modelo/
│   ├── MaquiRentGT.dmd                  # Proyecto editable de Oracle SQL Data Modeler
│   └── MaquiRentGT/                     # Archivos internos del modelo lógico y relacional
├── data/
│   ├── 01_departamento.csv ... 15_mantenimiento.csv  # 15 archivos históricos de origen (UTF-8)
├── sql/
│   ├── 01_ddl.sql                       # DDL completo (17 tablas, 63 ALTER TABLE) ejecutable en esquema vacío
│   ├── 02_pruebas.sql                   # Pruebas de integridad declarativa de Fase 1 (no mezclar con Fase 2)
│   ├── 02a_staging.sql                  # Creación de las 9 tablas auxiliares stg_* (Fase 2)
│   ├── 02b_diagnostico_staging.sql      # Diagnóstico de integridad previa sobre stg_* antes de migrar
│   ├── 02_carga.sql                     # Transformación SQL y carga definitiva en orden Padre -> Hijo
│   ├── 03_validacion.sql                # Cinco validaciones obligatorias post-carga (V1 a V5)
│   └── 04_vistas.sql                    # Tres vistas solicitadas (vw_disponibilidad_sucursal, vw_equipos_mayor_demanda, vw_saldos_pendientes)
├── Consultas/
│   └── 01.sql ... 12.sql                # Doce reportes gerenciales con fecha de corte 2026-11-30
├── docs/
│   ├── ManualTecnico.md / .pdf          # Manual técnico de Fase 1
│   ├── ManualTecnico_Fase2.md           # Manual técnico de Fase 2 (en progreso)
│   ├── Diccionario.md / .pdf            # Diccionario de datos y dominios Oracle
│   └── imagenes/                        # Diagramas SVG y capturas de evidencia (Fase 1 y Fase 2)
├── 0774_MaquiRent_GT_Fase1.pdf
├── 0774_MaquiRent_GT_Fase2.pdf
└── README.md
```

---

## Herramientas Utilizadas

- **Oracle Database 26ai Free** (contenedor Docker `sbd1-oracle`, puerto `1521`, servicio `FREEPDB1`)
- **Oracle SQL Developer Data Modeler** (modelo lógico, relacional y DDL)
- **Oracle SQL Developer** (importación CSV, scripts de staging/carga, validaciones, consultas y vistas)

---

## Reproducción Paso a Paso — Fase 2 (desde un esquema vacío)

1. **Crear un esquema limpio** conectado como `SYSTEM` en Oracle (`FREEPDB1`):
   ```sql
   CREATE USER MAQUIRENT_F2 IDENTIFIED BY "MaquiRentF2"
     DEFAULT TABLESPACE USERS QUOTA UNLIMITED ON USERS;
   GRANT CREATE SESSION, CREATE TABLE, CREATE VIEW, CREATE SEQUENCE TO MAQUIRENT_F2;
   ```
2. Conectarse con `MAQUIRENT_F2` en **Oracle SQL Developer** y ejecutar con **`F5`**:
   - **`sql/01_ddl.sql`** → crea las 17 tablas y sus restricciones sin errores.
   - **`sql/02a_staging.sql`** → crea las 9 tablas auxiliares `stg_*`.
3. **Importar los 15 CSV de `data/`** mediante el Asistente de Importación de SQL Developer (`UTF8`, delimitador `,`, cabecera activada, método `Insertar`, **`Coincidir por: Posición`**):
   - **Carga directa (6 catálogos base):** `01_departamento.csv → DEPARTAMENTO`, `02_municipio.csv → MUNICIPIO`, `03_sucursal.csv → SUCURSAL`, `06_categoria.csv → CATEGORIA`, `07_marca.csv → MARCA`, `08_modelo.csv → MODELO`.
   - **Carga en staging (9 archivos):** `04_empleado.csv → STG_EMPLEADO`, `05_cliente.csv → STG_CLIENTE`, `09_unidad_maquinaria.csv → STG_UNIDAD_MAQUINARIA`, `10_contrato.csv → STG_CONTRATO`, `11_pago.csv → STG_PAGO`, `12_devolucion.csv → STG_DEVOLUCION`, `13_contrato_unidad.csv → STG_CONTRATO_UNIDAD`, `14_devolucion_unidad.csv → STG_DEVOLUCION_UNIDAD`, `15_mantenimiento.csv → STG_MANTENIMIENTO`.
4. Ejecutar con **`F5`**:
   - **`sql/02b_diagnostico_staging.sql`** → comprueba `0` duplicados, `0` referencias huérfanas y `0` discrepancias de sucursal antes de cargar.
   - **`sql/02_carga.sql`** → transforma dominios (`UPPER`, `REPLACE`, `CASE`), extrae catálogos derivados (`CARGO`, `TIPO_DOCUMENTO`), resuelve `num_serie → cod_unidad`, carga las tablas en orden de dependencia y confirma con `COMMIT`.
   - **`sql/03_validacion.sql`** → ejecuta las cinco validaciones **`V1` a `V5`** (todas en estado `OK`).
5. Ejecutar los reportes de **`Consultas/01.sql` a `12.sql`** y crear las vistas con **`sql/04_vistas.sql`**.

> **Nota sobre Fase 1:** Los datos mínimos y pruebas declarativas de la Fase 1 permanecen aislados en `sql/02_pruebas.sql` y **no deben ejecutarse** dentro del esquema histórico de Fase 2.
