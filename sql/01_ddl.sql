-- Generado por Oracle SQL Developer Data Modeler 24.3.1.351.0831
--   en:        2026-12-09 16:38:10 CST
--   sitio:      Oracle Database 21c
--   tipo:      Oracle Database 21c



-- predefined type, no DDL - MDSYS.SDO_GEOMETRY

-- predefined type, no DDL - XMLTYPE

CREATE TABLE CARGO 
    ( 
     cod_cargo VARCHAR2 (20 CHAR)  NOT NULL , 
     nombre    VARCHAR2 (100 CHAR)  NOT NULL 
    ) 
;

ALTER TABLE CARGO 
    ADD CONSTRAINT CARGO_PK PRIMARY KEY ( cod_cargo ) ;

ALTER TABLE CARGO 
    ADD CONSTRAINT CARGO_nombre_UN UNIQUE ( nombre ) ;

CREATE TABLE CATEGORIA 
    ( 
     id_categoria VARCHAR2 (20 CHAR)  NOT NULL , 
     nombre       VARCHAR2 (100 CHAR)  NOT NULL 
    ) 
;

ALTER TABLE CATEGORIA 
    ADD CONSTRAINT CATEGORIA_PK PRIMARY KEY ( id_categoria ) ;

ALTER TABLE CATEGORIA 
    ADD CONSTRAINT CATEGORIA_nombre_UN UNIQUE ( nombre ) ;

CREATE TABLE CLIENTE 
    ( 
     cod_cliente         VARCHAR2 (20 CHAR)  NOT NULL , 
     tipo_cliente        VARCHAR2 (20 CHAR)  NOT NULL , 
     num_documento       VARCHAR2 (30 CHAR)  NOT NULL , 
     nombre_razon_social VARCHAR2 (150 CHAR)  NOT NULL , 
     direccion           VARCHAR2 (200 CHAR)  NOT NULL , 
     telefono            VARCHAR2 (20 CHAR)  NOT NULL , 
     correo              VARCHAR2 (150 CHAR) , 
     id_tipo_documento   VARCHAR2 (20 CHAR)  NOT NULL 
    ) 
;

ALTER TABLE CLIENTE 
    ADD CONSTRAINT CHK_CLIENTE_TIPO 
    CHECK (tipo_cliente IN ('EMPRESA', 'INDIVIDUAL')) 
;

ALTER TABLE CLIENTE 
    ADD CONSTRAINT CLIENTE_PK PRIMARY KEY ( cod_cliente ) ;

ALTER TABLE CLIENTE 
    ADD CONSTRAINT UQ_CLIENTE_DOCUMENTO UNIQUE ( id_tipo_documento , num_documento ) ;

CREATE TABLE CONTRATO 
    ( 
     num_contrato              VARCHAR2 (20 CHAR)  NOT NULL , 
     fecha_inicio              DATE  NOT NULL , 
     fecha_prevista_devolucion DATE  NOT NULL , 
     estado                    VARCHAR2 (20 CHAR) DEFAULT 'ACTIVO'  NOT NULL , 
     cod_cliente               VARCHAR2 (20 CHAR)  NOT NULL , 
     cod_empleado              VARCHAR2 (20 CHAR)  NOT NULL 
    ) 
;

ALTER TABLE CONTRATO 
    ADD CONSTRAINT CHK_CONTRATO_ESTADO 
    CHECK (estado IN ('ACTIVO', 'ANULADO', 'FINALIZADO')) 
;

ALTER TABLE CONTRATO 
    ADD CONSTRAINT CHK_CONTRATO_FECHAS 
    CHECK (fecha_prevista_devolucion >= fecha_inicio)
;
ALTER TABLE CONTRATO 
    ADD CONSTRAINT CONTRATO_PK PRIMARY KEY ( num_contrato ) ;

CREATE TABLE DEPARTAMENTO 
    ( 
     cod_departamento VARCHAR2 (20 CHAR)  NOT NULL , 
     nombre           VARCHAR2 (100 CHAR)  NOT NULL 
    ) 
;

ALTER TABLE DEPARTAMENTO 
    ADD CONSTRAINT DEPARTAMENTO_PK PRIMARY KEY ( cod_departamento ) ;

ALTER TABLE DEPARTAMENTO 
    ADD CONSTRAINT DEPARTAMENTO_nombre_UN UNIQUE ( nombre ) ;

CREATE TABLE DETALLE_CONTRATO 
    ( 
     tarifa_aplicada NUMBER (10,2)  NOT NULL , 
     num_contrato    VARCHAR2 (20 CHAR)  NOT NULL , 
     cod_unidad      VARCHAR2 (20 CHAR)  NOT NULL 
    ) 
;

ALTER TABLE DETALLE_CONTRATO 
    ADD CONSTRAINT chk_tarifa_aplicada 
    CHECK (tarifa_aplicada > 0) 
;

ALTER TABLE DETALLE_CONTRATO 
    ADD CONSTRAINT DETALLE_CONTRATO_PK PRIMARY KEY ( num_contrato, cod_unidad ) ;

CREATE TABLE DETALLE_DEVOLUCION 
    ( 
     condicion      VARCHAR2 (15 CHAR)  NOT NULL , 
     observaciones  VARCHAR2 (500 CHAR) , 
     cod_devolucion VARCHAR2 (20 CHAR)  NOT NULL , 
     cod_unidad     VARCHAR2 (20 CHAR)  NOT NULL 
    ) 
;

ALTER TABLE DETALLE_DEVOLUCION 
    ADD CONSTRAINT chk_condicion 
    CHECK (condicion IN ('BUENA', 'DANADA')) 
;

ALTER TABLE DETALLE_DEVOLUCION 
    ADD CONSTRAINT DETALLE_DEVOLUCION_PK PRIMARY KEY ( cod_devolucion, cod_unidad ) ;

CREATE TABLE DEVOLUCION 
    ( 
     cod_devolucion   VARCHAR2 (20 CHAR)  NOT NULL , 
     fecha_devolucion DATE  NOT NULL , 
     num_contrato     VARCHAR2 (20 CHAR)  NOT NULL , 
     cod_empleado     VARCHAR2 (20 CHAR)  NOT NULL 
    ) 
;

ALTER TABLE DEVOLUCION 
    ADD CONSTRAINT DEVOLUCION_PK PRIMARY KEY ( cod_devolucion ) ;

ALTER TABLE DEVOLUCION 
    ADD CONSTRAINT DEVOLUCION_num_contrato_UN UNIQUE ( num_contrato ) ;

CREATE TABLE EMPLEADO 
    ( 
     cod_empleado       VARCHAR2 (20 CHAR)  NOT NULL , 
     nombre             VARCHAR2 (100 CHAR)  NOT NULL , 
     correo             VARCHAR2 (150 CHAR)  NOT NULL , 
     telefono           VARCHAR2 (20 CHAR)  NOT NULL , 
     fecha_contratacion DATE  NOT NULL , 
     cod_sucursal       VARCHAR2 (20 CHAR)  NOT NULL , 
     cod_cargo          VARCHAR2 (20 CHAR)  NOT NULL 
    ) 
;

ALTER TABLE EMPLEADO 
    ADD CONSTRAINT EMPLEADO_PK PRIMARY KEY ( cod_empleado ) ;

ALTER TABLE EMPLEADO 
    ADD CONSTRAINT EMPLEADO_correo_UN UNIQUE ( correo ) ;

CREATE TABLE MANTENIMIENTO 
    ( 
     cod_mantenimiento VARCHAR2 (20 CHAR)  NOT NULL , 
     tipo              VARCHAR2 (20 CHAR)  NOT NULL , 
     fecha_inicio      DATE  NOT NULL , 
     fecha_fin         DATE , 
     descripcion       VARCHAR2 (500 CHAR)  NOT NULL , 
     costo             NUMBER (10,2) , 
     estado            VARCHAR2 (25 CHAR) DEFAULT 'EN_PROCESO'  NOT NULL , 
     cod_empleado      VARCHAR2 (20 CHAR)  NOT NULL , 
     cod_devolucion    VARCHAR2 (20 CHAR) , 
     cod_unidad        VARCHAR2 (20 CHAR)  NOT NULL 
    ) 
;

ALTER TABLE MANTENIMIENTO 
    ADD CONSTRAINT chk_tipo 
    CHECK (tipo IN ('CORRECTIVO', 'PREVENTIVO')) 
;

ALTER TABLE MANTENIMIENTO 
    ADD CONSTRAINT CHK_MANT_ESTADO 
    CHECK (estado IN ('COMPLETADO_EXITO', 'COMPLETADO_SIN_EXITO', 'EN_PROCESO')) 
;

ALTER TABLE MANTENIMIENTO 
    ADD CONSTRAINT CHK_MANT_FECHAS 
    CHECK (fecha_fin IS NULL OR fecha_fin >= fecha_inicio)
;


ALTER TABLE MANTENIMIENTO 
    ADD CONSTRAINT CHK_MANT_COSTO 
    CHECK (costo IS NULL OR costo >= 0)
;


ALTER TABLE MANTENIMIENTO 
    ADD CONSTRAINT CHK_MANT_TIPO_DEV 
    CHECK ((tipo = 'PREVENTIVO' AND cod_devolucion IS NULL) OR (tipo = 'CORRECTIVO'))
;


ALTER TABLE MANTENIMIENTO 
    ADD CONSTRAINT CHK_MANT_CIERRE 
    CHECK ((estado = 'EN_PROCESO' AND fecha_fin IS NULL AND costo IS NULL) OR (estado IN ('COMPLETADO_EXITO', 'COMPLETADO_SIN_EXITO') AND fecha_fin IS NOT NULL AND costo IS NOT NULL))
;
ALTER TABLE MANTENIMIENTO 
    ADD CONSTRAINT MANTENIMIENTO_PK PRIMARY KEY ( cod_mantenimiento ) ;

CREATE TABLE MARCA 
    ( 
     id_marca VARCHAR2 (20 CHAR)  NOT NULL , 
     nombre   VARCHAR2 (100 CHAR)  NOT NULL 
    ) 
;

ALTER TABLE MARCA 
    ADD CONSTRAINT MARCA_PK PRIMARY KEY ( id_marca ) ;

ALTER TABLE MARCA 
    ADD CONSTRAINT MARCA_nombre_UN UNIQUE ( nombre ) ;

CREATE TABLE MODELO 
    ( 
     cod_modelo    VARCHAR2 (20 CHAR)  NOT NULL , 
     nombre        VARCHAR2 (100 CHAR)  NOT NULL , 
     descripcion   VARCHAR2 (500 CHAR)  NOT NULL , 
     tarifa_diaria NUMBER (10,2)  NOT NULL , 
     id_categoria  VARCHAR2 (20 CHAR)  NOT NULL , 
     id_marca      VARCHAR2 (20 CHAR)  NOT NULL 
    ) 
;

ALTER TABLE MODELO 
    ADD CONSTRAINT chk_tarifa_diaria 
    CHECK (tarifa_diaria > 0) 
;

ALTER TABLE MODELO 
    ADD CONSTRAINT MODELO_PK PRIMARY KEY ( cod_modelo ) ;

CREATE TABLE MUNICIPIO 
    ( 
     id_municipio     VARCHAR2 (20 CHAR)  NOT NULL , 
     nombre_municipio VARCHAR2 (100 CHAR)  NOT NULL , 
     cod_departamento VARCHAR2 (20 CHAR)  NOT NULL 
    ) 
;

ALTER TABLE MUNICIPIO 
    ADD CONSTRAINT MUNICIPIO_PK PRIMARY KEY ( id_municipio ) ;

ALTER TABLE MUNICIPIO 
    ADD CONSTRAINT UQ_MUNICIPIO_DEPTO_NOM UNIQUE ( cod_departamento , nombre_municipio ) ;

CREATE TABLE PAGO 
    ( 
     cod_pago     VARCHAR2 (20 CHAR)  NOT NULL , 
     fecha_pago   DATE  NOT NULL , 
     monto        NUMBER (10,2)  NOT NULL , 
     metodo_pago  VARCHAR2 (20 CHAR) DEFAULT 'EFECTIVO'  NOT NULL , 
     num_contrato VARCHAR2 (20 CHAR)  NOT NULL 
    ) 
;

ALTER TABLE PAGO 
    ADD CONSTRAINT CHK_PAGO_MONTO 
    CHECK (monto > 0) 
;

ALTER TABLE PAGO 
    ADD CONSTRAINT chk_metodo_pago 
    CHECK (metodo_pago IN ('EFECTIVO', 'TARJETA', 'TRANSFERENCIA')) 
;

ALTER TABLE PAGO 
    ADD CONSTRAINT PAGO_PK PRIMARY KEY ( cod_pago ) ;

CREATE TABLE SUCURSAL 
    ( 
     cod_sucursal VARCHAR2 (20 CHAR)  NOT NULL , 
     nombre       VARCHAR2 (100 CHAR)  NOT NULL , 
     direccion    VARCHAR2 (200 CHAR)  NOT NULL , 
     telefono     VARCHAR2 (20 CHAR)  NOT NULL , 
     id_municipio VARCHAR2 (20 CHAR)  NOT NULL 
    ) 
;

ALTER TABLE SUCURSAL 
    ADD CONSTRAINT SUCURSAL_PK PRIMARY KEY ( cod_sucursal ) ;

CREATE TABLE TIPO_DOCUMENTO 
    ( 
     id_tipo_documento VARCHAR2 (20 CHAR)  NOT NULL , 
     nombre            VARCHAR2 (50 CHAR)  NOT NULL 
    ) 
;

ALTER TABLE TIPO_DOCUMENTO 
    ADD CONSTRAINT TIPO_DOCUMENTO_PK PRIMARY KEY ( id_tipo_documento ) ;

ALTER TABLE TIPO_DOCUMENTO 
    ADD CONSTRAINT TIPO_DOCUMENTO_nombre_UN UNIQUE ( nombre ) ;

CREATE TABLE UNIDAD_MAQUINARIA 
    ( 
     cod_unidad        VARCHAR2 (20 CHAR)  NOT NULL , 
     num_serie         VARCHAR2 (50 CHAR)  NOT NULL , 
     fecha_adquisicion DATE  NOT NULL , 
     estado_operativo  VARCHAR2 (25 CHAR) DEFAULT 'DISPONIBLE'  NOT NULL , 
     cod_modelo        VARCHAR2 (20 CHAR)  NOT NULL , 
     cod_sucursal      VARCHAR2 (20 CHAR)  NOT NULL 
    ) 
;

ALTER TABLE UNIDAD_MAQUINARIA 
    ADD CONSTRAINT chk_estado_operativo 
    CHECK (estado_operativo IN ('ALQUILADA', 'DISPONIBLE', 'EN_MANTENIMIENTO', 'FUERA_DE_SERVICIO')) 
;

ALTER TABLE UNIDAD_MAQUINARIA 
    ADD CONSTRAINT UNIDAD_MAQUINARIA_PK PRIMARY KEY ( cod_unidad ) ;

ALTER TABLE UNIDAD_MAQUINARIA 
    ADD CONSTRAINT UNIDAD_MAQUINARIA_num_serie_UN UNIQUE ( num_serie ) ;

ALTER TABLE CLIENTE 
    ADD CONSTRAINT CLIENTE_TIPO_DOCUMENTO_FK FOREIGN KEY 
    ( 
     id_tipo_documento
    ) 
    REFERENCES TIPO_DOCUMENTO 
    ( 
     id_tipo_documento
    ) 
;

ALTER TABLE CONTRATO 
    ADD CONSTRAINT CONTRATO_CLIENTE_FK FOREIGN KEY 
    ( 
     cod_cliente
    ) 
    REFERENCES CLIENTE 
    ( 
     cod_cliente
    ) 
;

ALTER TABLE CONTRATO 
    ADD CONSTRAINT CONTRATO_EMPLEADO_FK FOREIGN KEY 
    ( 
     cod_empleado
    ) 
    REFERENCES EMPLEADO 
    ( 
     cod_empleado
    ) 
;

ALTER TABLE DETALLE_CONTRATO 
    ADD CONSTRAINT DETALLE_CONTRATO_CONTRATO_FK FOREIGN KEY 
    ( 
     num_contrato
    ) 
    REFERENCES CONTRATO 
    ( 
     num_contrato
    ) 
;

ALTER TABLE DEVOLUCION 
    ADD CONSTRAINT DEVOLUCION_CONTRATO_FK FOREIGN KEY 
    ( 
     num_contrato
    ) 
    REFERENCES CONTRATO 
    ( 
     num_contrato
    ) 
;

ALTER TABLE DEVOLUCION 
    ADD CONSTRAINT DEVOLUCION_EMPLEADO_FK FOREIGN KEY 
    ( 
     cod_empleado
    ) 
    REFERENCES EMPLEADO 
    ( 
     cod_empleado
    ) 
;

ALTER TABLE EMPLEADO 
    ADD CONSTRAINT EMPLEADO_CARGO_FK FOREIGN KEY 
    ( 
     cod_cargo
    ) 
    REFERENCES CARGO 
    ( 
     cod_cargo
    ) 
;

ALTER TABLE EMPLEADO 
    ADD CONSTRAINT EMPLEADO_SUCURSAL_FK FOREIGN KEY 
    ( 
     cod_sucursal
    ) 
    REFERENCES SUCURSAL 
    ( 
     cod_sucursal
    ) 
;

ALTER TABLE DETALLE_CONTRATO 
    ADD CONSTRAINT FK_DETALLE_UNIDAD FOREIGN KEY 
    ( 
     cod_unidad
    ) 
    REFERENCES UNIDAD_MAQUINARIA 
    ( 
     cod_unidad
    ) 
;

ALTER TABLE DETALLE_DEVOLUCION 
    ADD CONSTRAINT FK_DETDEV_DEVOLUCION FOREIGN KEY 
    ( 
     cod_devolucion
    ) 
    REFERENCES DEVOLUCION 
    ( 
     cod_devolucion
    ) 
;

ALTER TABLE DETALLE_DEVOLUCION 
    ADD CONSTRAINT FK_DETDEV_UNIDAD FOREIGN KEY 
    ( 
     cod_unidad
    ) 
    REFERENCES UNIDAD_MAQUINARIA 
    ( 
     cod_unidad
    ) 
;

ALTER TABLE MANTENIMIENTO 
    ADD CONSTRAINT FK_MANT_UNIDAD FOREIGN KEY 
    ( 
     cod_unidad
    ) 
    REFERENCES UNIDAD_MAQUINARIA 
    ( 
     cod_unidad
    ) 
;

ALTER TABLE MANTENIMIENTO 
    ADD CONSTRAINT MANTENIMIENTO_DEVOLUCION_FK FOREIGN KEY 
    ( 
     cod_devolucion
    ) 
    REFERENCES DEVOLUCION 
    ( 
     cod_devolucion
    ) 
;

ALTER TABLE MANTENIMIENTO 
    ADD CONSTRAINT MANTENIMIENTO_EMPLEADO_FK FOREIGN KEY 
    ( 
     cod_empleado
    ) 
    REFERENCES EMPLEADO 
    ( 
     cod_empleado
    ) 
;

ALTER TABLE MODELO 
    ADD CONSTRAINT MODELO_CATEGORIA_FK FOREIGN KEY 
    ( 
     id_categoria
    ) 
    REFERENCES CATEGORIA 
    ( 
     id_categoria
    ) 
;

ALTER TABLE MODELO 
    ADD CONSTRAINT MODELO_MARCA_FK FOREIGN KEY 
    ( 
     id_marca
    ) 
    REFERENCES MARCA 
    ( 
     id_marca
    ) 
;

ALTER TABLE MUNICIPIO 
    ADD CONSTRAINT MUNICIPIO_DEPARTAMENTO_FK FOREIGN KEY 
    ( 
     cod_departamento
    ) 
    REFERENCES DEPARTAMENTO 
    ( 
     cod_departamento
    ) 
;

ALTER TABLE PAGO 
    ADD CONSTRAINT PAGO_CONTRATO_FK FOREIGN KEY 
    ( 
     num_contrato
    ) 
    REFERENCES CONTRATO 
    ( 
     num_contrato
    ) 
;

ALTER TABLE SUCURSAL 
    ADD CONSTRAINT SUCURSAL_MUNICIPIO_FK FOREIGN KEY 
    ( 
     id_municipio
    ) 
    REFERENCES MUNICIPIO 
    ( 
     id_municipio
    ) 
;

ALTER TABLE UNIDAD_MAQUINARIA 
    ADD CONSTRAINT UNIDAD_MAQUINARIA_MODELO_FK FOREIGN KEY 
    ( 
     cod_modelo
    ) 
    REFERENCES MODELO 
    ( 
     cod_modelo
    ) 
;

ALTER TABLE UNIDAD_MAQUINARIA 
    ADD CONSTRAINT UNIDAD_MAQUINARIA_SUCURSAL_FK FOREIGN KEY 
    ( 
     cod_sucursal
    ) 
    REFERENCES SUCURSAL 
    ( 
     cod_sucursal
    ) 
;



-- Informe de Resumen de Oracle SQL Developer Data Modeler: 
-- 
-- CREATE TABLE                            17
-- CREATE INDEX                             0
-- ALTER TABLE                             63
-- CREATE VIEW                              0
-- ALTER VIEW                               0
-- CREATE PACKAGE                           0
-- CREATE PACKAGE BODY                      0
-- CREATE PROCEDURE                         0
-- CREATE FUNCTION                          0
-- CREATE TRIGGER                           0
-- ALTER TRIGGER                            0
-- CREATE COLLECTION TYPE                   0
-- CREATE STRUCTURED TYPE                   0
-- CREATE STRUCTURED TYPE BODY              0
-- CREATE CLUSTER                           0
-- CREATE CONTEXT                           0
-- CREATE DATABASE                          0
-- CREATE DIMENSION                         0
-- CREATE DIRECTORY                         0
-- CREATE DISK GROUP                        0
-- CREATE ROLE                              0
-- CREATE ROLLBACK SEGMENT                  0
-- CREATE SEQUENCE                          0
-- CREATE MATERIALIZED VIEW                 0
-- CREATE MATERIALIZED VIEW LOG             0
-- CREATE SYNONYM                           0
-- CREATE TABLESPACE                        0
-- CREATE USER                              0
-- 
-- DROP TABLESPACE                          0
-- DROP DATABASE                            0
-- 
-- REDACTION POLICY                         0
-- 
-- ORDS DROP SCHEMA                         0
-- ORDS ENABLE SCHEMA                       0
-- ORDS ENABLE OBJECT                       0
-- 
-- ERRORS                                   0
-- WARNINGS                                 0
