-- ORACLE: ejecutar como script (F5 en SQL Developer; SQL*Plus o SQLcl).
-- Se recrean las cuatro tablas del ejercicio y se eliminan sus datos previos.
-- Requiere permisos CREATE TABLE y espacio/cuota en el esquema actual.
-- Solo se ignora ORA-00942 (tabla inexistente); otros errores se propagan.
BEGIN
    EXECUTE IMMEDIATE 'DROP TABLE ventas';
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE != -942 THEN
            RAISE;
        END IF;
END;
/

BEGIN
    EXECUTE IMMEDIATE 'DROP TABLE proveedor';
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE != -942 THEN
            RAISE;
        END IF;
END;
/

BEGIN
    EXECUTE IMMEDIATE 'DROP TABLE pieza';
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE != -942 THEN
            RAISE;
        END IF;
END;
/

BEGIN
    EXECUTE IMMEDIATE 'DROP TABLE proyecto';
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE != -942 THEN
            RAISE;
        END IF;
END;
/

create table proveedor(
codpro varchar2(3) not null primary key,
nompro varchar2(30) not null,
status number check(status>=1 and status<=10),
ciudad varchar2(15)
);
create table pieza(
codpie varchar2(3) not null primary key,
nompie varchar2(10) not null,
color varchar2(10),
peso number(5,2) check(peso>0 and peso<=100),
ciudad varchar2(15)
);

create table proyecto(
codpj varchar2(3) not null primary key,
nompj varchar2(20) not null,
ciudad varchar2(15)
);

create table ventas(
codpro varchar2(3) references proveedor(codpro),
codpie varchar2(3) references pieza(codpie),
codpj varchar2(3) references proyecto(codpj),
cantidad number(4),
fecha date default sysdate,
primary key(codpro, codpie, codpj)
);

insert into proveedor values('S1','Jose Fernandez',2,'Chilpancingo');
insert into proveedor values('S2','Manuel Vidal',1,'Iguala');
insert into proveedor values('S3','Luisa Gomez',3,'Acapulco');
insert into proveedor values('S4','Pedro Sanchez',4,'Taxco');
insert into proveedor values('S5','Maria Reyes',5,'Zihuatanejo');


insert into pieza values('P1','Tuerca','Gris',2.5,'Acapulco');
insert into pieza values('P2','Tornillo','Rojo',1.25,'Chilpancingo');
insert into pieza values('P3','Arandela','Blanco',3,'Taxco');
insert into pieza values('P4','Clavo','Gris',5.5,'Iguala');
insert into pieza values('P5','Alcayata','Blanco',10,'Zihuatanejo');


insert into proyecto values('J1','Proyecto1','Chilpancingo');
insert into proyecto values('J2','Proyecto2','Chilpancingo');
insert into proyecto values('J3','Proyecto3','Acapulco');
insert into proyecto values('J4','Proyecto4','Taxco');


insert into ventas values('S1','P1','J2',100,DATE '2000-12-25');
insert into ventas values('S1','P1','J3',500,DATE '2000-01-30');
insert into ventas values('S1','P2','J1',200,DATE '2000-02-02');
insert into ventas values('S2','P2','J2',15,DATE '2000-05-25');
insert into ventas values('S4','P2','J3',1700,DATE '2000-12-14');
insert into ventas values('S1','P3','J1',800,DATE '2000-01-12');
insert into ventas values('S5','P3','J2',30,DATE '2000-12-10');
insert into ventas values('S1','P4','J1',10,DATE '2000-11-25');
insert into ventas values('S1','P4','J3',250,DATE '2000-05-12');
insert into ventas values('S2','P5','J2',300,DATE '2000-08-10');
insert into ventas values('S2','P2','J1',4500,DATE '2000-07-25');
insert into ventas values('S3','P1','J1',90,DATE '2000-07-01');
insert into ventas values('S3','P2','J1',190,DATE '2000-05-30');
insert into ventas values('S3','P5','J3',20,DATE '2000-06-26');
insert into ventas values('S4','P5','J1',15,DATE '2000-04-14');
insert into ventas values('S4','P3','J1',100,DATE '2000-09-22');
insert into ventas values('S4','P1','J3',1500,DATE '2000-08-21');
insert into ventas values('S1','P1','J1',150,DATE '2000-02-28');
insert into ventas values('S1','P4','J4',290,DATE '2000-01-02');
insert into ventas values('S1','P2','J4',1750,DATE '2000-12-13');

COMMIT;

//Tarea sobre Vistas
SELECT table_name
FROM user_tables
WHERE table_name IN (
    'PROVEEDOR',
    'PIEZA',
    'PROYECTO',
    'VENTAS'
)
ORDER BY table_name;

SELECT * FROM PROVEEDOR;
SELECT * FROM VENTAS;
SELECT * FROM PROYECTO;
SELECT * FROM PIEZA;

//vista del primer trimestre
CREATE OR REPLACE VIEW VTRIMESTRE1 AS
SELECT
    PR.NOMPRO,
    PI.NOMPIE,
    PJ.NOMPJ,
    V.CANTIDAD,
    V.FECHA
FROM VENTAS V
JOIN PROVEEDOR PR
    ON V.CODPRO = PR.CODPRO
JOIN PIEZA PI
    ON V.CODPIE = PI.CODPIE
JOIN PROYECTO PJ
    ON V.CODPJ = PJ.CODPJ
WHERE EXTRACT(MONTH FROM V.FECHA) IN (1, 2, 3);

SELECT * FROM vtrimestre1;
-- UPDATE
UPDATE vTrimestre1
SET cantidad = 999
WHERE nompro = 'Jose Fernandez'
AND nompie = 'Tuerca';

SELECT *
FROM vTrimestre1
WHERE nompro = 'Jose Fernandez'
AND nompie = 'Tuerca';

ROLLBACK;
-- UPDATE nombre del proveedor
UPDATE vTrimestre1
SET nompro = 'Proveedor Modificado'
WHERE nompro = 'Jose Fernandez';

ROLLBACK;
-- INSERT en la vista
INSERT INTO vTrimestre1
(nompro, nompie, nompj, cantidad, fecha)
VALUES
('Nuevo Prov', 'Nueva Pieza', 'Nuevo Proy', 50,
 DATE '2026-02-20');

ROLLBACK;
-- DELETE en la vista
DELETE FROM vTrimestre1
WHERE nompro = 'Jose Fernandez';

ROLLBACK;
-- PreparedStatement
SELECT *
FROM vTrimestre1
WHERE nompro = 'Jose Fernandez'
AND cantidad >= 150;