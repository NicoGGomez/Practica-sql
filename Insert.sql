-- Tenemos esta tabla:

CREATE TABLE materia (
    cod_materia INT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    creditos INT,
    anio_plan INT
);

-- Ejercicio 1 – INSERT básico
-- Consigna: insertar una materia con estos datos:
-- - Código: 101
-- - Nombre: Bases de Datos
-- - Créditos: 8
-- - Año del plan: 2024

INSERT INTO materia (cod_materia, nombre, creditos, anio_plan)
VALUES(101, 'Base de datos', 8, 2024);

-- Ejercicio 2 – INSERT con columnas omitidas
-- Tenemos la misma tabla. Insertá una materia con:
-- - Código: 102
-- - Nombre: Programación
-- - Créditos: 6
-- - Año del plan: dejarlo en NULL.

INSERT INTO materia (cod_materia, nombre, creditos, anio_plan)
VALUES(102, 'Programacion', 6, NULL);

-- Ejercicio 3 – INSERT múltiple
-- cod_materia	nombre	                creditos	anio_plan
-- 103	        Ingeniería de Software	8	        2023
-- 104	        Sistemas Operativos	    6	        2024
-- 105	        Programación Web	    5	        2025

INSERT INTO materia(cod_materia, nombre, creditos, anio_plan)
VALUES(103, 'Ingenieria de software', 8, 2023),
      (104, 'Sistemas operativos', 6, 2024),
      (105, 'Programacion web', 5, 2025);

-- Ejercicio 4 – INSERT múltiple
-- Insertá los siguientes registros en la tabla alumno:

-- legajo	nombre	    apellido	anio_ingreso
-- 201	    Lucas	    Fernández	2023
-- 202	    Martina	    López	    2024
-- 203	    Tomás	    González	2025

INSERT INTO alumno(legajo, nombre, apellido, anio_ingreso)
VALUES(201, 'Lucas', 'Fernandez', 2023),
      (202, 'Martina', 'Lopez', 2024),
      (203, 'Tomas', 'Gonzalez', 2025);