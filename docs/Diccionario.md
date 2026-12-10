# Diccionario de Datos — MaquiRent GT (Fase 1)

**Curso:** 0774 — Sistemas de Bases de Datos 1 · Sección N  
**Escuela de Vacaciones — Diciembre 2026**  
**Motor de base de datos:** Oracle Database  

---

## 1. Dominios Generales

| Dominio lógico | Tipo de dato Oracle | Descripción |
|---|---|---|
| Código identificador | `VARCHAR2(20 CHAR)` | Código único alfanumérico de entidades del negocio (ej. `DEP-01`, `SUC-01`, `UNI-001`). |
| Nombre corto / catálogo | `VARCHAR2(100 CHAR)` | Nombre de catálogos, ubicaciones, personas o modelos. |
| Nombre / Razón social | `VARCHAR2(150 CHAR)` | Nombre completo de persona individual o razón social de empresa. |
| Correo electrónico | `VARCHAR2(150 CHAR)` | Dirección de correo electrónico. |
| Dirección | `VARCHAR2(200 CHAR)` | Dirección física de sucursales o clientes. |
| Teléfono | `VARCHAR2(20 CHAR)` | Número telefónico de contacto. |
| Descripción / Observación | `VARCHAR2(500 CHAR)` | Texto descriptivo de modelos, mantenimientos o devoluciones. |
| Fecha | `DATE` | Fecha calendario (formato `YYYY-MM-DD`). |
| Monto / Tarifa (GTQ) | `NUMBER(10, 2)` | Valor monetario en quetzales con dos decimales. |
| Estado / Tipo cerrado | `VARCHAR2(15–25 CHAR)` | Texto restringido a un conjunto cerrado de valores mediante `CHECK`. |

---

## 2. Módulo 1 — Ubicación, Sucursales, Personal y Clientes

### 2.1. `DEPARTAMENTO`
Catálogo de departamentos de Guatemala donde opera la empresa.

| Columna | Tipo Oracle | PK / FK | Nulabilidad | Restricciones / Default | Descripción |
|---|---|---|---|---|---|
| `cod_departamento` | `VARCHAR2(20 CHAR)` | `PK` | `NOT NULL` | `DEPARTAMENTO_PK` | Código único del departamento. |
| `nombre` | `VARCHAR2(100 CHAR)` | — | `NOT NULL` | `UNIQUE` (`DEPARTAMENTO_nombre_UN`) | Nombre único del departamento. |

### 2.2. `MUNICIPIO`
Catálogo de municipios pertenecientes a cada departamento.

| Columna | Tipo Oracle | PK / FK | Nulabilidad | Restricciones / Default | Descripción |
|---|---|---|---|---|---|
| `id_municipio` | `VARCHAR2(20 CHAR)` | `PK` | `NOT NULL` | `MUNICIPIO_PK` | Identificador único del municipio. |
| `nombre_municipio` | `VARCHAR2(100 CHAR)` | — | `NOT NULL` | `UNIQUE(cod_departamento, nombre_municipio)` (`UQ_MUNICIPIO_DEPTO_NOM`) | Nombre del municipio, único dentro de su departamento. |
| `cod_departamento` | `VARCHAR2(20 CHAR)` | `FK` | `NOT NULL` | `MUNICIPIO_DEPARTAMENTO_FK` → `DEPARTAMENTO(cod_departamento)`; `UQ_MUNICIPIO_DEPTO_NOM` | Departamento al que pertenece el municipio. |

### 2.3. `SUCURSAL`
Sedes físicas de MaquiRent GT ubicadas en distintos municipios.

| Columna | Tipo Oracle | PK / FK | Nulabilidad | Restricciones / Default | Descripción |
|---|---|---|---|---|---|
| `cod_sucursal` | `VARCHAR2(20 CHAR)` | `PK` | `NOT NULL` | `SUCURSAL_PK` | Código único de la sucursal. |
| `nombre` | `VARCHAR2(100 CHAR)` | — | `NOT NULL` | — | Nombre comercial de la sucursal. |
| `direccion` | `VARCHAR2(200 CHAR)` | — | `NOT NULL` | — | Dirección física de la sede. |
| `telefono` | `VARCHAR2(20 CHAR)` | — | `NOT NULL` | — | Teléfono de contacto de la sucursal. |
| `id_municipio` | `VARCHAR2(20 CHAR)` | `FK` | `NOT NULL` | `SUCURSAL_MUNICIPIO_FK` → `MUNICIPIO(id_municipio)` | Municipio donde se ubica la sucursal. |

### 2.4. `CARGO`
Catálogo de cargos que desempeñan los empleados de la empresa.

| Columna | Tipo Oracle | PK / FK | Nulabilidad | Restricciones / Default | Descripción |
|---|---|---|---|---|---|
| `cod_cargo` | `VARCHAR2(20 CHAR)` | `PK` | `NOT NULL` | `CARGO_PK` | Código único del cargo. |
| `nombre` | `VARCHAR2(100 CHAR)` | — | `NOT NULL` | `UNIQUE` (`CARGO_nombre_UN`) | Nombre único del cargo. |

### 2.5. `EMPLEADO`
Personal asignado a las sucursales de MaquiRent GT.

| Columna | Tipo Oracle | PK / FK | Nulabilidad | Restricciones / Default | Descripción |
|---|---|---|---|---|---|
| `cod_empleado` | `VARCHAR2(20 CHAR)` | `PK` | `NOT NULL` | `EMPLEADO_PK` | Código único del empleado. |
| `nombre` | `VARCHAR2(100 CHAR)` | — | `NOT NULL` | — | Nombre completo del empleado. |
| `correo` | `VARCHAR2(150 CHAR)` | — | `NOT NULL` | `UNIQUE` (`EMPLEADO_correo_UN`) | Correo electrónico único del empleado. |
| `telefono` | `VARCHAR2(20 CHAR)` | — | `NOT NULL` | — | Teléfono de contacto del empleado. |
| `fecha_contratacion` | `DATE` | — | `NOT NULL` | — | Fecha de ingreso del empleado a la empresa. |
| `cod_sucursal` | `VARCHAR2(20 CHAR)` | `FK` | `NOT NULL` | `EMPLEADO_SUCURSAL_FK` → `SUCURSAL(cod_sucursal)` | Sucursal a la que está asignado el empleado. |
| `cod_cargo` | `VARCHAR2(20 CHAR)` | `FK` | `NOT NULL` | `EMPLEADO_CARGO_FK` → `CARGO(cod_cargo)` | Cargo vigente del empleado. |

### 2.6. `TIPO_DOCUMENTO`
Catálogo de tipos de documento de identificación admitidos para clientes.

| Columna | Tipo Oracle | PK / FK | Nulabilidad | Restricciones / Default | Descripción |
|---|---|---|---|---|---|
| `id_tipo_documento` | `VARCHAR2(20 CHAR)` | `PK` | `NOT NULL` | `TIPO_DOCUMENTO_PK` | Identificador único del tipo de documento. |
| `nombre` | `VARCHAR2(50 CHAR)` | — | `NOT NULL` | `UNIQUE` (`TIPO_DOCUMENTO_nombre_UN`) | Nombre único del documento (ej. `DPI`, `NIT`, `PASAPORTE`). |

### 2.7. `CLIENTE`
Personas individuales o empresas que solicitan alquileres en cualquier sucursal.

| Columna | Tipo Oracle | PK / FK | Nulabilidad | Restricciones / Default | Descripción |
|---|---|---|---|---|---|
| `cod_cliente` | `VARCHAR2(20 CHAR)` | `PK` | `NOT NULL` | `CLIENTE_PK` | Código único del cliente. |
| `tipo_cliente` | `VARCHAR2(20 CHAR)` | — | `NOT NULL` | `CHECK (tipo_cliente IN ('EMPRESA', 'INDIVIDUAL'))` (`CHK_CLIENTE_TIPO`) | Clasificación del cliente. |
| `num_documento` | `VARCHAR2(30 CHAR)` | — | `NOT NULL` | `UNIQUE(id_tipo_documento, num_documento)` (`UQ_CLIENTE_DOCUMENTO`) | Número de documento, único en combinación con `id_tipo_documento`. |
| `nombre_razon_social` | `VARCHAR2(150 CHAR)` | — | `NOT NULL` | — | Nombre completo (individual) o razón social (empresa). |
| `direccion` | `VARCHAR2(200 CHAR)` | — | `NOT NULL` | — | Dirección física del cliente. |
| `telefono` | `VARCHAR2(20 CHAR)` | — | `NOT NULL` | — | Teléfono de contacto del cliente. |
| `correo` | `VARCHAR2(150 CHAR)` | — | `NULL` | — | Correo electrónico opcional del cliente. |
| `id_tipo_documento` | `VARCHAR2(20 CHAR)` | `FK` | `NOT NULL` | `CLIENTE_TIPO_DOCUMENTO_FK` → `TIPO_DOCUMENTO(id_tipo_documento)`; `UQ_CLIENTE_DOCUMENTO` | Tipo de documento de identificación del cliente. |

---

## 3. Módulo 2 — Catálogo de Maquinaria, Unidades y Estados Operativos

### 3.1. `CATEGORIA`
Catálogo de categorías de maquinaria, herramientas y equipos.

| Columna | Tipo Oracle | PK / FK | Nulabilidad | Restricciones / Default | Descripción |
|---|---|---|---|---|---|
| `id_categoria` | `VARCHAR2(20 CHAR)` | `PK` | `NOT NULL` | `CATEGORIA_PK` | Identificador único de la categoría. |
| `nombre` | `VARCHAR2(100 CHAR)` | — | `NOT NULL` | `UNIQUE` (`CATEGORIA_nombre_UN`) | Nombre único de la categoría. |

### 3.2. `MARCA`
Catálogo de fabricantes o marcas de maquinaria.

| Columna | Tipo Oracle | PK / FK | Nulabilidad | Restricciones / Default | Descripción |
|---|---|---|---|---|---|
| `id_marca` | `VARCHAR2(20 CHAR)` | `PK` | `NOT NULL` | `MARCA_PK` | Identificador único de la marca. |
| `nombre` | `VARCHAR2(100 CHAR)` | — | `NOT NULL` | `UNIQUE` (`MARCA_nombre_UN`) | Nombre único de la marca. |

### 3.3. `MODELO`
Catálogo de modelos de maquinaria con su tarifa diaria base de alquiler.

| Columna | Tipo Oracle | PK / FK | Nulabilidad | Restricciones / Default | Descripción |
|---|---|---|---|---|---|
| `cod_modelo` | `VARCHAR2(20 CHAR)` | `PK` | `NOT NULL` | `MODELO_PK` | Código único del modelo. |
| `nombre` | `VARCHAR2(100 CHAR)` | — | `NOT NULL` | — | Nombre comercial del modelo. |
| `descripcion` | `VARCHAR2(500 CHAR)` | — | `NOT NULL` | — | Descripción técnica y características del modelo. |
| `tarifa_diaria` | `NUMBER(10, 2)` | — | `NOT NULL` | `CHECK (tarifa_diaria > 0)` (`chk_tarifa_diaria`) | Tarifa diaria vigente de alquiler en quetzales. |
| `id_categoria` | `VARCHAR2(20 CHAR)` | `FK` | `NOT NULL` | `MODELO_CATEGORIA_FK` → `CATEGORIA(id_categoria)` | Categoría que clasifica el modelo. |
| `id_marca` | `VARCHAR2(20 CHAR)` | `FK` | `NOT NULL` | `MODELO_MARCA_FK` → `MARCA(id_marca)` | Marca fabricante del modelo. |

### 3.4. `UNIDAD_MAQUINARIA`
Unidades físicas individuales disponibles en el inventario de cada sucursal.

| Columna | Tipo Oracle | PK / FK | Nulabilidad | Restricciones / Default | Descripción |
|---|---|---|---|---|---|
| `cod_unidad` | `VARCHAR2(20 CHAR)` | `PK` | `NOT NULL` | `UNIDAD_MAQUINARIA_PK` | Código único de la unidad física. |
| `num_serie` | `VARCHAR2(50 CHAR)` | — | `NOT NULL` | `UNIQUE` (`UNIDAD_MAQUINARIA_num_serie_UN`) | Número de serie único de fábrica de la unidad. |
| `fecha_adquisicion` | `DATE` | — | `NOT NULL` | — | Fecha de compra o incorporación de la unidad al inventario. |
| `estado_operativo` | `VARCHAR2(25 CHAR)` | — | `NOT NULL` | `DEFAULT 'DISPONIBLE'`; `CHECK (estado_operativo IN ('ALQUILADA', 'DISPONIBLE', 'EN_MANTENIMIENTO', 'FUERA_DE_SERVICIO'))` (`chk_estado_operativo`) | Estado operativo actual de la unidad. |
| `cod_modelo` | `VARCHAR2(20 CHAR)` | `FK` | `NOT NULL` | `UNIDAD_MAQUINARIA_MODELO_FK` → `MODELO(cod_modelo)` | Modelo al que corresponde la unidad física. |
| `cod_sucursal` | `VARCHAR2(20 CHAR)` | `FK` | `NOT NULL` | `UNIDAD_MAQUINARIA_SUCURSAL_FK` → `SUCURSAL(cod_sucursal)` | Sucursal a la que está asignada la unidad. |

---

## 4. Módulo 3 — Contratos de Alquiler, Detalle y Pagos

### 4.1. `CONTRATO`
Contratos de alquiler de maquinaria generados para un cliente por un empleado responsable. La sucursal del contrato corresponde a la sucursal del empleado responsable.

| Columna | Tipo Oracle | PK / FK | Nulabilidad | Restricciones / Default | Descripción |
|---|---|---|---|---|---|
| `num_contrato` | `VARCHAR2(20 CHAR)` | `PK` | `NOT NULL` | `CONTRATO_PK` | Número único identificador del contrato de alquiler. |
| `fecha_inicio` | `DATE` | — | `NOT NULL` | — | Fecha de inicio del período de alquiler. |
| `fecha_prevista_devolucion` | `DATE` | — | `NOT NULL` | `CHECK (fecha_prevista_devolucion >= fecha_inicio)` (`CHK_CONTRATO_FECHAS`) | Fecha prevista de devolución de la maquinaria. |
| `estado` | `VARCHAR2(20 CHAR)` | — | `NOT NULL` | `DEFAULT 'ACTIVO'`; `CHECK (estado IN ('ACTIVO', 'ANULADO', 'FINALIZADO'))` (`CHK_CONTRATO_ESTADO`) | Estado actual del contrato. |
| `cod_cliente` | `VARCHAR2(20 CHAR)` | `FK` | `NOT NULL` | `CONTRATO_CLIENTE_FK` → `CLIENTE(cod_cliente)` | Cliente que solicita el alquiler. |
| `cod_empleado` | `VARCHAR2(20 CHAR)` | `FK` | `NOT NULL` | `CONTRATO_EMPLEADO_FK` → `EMPLEADO(cod_empleado)` | Empleado responsable que genera el contrato (determina también la sede). |

### 4.2. `DETALLE_CONTRATO`
Entidad asociativa que registra las unidades físicas incluidas en cada contrato y la tarifa diaria histórica aplicada a cada unidad.

| Columna | Tipo Oracle | PK / FK | Nulabilidad | Restricciones / Default | Descripción |
|---|---|---|---|---|---|
| `num_contrato` | `VARCHAR2(20 CHAR)` | `PK`, `FK` | `NOT NULL` | `DETALLE_CONTRATO_PK`; `DETALLE_CONTRATO_CONTRATO_FK` → `CONTRATO(num_contrato)` | Contrato al que pertenece la línea de alquiler. |
| `cod_unidad` | `VARCHAR2(20 CHAR)` | `PK`, `FK` | `NOT NULL` | `DETALLE_CONTRATO_PK`; `FK_DETALLE_UNIDAD` → `UNIDAD_MAQUINARIA(cod_unidad)` | Unidad de maquinaria incluida en el contrato (solo una vez por contrato). |
| `tarifa_aplicada` | `NUMBER(10, 2)` | — | `NOT NULL` | `CHECK (tarifa_aplicada > 0)` (`chk_tarifa_aplicada`) | Tarifa diaria en quetzales aplicada históricamente a la unidad en este contrato. |

### 4.3. `PAGO`
Abonos realizados por el cliente hacia un contrato durante el alquiler o después de su finalización.

| Columna | Tipo Oracle | PK / FK | Nulabilidad | Restricciones / Default | Descripción |
|---|---|---|---|---|---|
| `cod_pago` | `VARCHAR2(20 CHAR)` | `PK` | `NOT NULL` | `PAGO_PK` | Código único del registro de pago. |
| `fecha_pago` | `DATE` | — | `NOT NULL` | — | Fecha en que se recibe el abono. |
| `monto` | `NUMBER(10, 2)` | — | `NOT NULL` | `CHECK (monto > 0)` (`CHK_PAGO_MONTO`) | Monto abonado en quetzales (estrictamente positivo). |
| `metodo_pago` | `VARCHAR2(20 CHAR)` | — | `NOT NULL` | `DEFAULT 'EFECTIVO'`; `CHECK (metodo_pago IN ('EFECTIVO', 'TARJETA', 'TRANSFERENCIA'))` (`chk_metodo_pago`) | Método de pago utilizado por el cliente. |
| `num_contrato` | `VARCHAR2(20 CHAR)` | `FK` | `NOT NULL` | `PAGO_CONTRATO_FK` → `CONTRATO(num_contrato)` | Contrato al que se acredita el pago. |

---

## 5. Módulo 4 — Devoluciones, Inspección y Mantenimientos

### 5.1. `DEVOLUCION`
Recepción única donde el cliente devuelve la totalidad de las unidades incluidas en un contrato.

| Columna | Tipo Oracle | PK / FK | Nulabilidad | Restricciones / Default | Descripción |
|---|---|---|---|---|---|
| `cod_devolucion` | `VARCHAR2(20 CHAR)` | `PK` | `NOT NULL` | `DEVOLUCION_PK` | Código único del registro de devolución. |
| `fecha_devolucion` | `DATE` | — | `NOT NULL` | — | Fecha real en que el cliente devuelve la maquinaria. |
| `num_contrato` | `VARCHAR2(20 CHAR)` | `FK` | `NOT NULL` | `DEVOLUCION_CONTRATO_FK` → `CONTRATO(num_contrato)`; `UNIQUE` (`DEVOLUCION_num_contrato_UN`) | Contrato al que corresponde la devolución (máximo una por contrato). |
| `cod_empleado` | `VARCHAR2(20 CHAR)` | `FK` | `NOT NULL` | `DEVOLUCION_EMPLEADO_FK` → `EMPLEADO(cod_empleado)` | Empleado de la sede que recibe e inspecciona la devolución. |

### 5.2. `DETALLE_DEVOLUCION`
Entidad asociativa que registra el resultado de la inspección individual de cada unidad recibida en una devolución. Separarla de `DETALLE_CONTRATO` evita columnas nulas durante el alquiler y en contratos anulados, y permite exigir la condición como obligatoria al recibir cada unidad.

| Columna | Tipo Oracle | PK / FK | Nulabilidad | Restricciones / Default | Descripción |
|---|---|---|---|---|---|
| `cod_devolucion` | `VARCHAR2(20 CHAR)` | `PK`, `FK` | `NOT NULL` | `DETALLE_DEVOLUCION_PK`; `FK_DETDEV_DEVOLUCION` → `DEVOLUCION(cod_devolucion)` | Devolución a la que pertenece la inspección. |
| `cod_unidad` | `VARCHAR2(20 CHAR)` | `PK`, `FK` | `NOT NULL` | `DETALLE_DEVOLUCION_PK`; `FK_DETDEV_UNIDAD` → `UNIDAD_MAQUINARIA(cod_unidad)` | Unidad física inspeccionada (una sola vez por devolución). |
| `condicion` | `VARCHAR2(15 CHAR)` | — | `NOT NULL` | `CHECK (condicion IN ('BUENA', 'DANADA'))` (`chk_condicion`) | Condición física verificada al momento de la recepción. |
| `observaciones` | `VARCHAR2(500 CHAR)` | — | `NULL` | — | Observaciones opcionales sobre el estado o daños de la unidad. |

### 5.3. `MANTENIMIENTO`
Intervenciones preventivas o correctivas realizadas sobre unidades de maquinaria.

| Columna | Tipo Oracle | PK / FK | Nulabilidad | Restricciones / Default | Descripción |
|---|---|---|---|---|---|
| `cod_mantenimiento` | `VARCHAR2(20 CHAR)` | `PK` | `NOT NULL` | `MANTENIMIENTO_PK` | Código único de la intervención de mantenimiento. |
| `tipo` | `VARCHAR2(20 CHAR)` | — | `NOT NULL` | `CHECK (tipo IN ('CORRECTIVO', 'PREVENTIVO'))` (`chk_tipo`) | Tipo de mantenimiento realizado. |
| `fecha_inicio` | `DATE` | — | `NOT NULL` | — | Fecha de inicio de la intervención. |
| `fecha_fin` | `DATE` | — | `NULL` | `CHECK (fecha_fin IS NULL OR fecha_fin >= fecha_inicio)` (`CHK_MANT_FECHAS`); `CHK_MANT_CIERRE` | Fecha de finalización; `NULL` mientras la intervención está `EN_PROCESO`. |
| `descripcion` | `VARCHAR2(500 CHAR)` | — | `NOT NULL` | — | Descripción técnica de los trabajos realizados o requeridos. |
| `costo` | `NUMBER(10, 2)` | — | `NULL` | `CHECK (costo IS NULL OR costo >= 0)` (`CHK_MANT_COSTO`); `CHK_MANT_CIERRE` | Costo definitivo en quetzales; se registra al concluir la intervención (`NULL` si está `EN_PROCESO`). |
| `estado` | `VARCHAR2(25 CHAR)` | — | `NOT NULL` | `DEFAULT 'EN_PROCESO'`; `CHECK (estado IN ('COMPLETADO_EXITO', 'COMPLETADO_SIN_EXITO', 'EN_PROCESO'))` (`CHK_MANT_ESTADO`); `CHK_MANT_CIERRE` | Estado actual de la intervención. |
| `cod_empleado` | `VARCHAR2(20 CHAR)` | `FK` | `NOT NULL` | `MANTENIMIENTO_EMPLEADO_FK` → `EMPLEADO(cod_empleado)` | Empleado responsable de ejecutar o supervisar la intervención. |
| `cod_devolucion` | `VARCHAR2(20 CHAR)` | `FK` | `NULL` | `MANTENIMIENTO_DEVOLUCION_FK` → `DEVOLUCION(cod_devolucion)`; `CHECK ((tipo = 'PREVENTIVO' AND cod_devolucion IS NULL) OR (tipo = 'CORRECTIVO'))` (`CHK_MANT_TIPO_DEV`) | Devolución origen cuando el mantenimiento correctivo deriva de daños al devolver; `NULL` en preventivos. |
| `cod_unidad` | `VARCHAR2(20 CHAR)` | `FK` | `NOT NULL` | `FK_MANT_UNIDAD` → `UNIDAD_MAQUINARIA(cod_unidad)` | Unidad física atendida (obligatorio en preventivos y correctivos). |
