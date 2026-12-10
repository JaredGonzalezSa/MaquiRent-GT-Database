# Manual Técnico — MaquiRent GT (Fase 1)

**Curso:** 0774 — Sistemas de Bases de Datos 1 · Sección N  
**Escuela de Vacaciones — Diciembre 2026**  
**Universidad de San Carlos de Guatemala** — Facultad de Ingeniería · Escuela de Ciencias y Sistemas  
**Docente:** Ing. Mildred Madai Caballeros Morales  
**Tutor Académico:** Diego Josué Guevara Abaj  

---

## Integrantes y Aportes

| Carné | Nombre Completo | Aportes |
|---|---|---|
| `202500177` | Carlos Alfonzo Jared González Sagastume | Análisis del problema, identificación de reglas de negocio y diagramas en notación Chen (en equipo); apoyo en el traslado a Oracle SQL Data Modeler; configuración de restricciones en Data Modeler, modelo conceptual integrado y boceto del modelo relacional. |
| `202503934` | Diego Enrique Flores Ruiz | Análisis del problema, identificación de reglas de negocio y diagramas en notación Chen (en equipo); apoyo en el traslado a Oracle SQL Data Modeler; ejecución y verificación de pruebas positivas en Oracle Database. |
| `202506978` | Cesar Emmanuel Cipriano López | Análisis del problema, identificación de reglas de negocio y diagramas en notación Chen (en equipo); apoyo en el traslado a Oracle SQL Data Modeler; ejecución y verificación de pruebas negativas en Oracle Database. |

---

## 1. Análisis del Enunciado

### 1.1. Módulo 1 — Ubicación, Sucursales, Personal y Clientes

| Fragmento del enunciado | Elemento identificado |
|---|---|
| *"Los departamentos se identifican por código y nombre"* | Entidad `DEPARTAMENTO` con identificador `cod_departamento` y atributo único `nombre`. |
| *"los municipios por su nombre dentro del departamento"* | Entidad `MUNICIPIO` con clave sustituta `id_municipio` y clave candidata natural `(cod_departamento, nombre_municipio)`. |
| *"De cada sucursal se registra su código, nombre, dirección y teléfono"* | Entidad `SUCURSAL` con identificador `cod_sucursal` y atributos `nombre`, `direccion`, `telefono`. Relación con `MUNICIPIO`. |
| *"Cada sede cuenta con empleados que desempeñan distintos cargos"* | Entidad catálogo `CARGO` y entidad `EMPLEADO`, relacionadas con `SUCURSAL` y `CARGO`. |
| *"De ellos se requiere conocer su código, nombre, correo electrónico único, teléfono, fecha de contratación, cargo y sucursal asignada"* | Entidad `EMPLEADO` con identificador `cod_empleado`, clave candidata `correo` (`UNIQUE`), `nombre`, `telefono` y `fecha_contratacion`. |
| *"ofrece sus servicios tanto a personas individuales como a empresas"* | Atributo `tipo_cliente` en `CLIENTE` restringido a `INDIVIDUAL` o `EMPRESA`. |
| *"Para cada cliente se registra su código, tipo de cliente, tipo y número de documento de identificación, nombre completo o razón social, dirección, teléfono y correo electrónico opcional"* | Entidad `CLIENTE` con identificador `cod_cliente`, atributos de contacto (`correo` opcional) y relación con la entidad catálogo `TIPO_DOCUMENTO`. |
| *"El documento identifica al cliente según su tipo y número"* | Clave candidata compuesta `(id_tipo_documento, num_documento)` con restricción `UNIQUE`. |
| *"Los clientes pueden solicitar alquileres en cualquiera de las sucursales"* | `CLIENTE` no tiene relación directa con `SUCURSAL`; la sede se asocia en cada contrato. |

#### Reglas que deben conservarse (Módulo 1)
- Cada departamento se identifica por `cod_departamento` y no puede repetirse `nombre`.
- Un municipio no puede repetir `nombre_municipio` dentro del mismo departamento, aunque el mismo nombre sí puede existir en departamentos distintos.
- Cada sucursal pertenece exactamente a un municipio. Un municipio puede existir sin sucursales.
- Cada empleado pertenece exactamente a una sucursal y desempeña un único cargo vigente.
- Un cargo y una sucursal pueden existir registrados sin empleados asignados.
- El `correo` de cada empleado debe ser único.
- Cada cliente tiene un `cod_cliente` único y una combinación única de `(id_tipo_documento, num_documento)`.
- El campo `correo` en `CLIENTE` es opcional (`NULL` permitido).

---

### 1.2. Módulo 2 — Catálogo de Maquinaria, Unidades y Estados Operativos

| Fragmento del enunciado | Elemento identificado |
|---|---|
| *"La maquinaria se clasifica por categorías, marcas y modelos"* | Entidades catálogo `CATEGORIA`, `MARCA` y `MODELO`. |
| *"Cada modelo cuenta con un código, nombre, descripción y tarifa diaria de alquiler en quetzales"* | Entidad `MODELO` con identificador `cod_modelo`, `nombre`, `descripcion` obligatoria y `tarifa_diaria` positiva (`> 0`). |
| *"La empresa puede disponer de varias unidades de un mismo modelo, por lo que necesita identificar cada unidad física mediante su propio código y número de serie"* | Entidad `UNIDAD_MAQUINARIA` con identificador `cod_unidad` y clave candidata `num_serie` (`UNIQUE`). |
| *"además de conocer su fecha de adquisición, sucursal asignada y estado operativo"* | Atributos `fecha_adquisicion` y `estado_operativo` en `UNIDAD_MAQUINARIA`, y relación con `SUCURSAL`. |
| *"Una unidad de maquinaria puede encontrarse disponible, alquilada, en mantenimiento o fuera de servicio"* | Restricción de dominio `CHECK` sobre `estado_operativo` con valor por defecto `'DISPONIBLE'`. |
| *"Para realizar un alquiler, la sucursal debe contar con las unidades solicitadas en estado disponible"* | Regla operativa de validación adicional al momento de registrar un alquiler. |

#### Reglas que deben conservarse (Módulo 2)
- Los nombres de `CATEGORIA` y `MARCA` no se repiten (`UNIQUE`).
- La `tarifa_diaria` de cada modelo debe ser estrictamente mayor que cero.
- Cada unidad física tiene un `cod_unidad` único y un `num_serie` único (`UNIQUE`).
- Toda unidad física corresponde exactamente a un modelo y está asignada exactamente a una sucursal (sin traslados entre sucursales en Fase 1).
- El `estado_operativo` solo admite los valores `DISPONIBLE`, `ALQUILADA`, `EN_MANTENIMIENTO` o `FUERA_DE_SERVICIO`, tomando `'DISPONIBLE'` por defecto al registrar una unidad nueva.
- Pueden existir categorías sin modelos, marcas sin modelos, modelos sin unidades registradas y sucursales sin maquinaria asignada.

---

### 1.3. Módulo 3 — Contratos de Alquiler, Detalle y Pagos

| Fragmento del enunciado | Elemento identificado |
|---|---|
| *"un empleado de la sucursal genera un contrato de alquiler identificado por un número, en el que se registra el cliente, la sede, el empleado responsable, la fecha de inicio y la fecha prevista de devolución"* | Entidad `CONTRATO` con identificador `num_contrato`, `fecha_inicio`, `fecha_prevista_devolucion` y relaciones con `CLIENTE` y `EMPLEADO` (la sede se obtiene mediante la sucursal del empleado responsable). |
| *"Un contrato puede incluir una o varias unidades de maquinaria y encontrarse activo, finalizado o anulado"* | Asociación `N:M` entre `CONTRATO` y `UNIDAD_MAQUINARIA` (resuelta por `DETALLE_CONTRATO`) y atributo `estado` con `CHECK` y `DEFAULT 'ACTIVO'`. |
| *"Los contratos anulados corresponden a operaciones en las que no se entregaron equipos ni se recibieron pagos. Los contratos anulados podrán conservar las unidades solicitadas, sin afectar su disponibilidad"* | Reglas de validación adicional sobre el estado `ANULADO`. |
| *"La tarifa aplicada a cada unidad debe conservarse como parte del historial del contrato, independientemente de cambios posteriores en el catálogo"* | Atributo `tarifa_aplicada` en `DETALLE_CONTRATO` (`CHECK > 0`). |
| *"El importe se determina según la tarifa aplicada y la diferencia en días calendario entre las fechas contratadas, considerando un mínimo de un día"* | Atributo derivado `importe_total` en `CONTRATO` (no se almacena físicamente; se calcula por consulta). |
| *"Los clientes pueden realizar uno o varios abonos durante el alquiler o después de su finalización, hasta completar el importe contratado, utilizando efectivo, tarjeta o transferencia bancaria. De cada pago se registra su código, fecha, monto y método utilizado"* | Entidad `PAGO` con `cod_pago`, `fecha_pago`, `monto` (`CHECK > 0`) y `metodo_pago` (`CHECK` y `DEFAULT 'EFECTIVO'`), relacionada `1:N` con `CONTRATO`. |
| *"La empresa permite finalizar un alquiler aunque existan saldos pendientes de pago"* | Un contrato `FINALIZADO` puede seguir recibiendo registros en `PAGO` hasta cubrir su importe. |

#### Reglas que deben conservarse (Módulo 3)
- En `CONTRATO`, `fecha_prevista_devolucion >= fecha_inicio` (restricción declarativa `CHECK`).
- El `estado` del contrato solo admite `ACTIVO`, `FINALIZADO` o `ANULADO`, con valor por defecto `'ACTIVO'`.
- Una unidad puede aparecer como máximo una vez dentro de un mismo contrato: PK compuesta `(num_contrato, cod_unidad)` en `DETALLE_CONTRATO`.
- La `tarifa_aplicada` y el `monto` de cada pago deben ser estrictamente mayores que cero (`CHECK`).
- El `metodo_pago` solo admite `EFECTIVO`, `TARJETA` o `TRANSFERENCIA`, con valor por defecto `'EFECTIVO'`.
- **Validaciones adicionales (no garantizadas solo por restricciones declarativas):**
  1. Todo contrato debe tener al menos una unidad en `DETALLE_CONTRATO`.
  2. Las unidades agregadas a un contrato `ACTIVO` deben encontrarse en estado `DISPONIBLE` y pertenecer a la misma sucursal del empleado responsable.
  3. Un contrato `ANULADO` no puede tener registros asociados en `PAGO` ni en devolución, y no altera el `estado_operativo` de las unidades listadas.
  4. La suma de `PAGO.monto` de un contrato no debe exceder su importe contratado calculado (`SUM(tarifa_aplicada * GREATEST(1, fecha_prevista_devolucion - fecha_inicio))`).

---

### 1.4. Módulo 4 — Devoluciones, Inspección y Mantenimientos

| Fragmento del enunciado | Elemento identificado |
|---|---|
| *"El cliente debe devolver la totalidad de las unidades incluidas en el contrato en una sola recepción. La sucursal registra su código, fecha real de devolución y empleado receptor de la sede"* | Entidad `DEVOLUCION` con `cod_devolucion`, `fecha_devolucion`, `num_contrato` (`FK`, `UNIQUE`, relación `1:0..1`) y `cod_empleado` (`FK`). |
| *"Durante este proceso se inspecciona cada unidad y se registra su condición (buena o dañada) y las observaciones, si las hay"* | Entidad asociativa `DETALLE_DEVOLUCION` con PK compuesta `(cod_devolucion, cod_unidad)`, `condicion` (`NOT NULL`, `CHECK`) y `observaciones` opcional. |
| *"Los equipos recibidos en buen estado quedan disponibles, los que presentan daños pasan a mantenimiento y requieren una intervención correctiva asociada a la devolución"* | Transición operativa del estado de `UNIDAD_MAQUINARIA` y relación opcional `DEVOLUCION` – `MANTENIMIENTO` (`cod_devolucion` FK nullable). |
| *"La empresa realiza mantenimientos preventivos y correctivos. De cada intervención se registra su código, unidad atendida, tipo, empleado responsable de la sucursal, fechas de inicio y finalización, descripción, costo y estado (en proceso, completado satisfactoriamente o completado sin éxito)"* | Entidad `MANTENIMIENTO` con `cod_mantenimiento`, `cod_unidad` (`FK`, `NOT NULL`), `cod_empleado` (`FK`), `tipo`, `fecha_inicio`, `fecha_fin`, `descripcion`, `costo` y `estado`. |
| *"El costo definitivo se registra al concluir la intervención"* | `fecha_fin` y `costo` permiten `NULL` mientras `estado = 'EN_PROCESO'`, y son obligatorios (`NOT NULL`) al cambiar a `COMPLETADO_EXITO` o `COMPLETADO_SIN_EXITO` (`CHECK`). |
| *"Una unidad no puede estar alquilada y en mantenimiento simultáneamente ni tener varias intervenciones en proceso. Al completar un mantenimiento satisfactoriamente, la maquinaria vuelve a estar disponible, si la intervención no es satisfactoria, queda fuera de servicio"* | Reglas operativas de validación adicional sobre concurrencia y transición de `estado_operativo`. |

#### Justificación de diseño: separación de `DETALLE_DEVOLUCION`
Aunque los equipos inspeccionados en una devolución son los mismos del contrato, separar `DETALLE_DEVOLUCION` de `DETALLE_CONTRATO` responde a tres criterios técnicos:
1. **Eventos distintos en el tiempo:** `DETALLE_CONTRATO` registra el acuerdo inicial y la tarifa histórica pactada; `DETALLE_DEVOLUCION` registra el hecho posterior de la recepción e inspección física.
2. **Eliminación de nulos estructurales:** Colocar `condicion` y `observaciones` en `DETALLE_CONTRATO` obligaría a permitir `NULL` en `condicion` durante todo el alquiler y los dejaría permanentemente vacíos en contratos anulados. En `DETALLE_DEVOLUCION`, `condicion` es `NOT NULL` de forma declarativa.
3. **Trazabilidad directa:** Cada línea inspeccionada se identifica por `(cod_devolucion, cod_unidad)`, garantizando que cada unidad se inspecciona exactamente una vez en esa recepción.

#### Reglas que deben conservarse (Módulo 4)
- Un contrato puede tener como máximo una devolución (`UNIQUE(num_contrato)` en `DEVOLUCION`).
- En `DETALLE_DEVOLUCION`, `condicion` es obligatoria y solo admite `'BUENA'` o `'DANADA'`; `observaciones` es opcional.
- En `MANTENIMIENTO`, `cod_unidad` es siempre obligatorio tanto para mantenimientos preventivos como correctivos.
- Un mantenimiento `PREVENTIVO` no puede asociarse a una devolución (`CHECK: tipo = 'PREVENTIVO' → cod_devolucion IS NULL`).
- En `MANTENIMIENTO`, `fecha_fin >= fecha_inicio` cuando existe, y `costo >= 0` cuando existe.
- Mientras `estado = 'EN_PROCESO'`, `fecha_fin` y `costo` deben ser `NULL`; cuando `estado` es `COMPLETADO_EXITO` o `COMPLETADO_SIN_EXITO`, ambos son obligatorios (`CHECK`).
- **Validaciones adicionales (no garantizadas solo por restricciones declarativas):**
  1. Solo pueden registrarse devoluciones para contratos que hayan estado `ACTIVO` (nunca para un contrato `ANULADO`), y al registrar la devolución el contrato pasa a `FINALIZADO`.
  2. `fecha_devolucion` debe ser mayor o igual a `CONTRATO.fecha_inicio`.
  3. El empleado receptor de `DEVOLUCION` y el empleado responsable de `MANTENIMIENTO` deben pertenecer a la misma sucursal del contrato o de la unidad atendida.
  4. Las unidades registradas en `DETALLE_DEVOLUCION` deben coincidir exactamente con todas las unidades del `DETALLE_CONTRATO` asociado (sin devoluciones parciales ni unidades de otro contrato).
  5. Toda unidad inspeccionada como `DANADA` debe pasar a `EN_MANTENIMIENTO` y contar con una intervención `CORRECTIVO` vinculada a esa `cod_devolucion`; las recibidas en condición `BUENA` vuelven a `DISPONIBLE`.
  6. Cuando `MANTENIMIENTO.cod_devolucion IS NOT NULL`, el par `(cod_devolucion, cod_unidad)` debe existir en `DETALLE_DEVOLUCION` con `condicion = 'DANADA'`.
  7. Una unidad no puede estar en un contrato `ACTIVO` y en un mantenimiento `EN_PROCESO` simultáneamente, ni tener más de un registro `EN_PROCESO` en `MANTENIMIENTO`.
  8. Al concluir un mantenimiento, `UNIDAD_MAQUINARIA.estado_operativo` debe actualizarse a `DISPONIBLE` (si `COMPLETADO_EXITO`) o `FUERA_DE_SERVICIO` (si `COMPLETADO_SIN_EXITO`).

---

## 2. Identificación de Entidades y Atributos (Notación de Chen)

### 2.1. Módulo 1 — Ubicación, Sucursales, Personal y Clientes

![Figura 1. Entidades explícitas del Módulo 1 en notación de Chen](imagenes/01_analisis_modulos/mod1_01_entidades_chen.svg)

*Figura 1. Entidades explícitas del Módulo 1 en notación de Chen.*

| Entidad | Identificador | Clave candidata adicional | Atributos adicionales |
|---|---|---|---|
| `DEPARTAMENTO` | `cod_departamento` | `nombre` | — |
| `MUNICIPIO` | `id_municipio` | `(cod_departamento, nombre_municipio)` | `nombre_municipio` |
| `SUCURSAL` | `cod_sucursal` | — | `nombre`, `direccion`, `telefono` |
| `CARGO` | `cod_cargo` | `nombre` | — |
| `EMPLEADO` | `cod_empleado` | `correo` | `nombre`, `telefono`, `fecha_contratacion` |
| `TIPO_DOCUMENTO` | `id_tipo_documento` | `nombre` | — |
| `CLIENTE` | `cod_cliente` | `(id_tipo_documento, num_documento)` | `tipo_cliente`, `num_documento`, `nombre_razon_social`, `direccion`, `telefono`, `correo` *(opcional)* |

---

### 2.2. Módulo 2 — Catálogo de Maquinaria, Unidades y Estados Operativos

![Figura 2. Entidades explícitas del Módulo 2 en notación de Chen](imagenes/01_analisis_modulos/mod2_01_entidades_chen.svg)

*Figura 2. Entidades explícitas del Módulo 2 en notación de Chen.*

| Entidad | Identificador | Clave candidata adicional | Atributos adicionales |
|---|---|---|---|
| `CATEGORIA` | `id_categoria` | `nombre` | — |
| `MARCA` | `id_marca` | `nombre` | — |
| `MODELO` | `cod_modelo` | — | `nombre`, `descripcion`, `tarifa_diaria` |
| `UNIDAD_MAQUINARIA` | `cod_unidad` | `num_serie` | `fecha_adquisicion`, `estado_operativo` |

---

### 2.3. Módulo 3 — Contratos de Alquiler, Detalle y Pagos

![Figura 5. Entidades explícitas y entidad asociativa del Módulo 3 en notación de Chen](imagenes/01_analisis_modulos/mod3_01_entidades_chen.svg)

*Figura 5. Entidades `CONTRATO`, `PAGO` y resolución de la relación `N:M` mediante `DETALLE_CONTRATO`.*

| Entidad | Identificador | Clave candidata adicional | Atributos adicionales |
|---|---|---|---|
| `CONTRATO` | `num_contrato` | — | `fecha_inicio`, `fecha_prevista_devolucion`, `estado`, `importe_total` *(derivado)* |
| `DETALLE_CONTRATO` *(asociativa)* | `(num_contrato, cod_unidad)` | — | `tarifa_aplicada` |
| `PAGO` | `cod_pago` | — | `fecha_pago`, `monto`, `metodo_pago` |

---

### 2.4. Módulo 4 — Devoluciones, Inspección y Mantenimientos

![Figura 7. Entidades explícitas y entidad asociativa del Módulo 4 en notación de Chen](imagenes/01_analisis_modulos/mod4_01_entidades_chen.svg)

*Figura 7. Entidades `DEVOLUCION`, `MANTENIMIENTO` y resolución de la inspección `N:M` mediante `DETALLE_DEVOLUCION`.*

| Entidad | Identificador | Clave candidata adicional | Atributos adicionales |
|---|---|---|---|
| `DEVOLUCION` | `cod_devolucion` | `num_contrato` *(en modelo lógico)* | `fecha_devolucion` |
| `DETALLE_DEVOLUCION` *(asociativa)* | `(cod_devolucion, cod_unidad)` | — | `condicion`, `observaciones` *(opcional)* |
| `MANTENIMIENTO` | `cod_mantenimiento` | — | `tipo`, `fecha_inicio`, `fecha_fin` *(opcional)*, `descripcion`, `costo` *(opcional)*, `estado` |

En esta etapa solo se representan entidades y sus atributos propios, sin incluir claves foráneas.

---

## 3. Identificación de Relaciones

### 3.1. Módulo 1 — Ubicación, Sucursales, Personal y Clientes

![Figura 3. Instancias de prueba y cardinalidades del Módulo 1](imagenes/01_analisis_modulos/mod1_02_relaciones_instancias.svg)

*Figura 3. Instancias y cardinalidades del Módulo 1. Los registros marcados con asterisco (`*`) son casos hipotéticos.*

- **`DEPARTAMENTO` contiene `MUNICIPIO`:** Un departamento puede contener cero o varios municipios (`0..N`). Cada municipio pertenece exactamente a un departamento (`1..1`). Relación `1:N`; `DEPARTAMENTO` tiene participación parcial y `MUNICIPIO`, total.
- **`MUNICIPIO` ubica `SUCURSAL`:** Un municipio puede ubicar cero o varias sucursales (`0..N`). Cada sucursal pertenece exactamente a un municipio (`1..1`). Relación `1:N`; `MUNICIPIO` tiene participación parcial y `SUCURSAL`, total.
- **`SUCURSAL` asigna `EMPLEADO`:** Una sucursal puede tener cero o varios empleados asignados (`0..N`). Cada empleado está asignado exactamente a una sucursal (`1..1`). Relación `1:N`; `SUCURSAL` tiene participación parcial y `EMPLEADO`, total.
- **`CARGO` clasifica `EMPLEADO`:** Un cargo puede estar asociado a cero o varios empleados (`0..N`). Cada empleado desempeña exactamente un cargo (`1..1`). Relación `1:N`; `CARGO` tiene participación parcial y `EMPLEADO`, total.
- **`TIPO_DOCUMENTO` identifica `CLIENTE`:** Un tipo de documento puede aparecer en cero o varios clientes (`0..N`). Cada cliente registra exactamente un tipo de documento (`1..1`). Relación `1:N`; `TIPO_DOCUMENTO` tiene participación parcial y `CLIENTE`, total.

#### Resumen de cardinalidades — Módulo 1

| Relación | Por cada entidad izquierda | Por cada entidad derecha | Tipo |
|---|---|---|---|
| `DEPARTAMENTO` – `MUNICIPIO` | `0..N` municipios | `1..1` departamento | `1:N` |
| `MUNICIPIO` – `SUCURSAL` | `0..N` sucursales | `1..1` municipio | `1:N` |
| `SUCURSAL` – `EMPLEADO` | `0..N` empleados | `1..1` sucursal | `1:N` |
| `CARGO` – `EMPLEADO` | `0..N` empleados | `1..1` cargo | `1:N` |
| `TIPO_DOCUMENTO` – `CLIENTE` | `0..N` clientes | `1..1` tipo de documento | `1:N` |

---

### 3.2. Módulo 2 — Catálogo de Maquinaria, Unidades y Estados Operativos

![Figura 4. Instancias de prueba y cardinalidades del Módulo 2](imagenes/01_analisis_modulos/mod2_02_relaciones_instancias.svg)

*Figura 4. Instancias y cardinalidades del Módulo 2. Los registros marcados con asterisco (`*`) son casos hipotéticos.*

- **`CATEGORIA` clasifica `MODELO`:** Una categoría puede clasificar cero o varios modelos (`0..N`). Cada modelo pertenece exactamente a una categoría (`1..1`). Relación `1:N`; `CATEGORIA` tiene participación parcial y `MODELO`, total.
- **`MARCA` fabrica `MODELO`:** Una marca puede fabricar cero o varios modelos (`0..N`). Cada modelo corresponde exactamente a una marca (`1..1`). Relación `1:N`; `MARCA` tiene participación parcial y `MODELO`, total.
- **`MODELO` tiene unidades `UNIDAD_MAQUINARIA`:** Un modelo puede tener cero o varias unidades físicas (`0..N`). Cada unidad pertenece exactamente a un modelo (`1..1`). Relación `1:N`; `MODELO` tiene participación parcial y `UNIDAD_MAQUINARIA`, total.
- **`SUCURSAL` tiene asignada `UNIDAD_MAQUINARIA`:** Una sucursal puede resguardar cero o varias unidades físicas (`0..N`). Cada unidad está asignada exactamente a una sucursal (`1..1`). Relación `1:N`; `SUCURSAL` tiene participación parcial y `UNIDAD_MAQUINARIA`, total.

#### Resumen de cardinalidades — Módulo 2

| Relación | Por cada entidad izquierda | Por cada entidad derecha | Tipo |
|---|---|---|---|
| `CATEGORIA` – `MODELO` | `0..N` modelos | `1..1` categoría | `1:N` |
| `MARCA` – `MODELO` | `0..N` modelos | `1..1` marca | `1:N` |
| `MODELO` – `UNIDAD_MAQUINARIA` | `0..N` unidades | `1..1` modelo | `1:N` |
| `SUCURSAL` – `UNIDAD_MAQUINARIA` | `0..N` unidades | `1..1` sucursal | `1:N` |

---

### 3.3. Módulo 3 — Contratos de Alquiler, Detalle y Pagos

![Figura 6. Instancias de prueba y cardinalidades del Módulo 3](imagenes/01_analisis_modulos/mod3_02_relaciones_instancias.svg)

*Figura 6. Instancias y cardinalidades del Módulo 3. Los registros marcados con asterisco (`*`) son casos hipotéticos.*

- **`CLIENTE` solicita `CONTRATO`:** Un cliente puede solicitar cero o varios contratos (`0..N`). Cada contrato pertenece exactamente a un cliente (`1..1`). Relación `1:N`; `CLIENTE` tiene participación parcial y `CONTRATO`, total.
- **`EMPLEADO` genera `CONTRATO`:** Un empleado puede generar cero o varios contratos (`0..N`). Cada contrato tiene exactamente un empleado responsable (`1..1`). Relación `1:N`; `EMPLEADO` tiene participación parcial y `CONTRATO`, total.
- **`CONTRATO` incluye `UNIDAD_MAQUINARIA` (`DETALLE_CONTRATO`):** Un contrato incluye una o varias unidades (`1..N`) y una unidad física puede aparecer en cero o varios contratos a lo largo del tiempo (`0..N`). Relación `N:M` resuelta mediante la entidad asociativa `DETALLE_CONTRATO` con clave primaria compuesta `(num_contrato, cod_unidad)`.
- **`CONTRATO` recibe `PAGO`:** Un contrato puede recibir cero o varios pagos (`0..N`). Cada pago corresponde exactamente a un contrato (`1..1`). Relación `1:N`; `CONTRATO` tiene participación parcial y `PAGO`, total.

#### Resumen de cardinalidades — Módulo 3

| Relación | Por cada entidad izquierda | Por cada entidad derecha | Tipo |
|---|---|---|---|
| `CLIENTE` – `CONTRATO` | `0..N` contratos | `1..1` cliente | `1:N` |
| `EMPLEADO` – `CONTRATO` | `0..N` contratos | `1..1` empleado | `1:N` |
| `CONTRATO` – `UNIDAD_MAQUINARIA` | `1..N` unidades | `0..N` contratos | `N:M` (`DETALLE_CONTRATO`) |
| `CONTRATO` – `PAGO` | `0..N` pagos | `1..1` contrato | `1:N` |

---

### 3.4. Módulo 4 — Devoluciones, Inspección y Mantenimientos

![Figura 8. Instancias de prueba y cardinalidades del Módulo 4](imagenes/01_analisis_modulos/mod4_02_relaciones_instancias.svg)

*Figura 8. Instancias y cardinalidades del Módulo 4. Los registros marcados con asterisco (`*`) son casos hipotéticos.*

- **`CONTRATO` registra `DEVOLUCION`:** Un contrato puede registrar cero o una devolución (`0..1`), ya que mientras está activo o si fue anulado no existe recepción, y cuando finaliza la recepción es única. Cada devolución corresponde exactamente a un contrato (`1..1`). Relación `1:0..1`; `CONTRATO` tiene participación parcial y `DEVOLUCION`, total.
- **`EMPLEADO` recibe `DEVOLUCION`:** Un empleado puede recibir cero o varias devoluciones (`0..N`). Cada devolución tiene exactamente un empleado receptor (`1..1`). Relación `1:N`; `EMPLEADO` tiene participación parcial y `DEVOLUCION`, total.
- **`DEVOLUCION` inspecciona `UNIDAD_MAQUINARIA` (`DETALLE_DEVOLUCION`):** Cada devolución inspecciona una o varias unidades (`1..N`), correspondientes a la totalidad del contrato recibido, y una unidad física puede aparecer en cero o varias devoluciones a lo largo de su vida útil (`0..N`). Relación `N:M` resuelta por la entidad asociativa `DETALLE_DEVOLUCION` con clave primaria compuesta `(cod_devolucion, cod_unidad)`.
- **`UNIDAD_MAQUINARIA` recibe `MANTENIMIENTO`:** Una unidad física puede recibir cero o varios mantenimientos (`0..N`). Cada mantenimiento atiende exactamente a una unidad (`1..1`), sea preventivo o correctivo. Relación `1:N`; `UNIDAD_MAQUINARIA` tiene participación parcial y `MANTENIMIENTO`, total.
- **`EMPLEADO` atiende `MANTENIMIENTO`:** Un empleado puede ser responsable de cero o varios mantenimientos (`0..N`). Cada mantenimiento tiene exactamente un empleado responsable (`1..1`). Relación `1:N`; `EMPLEADO` tiene participación parcial y `MANTENIMIENTO`, total.
- **`DEVOLUCION` origina `MANTENIMIENTO`:** Una devolución puede originar cero o varios mantenimientos correctivos (`0..N`, uno por cada unidad recibida con daños). Un mantenimiento puede provenir de cero o una devolución (`0..1`, nulo en preventivos o correctivos internos). Relación `0..1 : 0..N`; ambas entidades tienen participación parcial.

#### Resumen de cardinalidades — Módulo 4

| Relación | Por cada entidad izquierda | Por cada entidad derecha | Tipo |
|---|---|---|---|
| `CONTRATO` – `DEVOLUCION` | `0..1` devolución | `1..1` contrato | `1:1` *(parcial)* |
| `EMPLEADO` – `DEVOLUCION` | `0..N` devoluciones | `1..1` empleado | `1:N` |
| `DEVOLUCION` – `UNIDAD_MAQUINARIA` | `1..N` unidades | `0..N` devoluciones | `N:M` (`DETALLE_DEVOLUCION`) |
| `UNIDAD_MAQUINARIA` – `MANTENIMIENTO` | `0..N` mantenimientos | `1..1` unidad | `1:N` |
| `EMPLEADO` – `MANTENIMIENTO` | `0..N` mantenimientos | `1..1` empleado | `1:N` |
| `DEVOLUCION` – `MANTENIMIENTO` | `0..N` mantenimientos | `0..1` devolución | `1:N` *(opcional)* |

---

## 4. Modelo Entidad-Relación Completo

### 4.1. Modelo Conceptual en Chen

![Figura 9. Modelo entidad-relación completo en notación de Chen](imagenes/02_modelos/ModeloConceptual_Chen.svg)

*Figura 9. Modelo entidad-relación completo en notación de Chen. Los pares `(mínimo, máximo)` indican la participación de cada entidad; la línea doble señala participación total y la simple, parcial.*

### 4.2. Modelo Conceptual Compacto

![Figura 10. Modelo conceptual compacto en notación de ingeniería de información](imagenes/02_modelos/ModeloConceptual_Compacto.svg)

*Figura 10. Modelo conceptual compacto en notación de ingeniería de información (pata de cuervo). `[D]` atributo derivado, `[UK]` clave candidata, `(opc)` opcional. Las relaciones `N:M` se representan mediante las entidades asociativas `DETALLE_CONTRATO` y `DETALLE_DEVOLUCION`.*

#### Estructuras preliminares a partir del MER

| Estructura | Atributos y referencias iniciales |
|---|---|
| `DEPARTAMENTO` | `cod_departamento`, `nombre` |
| `MUNICIPIO` | `id_municipio`, `nombre_municipio`, `cod_departamento (FK)` |
| `SUCURSAL` | `cod_sucursal`, `nombre`, `direccion`, `telefono`, `id_municipio (FK)` |
| `CARGO` | `cod_cargo`, `nombre` |
| `EMPLEADO` | `cod_empleado`, `nombre`, `correo`, `telefono`, `fecha_contratacion`, `cod_sucursal (FK)`, `cod_cargo (FK)` |
| `TIPO_DOCUMENTO` | `id_tipo_documento`, `nombre` |
| `CLIENTE` | `cod_cliente`, `tipo_cliente`, `num_documento`, `nombre_razon_social`, `direccion`, `telefono`, `correo`, `id_tipo_documento (FK)` |
| `CATEGORIA` | `id_categoria`, `nombre` |
| `MARCA` | `id_marca`, `nombre` |
| `MODELO` | `cod_modelo`, `nombre`, `descripcion`, `tarifa_diaria`, `id_categoria (FK)`, `id_marca (FK)` |
| `UNIDAD_MAQUINARIA` | `cod_unidad`, `num_serie`, `fecha_adquisicion`, `estado_operativo`, `cod_modelo (FK)`, `cod_sucursal (FK)` |
| `CONTRATO` | `num_contrato`, `fecha_inicio`, `fecha_prevista_devolucion`, `estado`, `importe_total [D]`, `cod_cliente (FK)`, `cod_empleado (FK)` |
| `DETALLE_CONTRATO` | `num_contrato (PK/FK)`, `cod_unidad (PK/FK)`, `tarifa_aplicada` |
| `PAGO` | `cod_pago`, `fecha_pago`, `monto`, `metodo_pago`, `num_contrato (FK)` |
| `DEVOLUCION` | `cod_devolucion`, `fecha_devolucion`, `num_contrato (FK/UK)`, `cod_empleado (FK)` |
| `DETALLE_DEVOLUCION` | `cod_devolucion (PK/FK)`, `cod_unidad (PK/FK)`, `condicion`, `observaciones` |
| `MANTENIMIENTO` | `cod_mantenimiento`, `tipo`, `fecha_inicio`, `fecha_fin`, `descripcion`, `costo`, `estado`, `cod_unidad (FK)`, `cod_empleado (FK)`, `cod_devolucion (FK)` |

---

## 5. Normalización de los Datos

A partir de las 17 estructuras preliminares obtenidas del MER, se verifica el cumplimiento de 1FN, 2FN y 3FN utilizando registros de prueba representativos de la operación de MaquiRent GT.

### 5.1. Primera Forma Normal (1FN)

Una tabla cumple 1FN cuando cada celda almacena un único valor atómico de su dominio, sin listas ni grupos repetitivos.

#### Registros de prueba (Módulos 1 y 2)

**`DEPARTAMENTO`**

| `cod_departamento` | `nombre` |
|---|---|
| `DEP-01` | Guatemala |
| `DEP-05` | Escuintla |

**`MUNICIPIO`**

| `id_municipio` | `cod_departamento` | `nombre_municipio` |
|---|---|---|
| `MUN-01` | `DEP-01` | Guatemala |
| `MUN-02` | `DEP-01` | Mixco |
| `MUN-03` | `DEP-05` | San José |

**`SUCURSAL`**

| `cod_sucursal` | `nombre` | `direccion` | `telefono` | `id_municipio` |
|---|---|---|---|---|
| `SUC-01` | Sede Central Zona 9 | 7a avenida 12-40, zona 9 | 2331-1000 | `MUN-01` |
| `SUC-02` | Sede Calzada Roosevelt | Km 14.5 Calzada Roosevelt | 2435-2200 | `MUN-02` |

**`CARGO`**

| `cod_cargo` | `nombre` |
|---|---|
| `CAR-01` | Asesor de Alquiler |
| `CAR-02` | Técnico de Mantenimiento |

**`EMPLEADO`**

| `cod_empleado` | `nombre` | `correo` | `telefono` | `fecha_contratacion` | `cod_sucursal` | `cod_cargo` |
|---|---|---|---|---|---|---|
| `EMP-01` | Carlos Méndez | cmendez@maquirent.gt | 5510-1001 | 2024-03-01 | `SUC-01` | `CAR-01` |
| `EMP-02` | Ana Morales | amorales@maquirent.gt | 5510-1002 | 2024-05-15 | `SUC-01` | `CAR-02` |
| `EMP-03` | Luis García | lgarcia@maquirent.gt | 5510-1003 | 2025-01-10 | `SUC-02` | `CAR-01` |

**`TIPO_DOCUMENTO`**

| `id_tipo_documento` | `nombre` |
|---|---|
| `TD-01` | DPI |
| `TD-02` | NIT |

**`CLIENTE`**

| `cod_cliente` | `tipo_cliente` | `id_tipo_documento` | `num_documento` | `nombre_razon_social` | `direccion` | `telefono` | `correo` |
|---|---|---|---|---|---|---|---|
| `CLI-01` | `INDIVIDUAL` | `TD-01` | 2985123450101 | Juan López | 6a calle 4-15, zona 1 | 5401-1122 | jlopez@correo.gt |
| `CLI-02` | `EMPRESA` | `TD-02` | 8456123-9 | Constructora Sol, S.A. | Boulevard Próceres 18-20, zona 10 | 2299-4400 | `NULL` |

**`CATEGORIA` y `MARCA`**

| `id_categoria` | `nombre` | &nbsp; | `id_marca` | `nombre` |
|---|---|---|---|---|
| `CAT-01` | Excavación | | `MAR-01` | Caterpillar |
| `CAT-02` | Compactación | | `MAR-02` | Wacker Neuson |

**`MODELO`**

| `cod_modelo` | `nombre` | `descripcion` | `tarifa_diaria` | `id_categoria` | `id_marca` |
|---|---|---|---|---|---|
| `MOD-01` | Miniexcavadora 301.7 | Miniexcavadora hidráulica 1.7 ton | Q850.00 | `CAT-01` | `MAR-01` |
| `MOD-02` | Plancha WP1550 | Plancha compactadora vibratoria 90 kg | Q250.00 | `CAT-02` | `MAR-02` |

**`UNIDAD_MAQUINARIA`**

| `cod_unidad` | `num_serie` | `fecha_adquisicion` | `estado_operativo` | `cod_modelo` | `cod_sucursal` |
|---|---|---|---|---|---|
| `UNI-001` | SN-CAT-8801 | 2025-02-10 | `ALQUILADA` | `MOD-01` | `SUC-01` |
| `UNI-002` | SN-CAT-8802 | 2025-02-10 | `ALQUILADA` | `MOD-01` | `SUC-01` |
| `UNI-003` | SN-WN-4410 | 2025-06-05 | `EN_MANTENIMIENTO` | `MOD-02` | `SUC-01` |

#### Registros de prueba (Módulos 3 y 4)

**`CONTRATO`** *(el atributo derivado `importe_total` se calcula a partir de `DETALLE_CONTRATO` y las fechas contratadas para no almacenar datos redundantes)*

| `num_contrato` | `fecha_inicio` | `fecha_prevista_devolucion` | `estado` | `cod_cliente` | `cod_empleado` |
|---|---|---|---|---|---|
| `CON-001` | 2026-12-02 | 2026-12-04 | `FINALIZADO` | `CLI-01` | `EMP-01` |
| `CON-002` | 2026-12-05 | 2026-12-08 | `ACTIVO` | `CLI-02` | `EMP-01` |
| `CON-003` | 2026-12-07 | 2026-12-09 | `ANULADO` | `CLI-01` | `EMP-01` |

**`DETALLE_CONTRATO`** *(cada unidad del contrato ocupa su propia fila, sin listas en una celda)*

| `num_contrato` | `cod_unidad` | `tarifa_aplicada` |
|---|---|---|
| `CON-001` | `UNI-001` | Q850.00 |
| `CON-001` | `UNI-003` | Q250.00 |
| `CON-002` | `UNI-001` | Q900.00 |
| `CON-002` | `UNI-002` | Q900.00 |
| `CON-003` | `UNI-003` | Q250.00 |

**`PAGO`**

| `cod_pago` | `fecha_pago` | `monto` | `metodo_pago` | `num_contrato` |
|---|---|---|---|---|
| `PAG-001` | 2026-12-02 | Q1,000.00 | `EFECTIVO` | `CON-001` |
| `PAG-002` | 2026-12-05 | Q1,200.00 | `TRANSFERENCIA` | `CON-001` |
| `PAG-003` | 2026-12-05 | Q2,000.00 | `TARJETA` | `CON-002` |

**`DEVOLUCION` y `DETALLE_DEVOLUCION`**

| `cod_devolucion` | `fecha_devolucion` | `num_contrato` | `cod_empleado` |
|---|---|---|---|
| `DEV-001` | 2026-12-04 | `CON-001` | `EMP-01` |

| `cod_devolucion` | `cod_unidad` | `condicion` | `observaciones` |
|---|---|---|---|
| `DEV-001` | `UNI-001` | `BUENA` | `NULL` |
| `DEV-001` | `UNI-003` | `DANADA` | Fuga de aceite en sello hidráulico |

**`MANTENIMIENTO`**

| `cod_mantenimiento` | `cod_unidad` | `cod_empleado` | `cod_devolucion` | `tipo` | `fecha_inicio` | `fecha_fin` | `descripcion` | `costo` | `estado` |
|---|---|---|---|---|---|---|---|---|---|
| `MNT-001` | `UNI-001` | `EMP-02` | `NULL` | `PREVENTIVO` | 2026-11-20 | 2026-11-21 | Cambio de aceite y filtros | Q450.00 | `COMPLETADO_EXITO` |
| `MNT-002` | `UNI-003` | `EMP-02` | `DEV-001` | `CORRECTIVO` | 2026-12-04 | `NULL` | Reemplazo de sello hidráulico | `NULL` | `EN_PROCESO` |

**Resultado 1FN:** Las 17 tablas contienen valores atómicos en cada celda y no presentan atributos multivaluados ni grupos repetitivos. Todas cumplen 1FN.

---

### 5.2. Claves Candidatas, Atributos Primos y Dependencias Funcionales

Una **clave candidata** identifica de manera única cada fila sin atributos sobrantes; se selecciona una como **clave primaria (PK)** y las restantes se garantizan mediante `UNIQUE`. Cualquier conjunto que incluya una clave candidata junto con columnas adicionales es una **superclave** (por ejemplo, `(cod_empleado, nombre)` en `EMPLEADO` es superclave, pero no candidata porque `cod_empleado` basta). Los atributos que pertenecen a alguna clave candidata son **atributos primos**; los demás son **no primos**.

#### Claves candidatas y atributos no primos

| Relación | PK elegida | Claves candidatas adicionales (`UNIQUE`) | Atributos no primos |
|---|---|---|---|
| `DEPARTAMENTO` | `cod_departamento` | `nombre` | Ninguno |
| `MUNICIPIO` | `id_municipio` | `(cod_departamento, nombre_municipio)` | Ninguno |
| `SUCURSAL` | `cod_sucursal` | — | `nombre`, `direccion`, `telefono`, `id_municipio` |
| `CARGO` | `cod_cargo` | `nombre` | Ninguno |
| `EMPLEADO` | `cod_empleado` | `correo` | `nombre`, `telefono`, `fecha_contratacion`, `cod_sucursal`, `cod_cargo` |
| `TIPO_DOCUMENTO` | `id_tipo_documento` | `nombre` | Ninguno |
| `CLIENTE` | `cod_cliente` | `(id_tipo_documento, num_documento)` | `tipo_cliente`, `nombre_razon_social`, `direccion`, `telefono`, `correo` |
| `CATEGORIA` | `id_categoria` | `nombre` | Ninguno |
| `MARCA` | `id_marca` | `nombre` | Ninguno |
| `MODELO` | `cod_modelo` | — | `nombre`, `descripcion`, `tarifa_diaria`, `id_categoria`, `id_marca` |
| `UNIDAD_MAQUINARIA` | `cod_unidad` | `num_serie` | `fecha_adquisicion`, `estado_operativo`, `cod_modelo`, `cod_sucursal` |
| `CONTRATO` | `num_contrato` | — | `fecha_inicio`, `fecha_prevista_devolucion`, `estado`, `cod_cliente`, `cod_empleado` |
| `DETALLE_CONTRATO` | `(num_contrato, cod_unidad)` | — | `tarifa_aplicada` |
| `PAGO` | `cod_pago` | — | `fecha_pago`, `monto`, `metodo_pago`, `num_contrato` |
| `DEVOLUCION` | `cod_devolucion` | `num_contrato` | `fecha_devolucion`, `cod_empleado` |
| `DETALLE_DEVOLUCION` | `(cod_devolucion, cod_unidad)` | — | `condicion`, `observaciones` |
| `MANTENIMIENTO` | `cod_mantenimiento` | — | `cod_unidad`, `cod_empleado`, `cod_devolucion`, `tipo`, `fecha_inicio`, `fecha_fin`, `descripcion`, `costo`, `estado` |

#### Dependencias funcionales no triviales

| Relación | Dependencias funcionales |
|---|---|
| `DEPARTAMENTO` | `cod_departamento → nombre` ; `nombre → cod_departamento` |
| `MUNICIPIO` | `id_municipio → cod_departamento, nombre_municipio` ; `(cod_departamento, nombre_municipio) → id_municipio` |
| `SUCURSAL` | `cod_sucursal → nombre, direccion, telefono, id_municipio` |
| `CARGO` | `cod_cargo → nombre` ; `nombre → cod_cargo` |
| `EMPLEADO` | `cod_empleado → nombre, correo, telefono, fecha_contratacion, cod_sucursal, cod_cargo` ; `correo → cod_empleado, ...` |
| `TIPO_DOCUMENTO` | `id_tipo_documento → nombre` ; `nombre → id_tipo_documento` |
| `CLIENTE` | `cod_cliente → tipo_cliente, id_tipo_documento, num_documento, nombre_razon_social, direccion, telefono, correo` ; `(id_tipo_documento, num_documento) → cod_cliente, ...` |
| `CATEGORIA` | `id_categoria → nombre` ; `nombre → id_categoria` |
| `MARCA` | `id_marca → nombre` ; `nombre → id_marca` |
| `MODELO` | `cod_modelo → nombre, descripcion, tarifa_diaria, id_categoria, id_marca` |
| `UNIDAD_MAQUINARIA` | `cod_unidad → num_serie, fecha_adquisicion, estado_operativo, cod_modelo, cod_sucursal` ; `num_serie → cod_unidad, ...` |
| `CONTRATO` | `num_contrato → fecha_inicio, fecha_prevista_devolucion, estado, cod_cliente, cod_empleado` |
| `DETALLE_CONTRATO` | `(num_contrato, cod_unidad) → tarifa_aplicada` |
| `PAGO` | `cod_pago → fecha_pago, monto, metodo_pago, num_contrato` |
| `DEVOLUCION` | `cod_devolucion → fecha_devolucion, num_contrato, cod_empleado` ; `num_contrato → cod_devolucion, ...` |
| `DETALLE_DEVOLUCION` | `(cod_devolucion, cod_unidad) → condicion, observaciones` |
| `MANTENIMIENTO` | `cod_mantenimiento → cod_unidad, cod_empleado, cod_devolucion, tipo, fecha_inicio, fecha_fin, descripcion, costo, estado` |

---

### 5.3. Segunda Forma Normal (2FN)

Una tabla cumple 2FN si está en 1FN y todo atributo no primo depende funcionalmente de la clave candidata **completa**, sin dependencias parciales.

#### Tablas con clave primaria simple (15 tablas)
`DEPARTAMENTO`, `MUNICIPIO`, `SUCURSAL`, `CARGO`, `EMPLEADO`, `TIPO_DOCUMENTO`, `CLIENTE`, `CATEGORIA`, `MARCA`, `MODELO`, `UNIDAD_MAQUINARIA`, `CONTRATO`, `PAGO`, `DEVOLUCION` y `MANTENIMIENTO` poseen una PK de un solo atributo. Adicionalmente, en las tablas que tienen una clave candidata compuesta (`MUNICIPIO` y `CLIENTE`), ningún atributo no primo depende solo de una parte de dicha clave candidata (`nombre_municipio` o `cod_departamento` por separado no determinan `id_municipio`; ni `id_tipo_documento` ni `num_documento` por separado identifican a un cliente). Por tanto, todas cumplen 2FN.

#### Tablas con clave primaria compuesta (2 tablas)

**1. `DETALLE_CONTRATO` — PK `(num_contrato, cod_unidad)`**

| `num_contrato` (PK/FK) | `cod_unidad` (PK/FK) | `tarifa_aplicada` |
|---|---|---|
| `CON-001` | `UNI-001` | Q850.00 |
| `CON-001` | `UNI-003` | Q250.00 |
| `CON-002` | `UNI-001` | Q900.00 |

- Conocer solo `num_contrato` (`CON-001`) no determina `tarifa_aplicada`, porque incluye dos unidades con tarifas distintas (Q850.00 y Q250.00).
- Conocer solo `cod_unidad` (`UNI-001`) tampoco determina `tarifa_aplicada`, porque la misma unidad se alquiló en `CON-001` a Q850.00 y luego en `CON-002` a Q900.00 tras una actualización del catálogo.
- **Dependencia completa:** `(num_contrato, cod_unidad) → tarifa_aplicada`. Si se incluyera `num_serie` o `cod_modelo` en esta tabla, dependerían solo de `cod_unidad` (dependencia parcial), pero ya residen en `UNIDAD_MAQUINARIA`. Cumple 2FN.

**2. `DETALLE_DEVOLUCION` — PK `(cod_devolucion, cod_unidad)`**

| `cod_devolucion` (PK/FK) | `cod_unidad` (PK/FK) | `condicion` | `observaciones` |
|---|---|---|---|
| `DEV-001` | `UNI-001` | `BUENA` | `NULL` |
| `DEV-001` | `UNI-003` | `DANADA` | Fuga de aceite en sello hidráulico |

- `DEV-001` incluye dos unidades con distinta condición; a su vez, `UNI-001` puede ser devuelta en distintas devoluciones históricas con diferentes condiciones y observaciones.
- **Dependencia completa:** `(cod_devolucion, cod_unidad) → condicion, observaciones`. Si se incluyera `fecha_devolucion`, dependería solo de `cod_devolucion`, pero ya está en `DEVOLUCION`. Cumple 2FN.

**Resultado 2FN:** Las 17 tablas cumplen 2FN sin necesidad de divisiones adicionales.

---

### 5.4. Tercera Forma Normal (3FN)

Una tabla cumple 3FN si está en 2FN y en toda dependencia funcional no trivial `X → A`, `X` es una superclave o `A` es un atributo primo (es decir, ningún atributo no primo depende transitivamente de la clave a través de otro atributo no primo).

#### Dependencias transitivas evitadas en el diseño

1. **En `CONTRATO` (sede del contrato):**
   Si `CONTRATO` almacenara `cod_sucursal` además de `cod_empleado`, existiría la dependencia transitiva `num_contrato → cod_empleado → cod_sucursal`, pues cada empleado pertenece a una única sucursal (sin traslados en Fase 1). Mantener ambos permitiría inconsistencias (registrar un empleado de `SUC-01` en un contrato marcado como `SUC-02`). **Solución aplicada:** conservar únicamente `cod_empleado` como FK en `CONTRATO` y obtener la sucursal a través de `EMPLEADO`.
2. **En `SUCURSAL` (departamento de la sucursal):**
   Si `SUCURSAL` guardara `cod_departamento` junto con `id_municipio`, surgiría `cod_sucursal → id_municipio → cod_departamento`. **Solución aplicada:** conservar únicamente `id_municipio` en `SUCURSAL`; el departamento se obtiene desde `MUNICIPIO`.
3. **En `UNIDAD_MAQUINARIA` (datos del modelo):**
   Si `UNIDAD_MAQUINARIA` guardara `nombre_modelo` o `tarifa_diaria` del catálogo, surgiría `cod_unidad → cod_modelo → nombre_modelo, tarifa_diaria`. Al cambiar la tarifa en catálogo habría que actualizar múltiples unidades. **Solución aplicada:** conservar solo `cod_modelo` como FK hacia `MODELO`.

#### Revisión de las 17 tablas en 3FN

| Tabla | Verificación de dependencias | ¿Cumple 3FN? |
|---|---|---|
| `DEPARTAMENTO` | `cod_departamento` y `nombre` son claves candidatas; no hay atributos no primos. | Sí |
| `MUNICIPIO` | `id_municipio` y `(cod_departamento, nombre_municipio)` son claves candidatas; no hay atributos no primos. | Sí |
| `SUCURSAL` | `nombre`, `direccion`, `telefono` e `id_municipio` dependen directamente de `cod_sucursal`. | Sí |
| `CARGO` | `cod_cargo` y `nombre` son claves candidatas. | Sí |
| `EMPLEADO` | Todos los atributos dependen directamente de `cod_empleado` (y de `correo`); `cod_sucursal` y `cod_cargo` son independientes entre sí. | Sí |
| `TIPO_DOCUMENTO` | `id_tipo_documento` y `nombre` son claves candidatas. | Sí |
| `CLIENTE` | Todos los atributos dependen directamente de `cod_cliente` y de `(id_tipo_documento, num_documento)`. | Sí |
| `CATEGORIA` | `id_categoria` y `nombre` son claves candidatas. | Sí |
| `MARCA` | `id_marca` y `nombre` son claves candidatas. | Sí |
| `MODELO` | `nombre`, `descripcion`, `tarifa_diaria`, `id_categoria` e `id_marca` dependen directamente de `cod_modelo`. | Sí |
| `UNIDAD_MAQUINARIA` | `num_serie`, `fecha_adquisicion`, `estado_operativo`, `cod_modelo` y `cod_sucursal` dependen directamente de `cod_unidad`. | Sí |
| `CONTRATO` | `fecha_inicio`, `fecha_prevista_devolucion`, `estado`, `cod_cliente` y `cod_empleado` dependen directamente de `num_contrato`. | Sí |
| `DETALLE_CONTRATO` | `tarifa_aplicada` depende únicamente del par `(num_contrato, cod_unidad)` (tarifa histórica independiente del catálogo). | Sí |
| `PAGO` | `fecha_pago`, `monto`, `metodo_pago` y `num_contrato` dependen directamente de `cod_pago`. | Sí |
| `DEVOLUCION` | `fecha_devolucion`, `num_contrato` y `cod_empleado` dependen directamente de `cod_devolucion` (y de `num_contrato`). | Sí |
| `DETALLE_DEVOLUCION` | `condicion` y `observaciones` dependen únicamente del par `(cod_devolucion, cod_unidad)`. | Sí |
| `MANTENIMIENTO` | Todos los atributos dependen directamente de `cod_mantenimiento`; `cod_unidad`, `cod_empleado` y `cod_devolucion` no se determinan mutuamente entre sí. | Sí |

**Resultado 3FN:** Las 17 tablas cumplen 3FN.

---

## 6. Modelo Lógico y Modelo Relacional Definitivo

### 6.1. Modelo Lógico (Oracle SQL Data Modeler)

![Figura 11. Modelo lógico elaborado en Oracle SQL Data Modeler](imagenes/02_modelos/ModeloLogico.svg)

*Figura 11. Modelo lógico completo de las 17 entidades y 21 relaciones en Oracle SQL Data Modeler.*

### 6.2. Boceto Relacional y Modelo Relacional (Oracle SQL Data Modeler)

![Figura 12. Boceto relacional en 3FN con claves primarias, únicas y foráneas](imagenes/02_modelos/BocetoRelacional_3FN.svg)

*Figura 12. Esquema relacional en 3FN con claves primarias (`PK`), únicas (`UK`) y foráneas (`FK`). Las flechas conectan cada clave foránea con la clave primaria referenciada; la línea discontinua indica una referencia opcional (`NULL`).*

![Figura 13. Modelo relacional transformado en Oracle SQL Data Modeler](imagenes/02_modelos/ModeloRelacional.svg)

*Figura 13. Modelo relacional definitivo transformado desde el modelo lógico en Oracle SQL Data Modeler, a partir del cual se generó `01_ddl.sql`.*

### Resumen de tablas, claves primarias, únicas y foráneas

| Tabla | PK | Claves Únicas (`UNIQUE`) | FK (referencia) |
|---|---|---|---|
| `DEPARTAMENTO` | `cod_departamento` | `nombre` | — |
| `MUNICIPIO` | `id_municipio` | `(cod_departamento, nombre_municipio)` | `cod_departamento → DEPARTAMENTO` |
| `SUCURSAL` | `cod_sucursal` | — | `id_municipio → MUNICIPIO` |
| `CARGO` | `cod_cargo` | `nombre` | — |
| `EMPLEADO` | `cod_empleado` | `correo` | `cod_sucursal → SUCURSAL` ; `cod_cargo → CARGO` |
| `TIPO_DOCUMENTO` | `id_tipo_documento` | `nombre` | — |
| `CLIENTE` | `cod_cliente` | `(id_tipo_documento, num_documento)` | `id_tipo_documento → TIPO_DOCUMENTO` |
| `CATEGORIA` | `id_categoria` | `nombre` | — |
| `MARCA` | `id_marca` | `nombre` | — |
| `MODELO` | `cod_modelo` | — | `id_categoria → CATEGORIA` ; `id_marca → MARCA` |
| `UNIDAD_MAQUINARIA` | `cod_unidad` | `num_serie` | `cod_modelo → MODELO` ; `cod_sucursal → SUCURSAL` |
| `CONTRATO` | `num_contrato` | — | `cod_cliente → CLIENTE` ; `cod_empleado → EMPLEADO` |
| `DETALLE_CONTRATO` | `(num_contrato, cod_unidad)` | — | `num_contrato → CONTRATO` ; `cod_unidad → UNIDAD_MAQUINARIA` |
| `PAGO` | `cod_pago` | — | `num_contrato → CONTRATO` |
| `DEVOLUCION` | `cod_devolucion` | `num_contrato` | `num_contrato → CONTRATO` ; `cod_empleado → EMPLEADO` |
| `DETALLE_DEVOLUCION` | `(cod_devolucion, cod_unidad)` | — | `cod_devolucion → DEVOLUCION` ; `cod_unidad → UNIDAD_MAQUINARIA` |
| `MANTENIMIENTO` | `cod_mantenimiento` | — | `cod_unidad → UNIDAD_MAQUINARIA` ; `cod_empleado → EMPLEADO` ; `cod_devolucion → DEVOLUCION` *(opcional)* |

---

## 7. Validación del Modelo y Reglas de Integridad

### 7.1. Recuperación de Registros e Importes

Con los datos de prueba de la sección 5.1, los importes, abonos, saldos pendientes y costos de mantenimiento se recuperan sin redundancia:

| Contrato | Estado | Días contratados (`GREATEST(1, fin - inicio)`) | Unidades y tarifas aplicadas | Importe contratado | Total abonado | Saldo pendiente |
|---|---|---|---|---|---|---|
| `CON-001` | `FINALIZADO` | 2 días (02/12 al 04/12) | `UNI-001` (Q850) + `UNI-003` (Q250) | Q2,200.00 | Q2,200.00 (`PAG-001` + `PAG-002`) | Q0.00 |
| `CON-002` | `ACTIVO` | 3 días (05/12 al 08/12) | `UNI-001` (Q900) + `UNI-002` (Q900) | Q5,400.00 | Q2,000.00 (`PAG-003`) | Q3,400.00 |
| `CON-003` | `ANULADO` | — *(anulado)* | `UNI-003` (conservada como historial) | Q0.00 | Q0.00 | Q0.00 |

- **Mantenimientos:** `MNT-001` (`UNI-001`, preventivo, concluido) suma Q450.00; `MNT-002` (`UNI-003`, correctivo originado en `DEV-001`, en proceso) mantiene `costo = NULL` hasta su cierre.
- **Sede del contrato:** `CON-001` fue generado por `EMP-01`, cuya sucursal es `SUC-01` (Sede Central Zona 9, Guatemala).

---

### 7.2. Reglas Garantizadas Mediante Restricciones Declarativas

| Tabla | Restricción en `01_ddl.sql` | Tipo | Regla de negocio que garantiza |
|---|---|---|---|
| Todas (17 tablas) | `<TABLA>_PK` | `PRIMARY KEY` | Identificación única de cada fila; impide claves duplicadas y nulas. |
| 14 tablas hijas | `<TABLA>_<PADRE>_FK` / `FK_*` | `FOREIGN KEY` | Integridad referencial: ninguna fila apunta a un registro padre inexistente. |
| `DEPARTAMENTO`, `CARGO`, `TIPO_DOCUMENTO`, `CATEGORIA`, `MARCA` | `<TABLA>_nombre_UN` | `UNIQUE` | Evita duplicar nombres en catálogos. |
| `MUNICIPIO` | `UQ_MUNICIPIO_DEPTO_NOM` | `UNIQUE` | Impide repetir el nombre de un municipio dentro del mismo departamento. |
| `EMPLEADO` | `EMPLEADO_correo_UN` | `UNIQUE` | Garantiza correo electrónico único por empleado. |
| `CLIENTE` | `UQ_CLIENTE_DOCUMENTO` | `UNIQUE` | Identifica de forma única al cliente por `(id_tipo_documento, num_documento)`. |
| `UNIDAD_MAQUINARIA` | `UNIDAD_MAQUINARIA_num_serie_UN` | `UNIQUE` | Impide registrar dos unidades con el mismo número de serie. |
| `DEVOLUCION` | `DEVOLUCION_num_contrato_UN` | `UNIQUE` | Garantiza como máximo una devolución por contrato (recepción única). |
| `CLIENTE` | `CHK_CLIENTE_TIPO` | `CHECK` | Restringe `tipo_cliente` a `'EMPRESA'` o `'INDIVIDUAL'`. |
| `MODELO` | `chk_tarifa_diaria` | `CHECK` | Exige `tarifa_diaria > 0`. |
| `UNIDAD_MAQUINARIA` | `chk_estado_operativo` / `DEFAULT` | `CHECK` + `DEFAULT` | Restringe `estado_operativo` a los 4 estados válidos; por defecto `'DISPONIBLE'`. |
| `CONTRATO` | `CHK_CONTRATO_FECHAS` | `CHECK` | Exige `fecha_prevista_devolucion >= fecha_inicio`. |
| `CONTRATO` | `CHK_CONTRATO_ESTADO` / `DEFAULT` | `CHECK` + `DEFAULT` | Restringe `estado` a `ACTIVO`, `ANULADO`, `FINALIZADO`; por defecto `'ACTIVO'`. |
| `DETALLE_CONTRATO` | `DETALLE_CONTRATO_PK` + `chk_tarifa_aplicada` | `PK` + `CHECK` | Una unidad aparece a lo sumo una vez por contrato y `tarifa_aplicada > 0`. |
| `PAGO` | `CHK_PAGO_MONTO` / `chk_metodo_pago` / `DEFAULT` | `CHECK` + `DEFAULT` | Exige `monto > 0` y `metodo_pago` en `{EFECTIVO, TARJETA, TRANSFERENCIA}` (default `'EFECTIVO'`). |
| `DETALLE_DEVOLUCION` | `DETALLE_DEVOLUCION_PK` + `chk_condicion` | `PK` + `CHECK` | Cada unidad se inspecciona una vez por devolución con `condicion` en `{BUENA, DANADA}` (`NOT NULL`). |
| `MANTENIMIENTO` | `chk_tipo`, `CHK_MANT_ESTADO`, `CHK_MANT_FECHAS`, `CHK_MANT_COSTO`, `CHK_MANT_TIPO_DEV`, `CHK_MANT_CIERRE` | `CHECK` + `DEFAULT` | Valida tipo, estado (default `'EN_PROCESO'`), `fecha_fin >= fecha_inicio`, `costo >= 0`, `PREVENTIVO → cod_devolucion IS NULL`, y obligatoriedad de `fecha_fin` y `costo` solo al concluir. |

---

### 7.3. Reglas que Requieren Mecanismos de Validación Adicionales

Las siguientes reglas involucran varias tablas o transiciones de estado entre filas, por lo que en Oracle no pueden garantizarse únicamente con restricciones declarativas `CHECK` y requerirán triggers, procedimientos almacenados o validaciones de aplicación en fases posteriores. A continuación se indica cómo comprobar cada una mediante SQL:

| # | Regla de negocio | Cómo comprobar su cumplimiento (SQL de auditoría: debe devolver 0 filas) |
|---|---|---|
| 1 | Todo contrato debe incluir al menos una unidad en `DETALLE_CONTRATO`. | `SELECT c.num_contrato FROM CONTRATO c WHERE NOT EXISTS (SELECT 1 FROM DETALLE_CONTRATO d WHERE d.num_contrato = c.num_contrato);` |
| 2 | Un contrato `ANULADO` no puede tener pagos ni devolución registrada. | `SELECT c.num_contrato FROM CONTRATO c WHERE c.estado = 'ANULADO' AND (EXISTS (SELECT 1 FROM PAGO p WHERE p.num_contrato = c.num_contrato) OR EXISTS (SELECT 1 FROM DEVOLUCION d WHERE d.num_contrato = c.num_contrato));` |
| 3 | Las unidades de un contrato `ACTIVO` deben pertenecer a la misma sucursal del empleado responsable. | `SELECT c.num_contrato, d.cod_unidad FROM CONTRATO c JOIN EMPLEADO e ON e.cod_empleado = c.cod_empleado JOIN DETALLE_CONTRATO d ON d.num_contrato = c.num_contrato JOIN UNIDAD_MAQUINARIA u ON u.cod_unidad = d.cod_unidad WHERE c.estado = 'ACTIVO' AND u.cod_sucursal <> e.cod_sucursal;` |
| 4 | La suma de pagos de un contrato no debe exceder su importe contratado. | `SELECT c.num_contrato FROM CONTRATO c JOIN (SELECT d.num_contrato, SUM(d.tarifa_aplicada * GREATEST(1, c2.fecha_prevista_devolucion - c2.fecha_inicio)) imp FROM DETALLE_CONTRATO d JOIN CONTRATO c2 ON c2.num_contrato = d.num_contrato GROUP BY d.num_contrato) t ON t.num_contrato = c.num_contrato JOIN (SELECT num_contrato, SUM(monto) pagado FROM PAGO GROUP BY num_contrato) p ON p.num_contrato = c.num_contrato WHERE p.pagado > t.imp;` |
| 5 | `DEVOLUCION.fecha_devolucion` debe ser mayor o igual a `CONTRATO.fecha_inicio` y el empleado receptor debe pertenecer a la sede del contrato. | `SELECT dv.cod_devolucion FROM DEVOLUCION dv JOIN CONTRATO c ON c.num_contrato = dv.num_contrato JOIN EMPLEADO ec ON ec.cod_empleado = c.cod_empleado JOIN EMPLEADO ed ON ed.cod_empleado = dv.cod_empleado WHERE dv.fecha_devolucion < c.fecha_inicio OR ec.cod_sucursal <> ed.cod_sucursal;` |
| 6 | Devolución total sin parciales: `DETALLE_DEVOLUCION` debe contener exactamente las mismas unidades que `DETALLE_CONTRATO`. | `SELECT dv.cod_devolucion, dc.cod_unidad FROM DEVOLUCION dv JOIN DETALLE_CONTRATO dc ON dc.num_contrato = dv.num_contrato WHERE NOT EXISTS (SELECT 1 FROM DETALLE_DEVOLUCION dd WHERE dd.cod_devolucion = dv.cod_devolucion AND dd.cod_unidad = dc.cod_unidad);` *(y la consulta inversa para unidades sobrantes).* |
| 7 | Una unidad no puede estar en un contrato `ACTIVO` y en un mantenimiento `EN_PROCESO` simultáneamente, ni tener más de un mantenimiento `EN_PROCESO`. | `SELECT cod_unidad FROM MANTENIMIENTO WHERE estado = 'EN_PROCESO' GROUP BY cod_unidad HAVING COUNT(*) > 1;` y `SELECT m.cod_unidad FROM MANTENIMIENTO m JOIN DETALLE_CONTRATO dc ON dc.cod_unidad = m.cod_unidad JOIN CONTRATO c ON c.num_contrato = dc.num_contrato WHERE m.estado = 'EN_PROCESO' AND c.estado = 'ACTIVO';` |
| 8 | Todo mantenimiento correctivo vinculado a una devolución debe corresponder a una unidad reportada como `DANADA` en dicha devolución, y el empleado técnico debe pertenecer a la sede de la unidad. | `SELECT m.cod_mantenimiento FROM MANTENIMIENTO m JOIN UNIDAD_MAQUINARIA u ON u.cod_unidad = m.cod_unidad JOIN EMPLEADO e ON e.cod_empleado = m.cod_empleado WHERE e.cod_sucursal <> u.cod_sucursal OR (m.cod_devolucion IS NOT NULL AND NOT EXISTS (SELECT 1 FROM DETALLE_DEVOLUCION dd WHERE dd.cod_devolucion = m.cod_devolucion AND dd.cod_unidad = m.cod_unidad AND dd.condicion = 'DANADA'));` |
| 9 | Sincronización de `UNIDAD_MAQUINARIA.estado_operativo` al alquilar (`ALQUILADA`), devolver (`DISPONIBLE` o `EN_MANTENIMIENTO`) y concluir mantenimiento (`DISPONIBLE` o `FUERA_DE_SERVICIO`). | Comprobación mediante consultas de cruce entre el último estado de `CONTRATO`, `DEVOLUCION` y `MANTENIMIENTO` frente a `UNIDAD_MAQUINARIA.estado_operativo`. |

---

## 8. Supuestos del Diseño

1. **Clave sustituta en `MUNICIPIO`:** Se asigna `id_municipio` como clave primaria para evitar repetir el nombre del municipio como clave foránea en `SUCURSAL`, manteniendo `UNIQUE (cod_departamento, nombre_municipio)` para cumplir la unicidad dentro del departamento.
2. **Cargo y sucursal únicos por empleado:** Se registra únicamente el cargo y la sucursal actuales del empleado, sin historial de cambios.
3. **Teléfono y dirección simples:** Se almacena un teléfono y una dirección por sucursal, empleado y cliente, ya que el enunciado los describe en singular y no exige consultar componentes de dirección por separado.
4. **Tipos de cliente y documento:** `tipo_cliente` se restringe mediante `CHECK ('INDIVIDUAL', 'EMPRESA')` por ser un dominio fijo del enunciado, mientras que `TIPO_DOCUMENTO` se conserva como tabla catálogo para permitir incorporar nuevos documentos sin modificar la estructura de `CLIENTE`.
5. **Estado operativo de la unidad:** Se modela como atributo `estado_operativo` en `UNIDAD_MAQUINARIA` con restricción `CHECK` para los cuatro estados del enunciado y valor `DEFAULT 'DISPONIBLE'` al ingresar nuevas unidades.
6. **Disponibilidad por consulta:** La totalidad de unidades y el conteo de disponibles por modelo no se almacenan como columnas físicas para evitar redundancia; se calculan mediante consultas sobre `UNIDAD_MAQUINARIA`.
7. **Sede del contrato derivada del empleado responsable:** `CONTRATO` no duplica `cod_sucursal` como clave foránea, ya que cada empleado está asignado a una única sucursal (sin traslados en Fase 1). Mantener `cod_sucursal` en `CONTRATO` introduciría la dependencia transitiva `num_contrato → cod_empleado → cod_sucursal`, violando 3FN. La sede del contrato se obtiene directamente mediante `CONTRATO.cod_empleado → EMPLEADO.cod_sucursal`.
8. **Importe contratado calculado:** El importe por línea y el `importe_total` del contrato son derivados de `DETALLE_CONTRATO.tarifa_aplicada` y los días calendario contratados (`GREATEST(1, fecha_prevista_devolucion - fecha_inicio)`), por lo que no se almacenan como columnas físicas.
9. **Estados de contrato y métodos de pago:** Se modelan mediante restricciones `CHECK` y valores `DEFAULT` (`'ACTIVO'` para `CONTRATO.estado` y `'EFECTIVO'` para `PAGO.metodo_pago`) por tratarse de dominios cerrados definidos en el enunciado.
10. **Inspección separada en `DETALLE_DEVOLUCION`:** La condición y observaciones de recepción se almacenan en su propia entidad asociativa `DETALLE_DEVOLUCION` en lugar de `DETALLE_CONTRATO`, evitando valores nulos estructurales en contratos activos o anulados y garantizando `condicion NOT NULL` al devolver.
11. **Costo de mantenimiento no cobrable al cliente:** Conforme al alcance de Fase 1 (sin recargos, descuentos ni impuestos), el `costo` del mantenimiento correctivo se registra exclusivamente en `MANTENIMIENTO` para reportes internos de costos y no modifica el importe del contrato.
12. **Vínculo directo de `MANTENIMIENTO` con unidad y devolución:** `cod_unidad` es siempre obligatorio en `MANTENIMIENTO` para consolidar el historial completo de cada máquina en una sola clave foránea, mientras que `cod_devolucion` es opcional y únicamente permitido cuando `tipo = 'CORRECTIVO'`.
13. **Cierre de intervención de mantenimiento:** `fecha_fin` y `costo` permanecen en `NULL` mientras `estado = 'EN_PROCESO'` y pasan a ser obligatorios al registrar un estado final (`COMPLETADO_EXITO` o `COMPLETADO_SIN_EXITO`), garantizado mediante una restricción `CHECK`.

---

## 9. Instrucciones de Ejecución en Oracle Database

### 9.1. Requisitos previos
- **Oracle Database 26ai Free** en ejecución (contenedor Docker `container-registry.oracle.com/database/free:23.26.3.0`, puerto `1521`, servicio `FREEPDB1`).
- **Oracle SQL Developer** conectado a la instancia local (`localhost:1521/FREEPDB1`).
- Un esquema de trabajo vacío (usuario `LAB_DB1` creado desde `SYSTEM` con privilegios `CREATE SESSION`, `CREATE TABLE`, `CREATE VIEW`, `CREATE SEQUENCE` y cuota ilimitada en `USERS`).

### 9.2. Orden de ejecución
1. Conectarse en **Oracle SQL Developer** con el usuario del esquema vacío (`LAB_DB1`).
2. Abrir el archivo **`01_ddl.sql`** y ejecutarlo completo con **`F5`** (*Ejecutar Script*). Debe crear las **17 tablas** y aplicar los **63 `ALTER TABLE`** (`PK`, `UNIQUE`, `CHECK` y `FK`) sin errores.
3. Abrir el archivo **`02_pruebas.sql`** y ejecutarlo con **`F5`**:
   - Primero se ejecutan las pruebas positivas (**P1** a **P5**), la verificación complementaria de devoluciones y mantenimientos, `COMMIT` y las consultas `SELECT` de confirmación de valores `DEFAULT`.
   - A continuación se ejecutan las pruebas negativas (**N1** a **N5**). Cada sentencia negativa provoca de manera intencional un error `ORA-` documentado que comprueba la efectividad de las restricciones declarativas.

---

## 10. Evidencia de Implementación y Pruebas de Integridad

### 10.1. Ejecución de `01_ddl.sql` en esquema vacío

El script `01_ddl.sql` se ejecutó sobre el esquema vacío `LAB_DB1` en Oracle Database 26ai Free sin errores (17 tablas creadas y 63 sentencias `ALTER TABLE` aplicadas en 1.196 segundos).

![Evidencia DDL. Ejecución exitosa de 01_ddl.sql en Oracle SQL Developer](imagenes/03_evidencia_oracle/00_ejecucion_ddl.png)

*Figura 14. Ejecución completa de `01_ddl.sql` en esquema vacío `LAB_DB1` sin errores.*

---

### 10.2. Pruebas Positivas (`P1`–`P5`), Verificación Módulo 4 y Valores `DEFAULT`

| Prueba | Descripción | Resultado obtenido |
|---|---|---|
| **P1** | Inserta `DEPARTAMENTO`, `MUNICIPIO` y `SUCURSAL` válidos. | 3 filas insertadas sin errores. |
| **P2** | Inserta `CARGO`, `EMPLEADO`, `TIPO_DOCUMENTO` y `CLIENTE` válidos (incluyendo cliente empresarial con `correo = NULL`). | 8 filas insertadas sin errores. |
| **P3** | Inserta `CATEGORIA`, `MARCA`, `MODELO` y `UNIDAD_MAQUINARIA` omitiendo `estado_operativo`. | 5 filas insertadas; `estado_operativo` tomó `DEFAULT 'DISPONIBLE'`. |
| **P4** | Inserta `CONTRATO` (omitiendo `estado`) y `DETALLE_CONTRATO` válidos. | 2 filas insertadas; `estado` tomó `DEFAULT 'ACTIVO'`. |
| **P5** | Inserta `PAGO` válido asociado a `CON-001` (omitiendo `metodo_pago`). | 1 fila insertada; `metodo_pago` tomó `DEFAULT 'EFECTIVO'`. |
| **Complementaria** | Inserta `DEVOLUCION`, `DETALLE_DEVOLUCION` y dos intervenciones en `MANTENIMIENTO` (correctivo `EN_PROCESO` y preventivo `COMPLETADO_EXITO`). | 4 filas insertadas y `COMMIT` exitoso; valida `CHK_MANT_TIPO_DEV` y `CHK_MANT_CIERRE`. |

#### P1. Ubicación y sucursal válidas
![Prueba P1](imagenes/03_evidencia_oracle/positivas/P1_ubicacion_sucursal.png)

#### P2. Empleado y cliente válidos
![Prueba P2](imagenes/03_evidencia_oracle/positivas/P2_empleado_cliente.png)

#### P3. Modelo y unidad válidos
![Prueba P3](imagenes/03_evidencia_oracle/positivas/P3_modelo_unidad.png)

#### P4. Contrato y detalle válidos
![Prueba P4](imagenes/03_evidencia_oracle/positivas/P4_contrato_detalle.png)

#### P5. Pago válido asociado a un alquiler
![Prueba P5](imagenes/03_evidencia_oracle/positivas/P5_pago_valido.png)

#### Verificación complementaria de devoluciones y mantenimientos
![Prueba P6](imagenes/03_evidencia_oracle/positivas/P6_devolucion_mantenimiento.png)

#### Consultas de confirmación de valores `DEFAULT` (`UNIDAD_MAQUINARIA`, `CONTRATO` y `PAGO`)
![Consulta C1 - UNIDAD_MAQUINARIA](imagenes/03_evidencia_oracle/positivas/C1_default_unidad_maquinaria.png)

![Consulta C2 - CONTRATO](imagenes/03_evidencia_oracle/positivas/C2_default_contrato.png)

![Consulta C3 - PAGO](imagenes/03_evidencia_oracle/positivas/C3_default_pago.png)

---

### 10.3. Pruebas Negativas (`N1`–`N5`)

| Prueba | Condición probada | Código y restricción verificada en Oracle | Resultado |
|---|---|---|---|
| **N1** | PK duplicada (`DEPARTAMENTO.cod_departamento = 'DEP-01'`) | `ORA-00001` — `LAB_DB1.DEPARTAMENTO_PK` | Rechazada correctamente |
| **N2** | FK sin registro padre (`SUCURSAL.id_municipio = 'MUN-999'`) | `ORA-02291` — `LAB_DB1.SUCURSAL_MUNICIPIO_FK` | Rechazada correctamente |
| **N3** | Número de serie duplicado (`UNIDAD_MAQUINARIA.num_serie = 'SN-CAT-8801'`) | `ORA-00001` — `LAB_DB1.UNIDAD_MAQUINARIA_NUM_SERIE_UN` | Rechazada correctamente |
| **N4** | Valor `NULL` en atributo obligatorio (`CLIENTE.nombre_razon_social`) | `ORA-01400` — `NOT NULL` en `CLIENTE.NOMBRE_RAZON_SOCIAL` | Rechazada correctamente |
| **N5** | Monto de pago no positivo (`PAGO.monto = 0`) | `ORA-02290` — `LAB_DB1.CHK_PAGO_MONTO` | Rechazada correctamente |

#### N1. Rechazo de clave primaria duplicada (`ORA-00001`)
![Prueba N1](imagenes/03_evidencia_oracle/negativas/N1_pk_duplicada.png)

#### N2. Rechazo de clave foránea sin registro padre (`ORA-02291`)
![Prueba N2](imagenes/03_evidencia_oracle/negativas/N2_fk_sin_padre.png)

#### N3. Rechazo de número de serie duplicado (`ORA-00001` / `UNIQUE`)
![Prueba N3](imagenes/03_evidencia_oracle/negativas/N3_num_serie_duplicado.png)

#### N4. Rechazo de valor nulo en atributo obligatorio (`ORA-01400` / `NOT NULL`)
![Prueba N4](imagenes/03_evidencia_oracle/negativas/N4_nulo_en_obligatorio.png)

#### N5. Rechazo de monto de pago no positivo (`ORA-02290` / `CHECK`)
![Prueba N5](imagenes/03_evidencia_oracle/negativas/N5_monto_no_positivo.png)
