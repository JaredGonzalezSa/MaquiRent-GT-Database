# MaquiRent GT — Base de Datos (Fase 1)

**Universidad de San Carlos de Guatemala**  
Facultad de Ingeniería — Escuela de Ciencias y Sistemas  
**Curso:** 0774 — Sistemas de Bases de Datos 1 · Sección N  
**Período:** Escuela de Vacaciones, diciembre 2026  
**Docente:** Ing. Mildred Madai Caballeros Morales  
**Tutor Académico:** Diego Josué Guevara Abaj  

---

## Integrantes

| Carné | Nombre Completo |
|---|---|
| `202500177` | Carlos Alfonzo Jared González Sagastume |
| `202503934` | Diego Enrique Flores Ruiz |
| `202506978` | Cesar Emmanuel Cipriano López |

---

## Descripción

Diseño e implementación de la base de datos relacional normalizada hasta Tercera Forma Normal (3FN) para **MaquiRent GT**, orientada a la gestión de sucursales, personal, clientes, catálogo e inventario de maquinaria, contratos de alquiler, pagos, devoluciones y mantenimientos preventivos y correctivos en **Oracle Database**.

El modelo consta de **17 tablas** organizadas en cuatro módulos funcionales:

- **Ubicación, Sucursales, Personal y Clientes:** `DEPARTAMENTO`, `MUNICIPIO`, `SUCURSAL`, `CARGO`, `EMPLEADO`, `TIPO_DOCUMENTO`, `CLIENTE`.
- **Catálogo y Unidades de Maquinaria:** `CATEGORIA`, `MARCA`, `MODELO`, `UNIDAD_MAQUINARIA`.
- **Contratos de Alquiler y Pagos:** `CONTRATO`, `DETALLE_CONTRATO`, `PAGO`.
- **Devoluciones y Mantenimientos:** `DEVOLUCION`, `DETALLE_DEVOLUCION`, `MANTENIMIENTO`.

---

## Estructura del Repositorio

```text
.
├── Modelo/
│   ├── MaquiRentGT.dmd          # Proyecto editable de Oracle SQL Data Modeler
│   └── MaquiRentGT/             # Archivos internos del modelo lógico y relacional
├── sql/
│   ├── 01_ddl.sql               # Script DDL generado desde Oracle SQL Data Modeler
│   └── 02_pruebas.sql           # Datos mínimos y pruebas de integridad (P1-P5 y N1-N5)
├── docs/
│   ├── ManualTecnico.md         # Documentación técnica completa (análisis, 3FN, reglas y evidencia)
│   ├── ManualTecnico.pdf        # Versión PDF del manual técnico
│   ├── Diccionario.md           # Diccionario de datos y dominios Oracle
│   ├── Diccionario.pdf          # Versión PDF del diccionario de datos
│   └── imagenes/                # Diagramas SVG (Chen, compacto, lógico, relacional) y evidencia SQL
└── README.md
```

---

## Herramientas Utilizadas

- **Oracle Database 26ai Free** (contenedor Docker, puerto `1521`, servicio `FREEPDB1`)
- **Oracle SQL Developer Data Modeler** (modelo lógico, transformación al relacional y generación de DDL)
- **Oracle SQL Developer** (ejecución de `01_ddl.sql` y pruebas de integridad)

---

## Ejecución Rápida en Oracle Database

1. Conectarse en **Oracle SQL Developer** a un esquema vacío (por ejemplo `LAB_DB1` en `localhost:1521/FREEPDB1`).
2. Abrir `sql/01_ddl.sql` y ejecutar completo con **`F5`** (*Ejecutar Script*). Se crean las 17 tablas y las 63 sentencias `ALTER TABLE` (`PK`, `UNIQUE`, `CHECK` y `FK`) sin errores.
3. Abrir `sql/02_pruebas.sql` y ejecutar con **`F5`**:
   - **P1–P5** (y bloque complementario de devoluciones y mantenimientos) insertan registros válidos y verifican los valores `DEFAULT`.
   - **N1–N5** comprueban el rechazo esperado (`ORA-00001`, `ORA-02291`, `ORA-01400` y `ORA-02290`) ante violaciones de `PK`, `FK`, `UNIQUE`, `NOT NULL` y `CHECK`.
