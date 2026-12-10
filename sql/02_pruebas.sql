-- =============================================================================
-- MaquiRent GT — Fase 1
-- Archivo: 02_pruebas.sql
-- Descripción: Carga mínima de datos y pruebas de integridad declarativa
-- (5 pruebas positivas y 5 pruebas negativas).
-- Motor: Oracle Database 26ai Free 
-- =============================================================================

-- =============================================================================
-- PRUEBAS POSITIVAS (P1 - P5)
-- =============================================================================

-- -----------------------------------------------------------------------------
-- P1. Inserta ubicación (DEPARTAMENTO, MUNICIPIO) y SUCURSAL válidas
-- Resultado esperado: 3 filas insertadas sin errores.
-- -----------------------------------------------------------------------------
INSERT INTO DEPARTAMENTO (cod_departamento, nombre)
VALUES ('DEP-01', 'Guatemala');

INSERT INTO MUNICIPIO (id_municipio, nombre_municipio, cod_departamento)
VALUES ('MUN-01', 'Guatemala', 'DEP-01');

INSERT INTO SUCURSAL (cod_sucursal, nombre, direccion, telefono, id_municipio)
VALUES ('SUC-01', 'Sede Central Zona 9', '7a avenida 12-40', '2331-1000', 'MUN-01');

-- -----------------------------------------------------------------------------
-- P2. Inserta EMPLEADO (con CARGO) y CLIENTE (con TIPO_DOCUMENTO) válidos
-- Resultado esperado: 5 filas insertadas sin errores (incluye cliente sin correo).
-- -----------------------------------------------------------------------------
INSERT INTO CARGO (cod_cargo, nombre)
VALUES ('CAR-01', 'Asesor de Alquiler');

INSERT INTO CARGO (cod_cargo, nombre)
VALUES ('CAR-02', 'Tecnico de Mantenimiento');

INSERT INTO EMPLEADO (cod_empleado, nombre, correo, telefono, fecha_contratacion, cod_sucursal, cod_cargo)
VALUES ('EMP-01', 'Carlos Mendez', 'cmendez@maquirent.gt', '5510-1001', DATE '2024-03-01', 'SUC-01', 'CAR-01');

INSERT INTO EMPLEADO (cod_empleado, nombre, correo, telefono, fecha_contratacion, cod_sucursal, cod_cargo)
VALUES ('EMP-02', 'Ana Morales', 'amorales@maquirent.gt', '5510-1002', DATE '2024-05-15', 'SUC-01', 'CAR-02');

INSERT INTO TIPO_DOCUMENTO (id_tipo_documento, nombre)
VALUES ('TD-01', 'DPI');

INSERT INTO TIPO_DOCUMENTO (id_tipo_documento, nombre)
VALUES ('TD-02', 'NIT');

INSERT INTO CLIENTE (cod_cliente, tipo_cliente, num_documento, nombre_razon_social, direccion, telefono, correo, id_tipo_documento)
VALUES ('CLI-01', 'INDIVIDUAL', '2985123450101', 'Juan Lopez', '6a calle 4-15, zona 1', '5401-1122', 'jlopez@correo.gt', 'TD-01');

INSERT INTO CLIENTE (cod_cliente, tipo_cliente, num_documento, nombre_razon_social, direccion, telefono, correo, id_tipo_documento)
VALUES ('CLI-02', 'EMPRESA', '8456123-9', 'Constructora Sol, S.A.', 'Boulevard Proceres 18-20, zona 10', '2299-4400', NULL, 'TD-02');

-- -----------------------------------------------------------------------------
-- P3. Inserta MODELO (con CATEGORIA y MARCA) y UNIDAD_MAQUINARIA válidos
--estado_operativo toma DEFAULT 'DISPONIBLE'.
-- -----------------------------------------------------------------------------
INSERT INTO CATEGORIA (id_categoria, nombre)
VALUES ('CAT-01', 'Excavacion');

INSERT INTO MARCA (id_marca, nombre)
VALUES ('MAR-01', 'Caterpillar');

INSERT INTO MODELO (cod_modelo, nombre, descripcion, tarifa_diaria, id_categoria, id_marca)
VALUES ('MOD-01', 'Miniexcavadora 301.7', 'Miniexcavadora hidraulica 1.7 ton', 850.00, 'CAT-01', 'MAR-01');

-- Se omite estado_operativo para comprobar DEFAULT 'DISPONIBLE'
INSERT INTO UNIDAD_MAQUINARIA (cod_unidad, num_serie, fecha_adquisicion, cod_modelo, cod_sucursal)
VALUES ('UNI-001', 'SN-CAT-8801', DATE '2025-02-10', 'MOD-01', 'SUC-01');

INSERT INTO UNIDAD_MAQUINARIA (cod_unidad, num_serie, fecha_adquisicion, cod_modelo, cod_sucursal)
VALUES ('UNI-002', 'SN-CAT-8802', DATE '2025-02-10', 'MOD-01', 'SUC-01');

-- -----------------------------------------------------------------------------
-- P4. Inserta CONTRATO y DETALLE_CONTRATO válidos
-- Resultado esperado: 2 filas insertadas; CONTRATO.estado toma DEFAULT 'ACTIVO'.
-- -----------------------------------------------------------------------------
-- Se omite estado para comprobar DEFAULT 'ACTIVO'
INSERT INTO CONTRATO (num_contrato, fecha_inicio, fecha_prevista_devolucion, cod_cliente, cod_empleado)
VALUES ('CON-001', DATE '2026-12-02', DATE '2026-12-04', 'CLI-01', 'EMP-01');

INSERT INTO DETALLE_CONTRATO (num_contrato, cod_unidad, tarifa_aplicada)
VALUES ('CON-001', 'UNI-001', 850.00);

-- -----------------------------------------------------------------------------
-- P5. Inserta un PAGO válido asociado a un alquiler
-- Resultado esperado: 1 fila insertada; metodo_pago toma DEFAULT 'EFECTIVO'.
-- -----------------------------------------------------------------------------
INSERT INTO PAGO (cod_pago, fecha_pago, monto, num_contrato)
VALUES ('PAG-001', DATE '2026-12-02', 1000.00, 'CON-001');

-- -----------------------------------------------------------------------------
-- Verificación complementaria de DEVOLUCION, DETALLE_DEVOLUCION y MANTENIMIENTO
-- (comprueba el funcionamiento completo  y los CHECK de)
-- -----------------------------------------------------------------------------
INSERT INTO DEVOLUCION (cod_devolucion, fecha_devolucion, num_contrato, cod_empleado)
VALUES ('DEV-001', DATE '2026-12-04', 'CON-001', 'EMP-01');

INSERT INTO DETALLE_DEVOLUCION (cod_devolucion, cod_unidad, condicion, observaciones)
VALUES ('DEV-001', 'UNI-001', 'DANADA', 'Fuga de aceite en sello hidraulico');

-- Mantenimiento correctivo EN_PROCESO (fecha_fin y costo NULL, estado DEFAULT 'EN_PROCESO')
INSERT INTO MANTENIMIENTO (cod_mantenimiento, tipo, fecha_inicio, fecha_fin, descripcion, costo, cod_empleado, cod_devolucion, cod_unidad)
VALUES ('MNT-001', 'CORRECTIVO', DATE '2026-12-04', NULL, 'Reemplazo de sello hidraulico', NULL, 'EMP-02', 'DEV-001', 'UNI-001');

-- Mantenimiento preventivo concluido (cod_devolucion NULL, fecha_fin y costo obligatorios)
INSERT INTO MANTENIMIENTO (cod_mantenimiento, tipo, fecha_inicio, fecha_fin, descripcion, costo, estado, cod_empleado, cod_devolucion, cod_unidad)
VALUES ('MNT-002', 'PREVENTIVO', DATE '2026-11-20', DATE '2026-11-21', 'Cambio de aceite y filtros', 450.00, 'COMPLETADO_EXITO', 'EMP-02', NULL, 'UNI-002');

COMMIT;

-- Consultas rápidas de confirmación de P1-P5 y valores DEFAULT
SELECT cod_unidad, num_serie, estado_operativo FROM UNIDAD_MAQUINARIA;
SELECT num_contrato, fecha_inicio, fecha_prevista_devolucion, estado FROM CONTRATO;
SELECT cod_pago, monto, metodo_pago, num_contrato FROM PAGO;


-- =============================================================================
-- PRUEBAS NEGATIVAS (N1 - N5)
-- Cada sentencia siguiente DEBE ser rechazada por Oracle Database.
-- =============================================================================

-- -----------------------------------------------------------------------------
-- N1. Rechaza una PK duplicada
-- Error esperado: ORA-00001: unique constraint (...DEPARTAMENTO_PK) violated
-- -----------------------------------------------------------------------------
INSERT INTO DEPARTAMENTO (cod_departamento, nombre)
VALUES ('DEP-01', 'Sacatepequez');

-- -----------------------------------------------------------------------------
-- N2. Rechaza una FK sin registro padre
-- -----------------------------------------------------------------------------
INSERT INTO SUCURSAL (cod_sucursal, nombre, direccion, telefono, id_municipio)
VALUES ('SUC-99', 'Sucursal Invalida', 'Calle falsa 123', '2200-0000', 'MUN-999');

-- -----------------------------------------------------------------------------
-- N3. Rechaza un número de serie duplicado (UNIQUE)
-- -----------------------------------------------------------------------------
INSERT INTO UNIDAD_MAQUINARIA (cod_unidad, num_serie, fecha_adquisicion, cod_modelo, cod_sucursal)
VALUES ('UNI-099', 'SN-CAT-8801', DATE '2025-03-01', 'MOD-01', 'SUC-01');

-- -----------------------------------------------------------------------------
-- N4. Rechaza un valor nulo en atributo obligatorio (NOT NULL)
-- -----------------------------------------------------------------------------
INSERT INTO CLIENTE (cod_cliente, tipo_cliente, num_documento, nombre_razon_social, direccion, telefono, correo, id_tipo_documento)
VALUES ('CLI-99', 'INDIVIDUAL', '1111222230101', NULL, 'Zona 4', '5500-0000', NULL, 'TD-01');

-- -----------------------------------------------------------------------------
-- N5. Rechaza un monto de pago no positivo (CHECK)
-- -----------------------------------------------------------------------------
INSERT INTO PAGO (cod_pago, fecha_pago, monto, metodo_pago, num_contrato)
VALUES ('PAG-99', DATE '2026-12-03', 0, 'EFECTIVO', 'CON-001');
