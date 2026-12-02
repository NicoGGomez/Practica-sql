-- Simulacro de final N.º 2 – Bases de Datos


-- Ejercicio 1 – Restricciones declarativas (2 puntos)

-- 1.a) Se requiere garantizar que ningún satélite tenga una fecha de lanzamiento posterior a la fecha actual.

-- Resuelva utilizando el recurso declarativo más restrictivo posible según SQL estándar. Justifique.

CREATE ASSERTION check_satelite_posterior
CHECK (
	NOT EXISTS (
		SELECT 1
		FROM satélite s
		WHERE s.fecha_lanzamiento > CURRANT_DATE
	)
)

-- 1.b) Se necesita garantizar que toda estación terrena tenga al menos un contacto registrado.

-- Resuelva utilizando el recurso declarativo más restrictivo posible según SQL estándar. Justifique por qué utiliza ese recurso.

CREATE ASSERTION check_estacion_contacto
CHECK (
	EXIST (
		SELECT 1 
		FROM estacion_terrena et
		JOIN contacto_estacion ce ON et.id_estacion = ce.id_estacion
		GROUP BY ce.id_contacto
		HAVING COUNT(ce.id_contacto)
	)
)

-- Ejercicio 2 – Vistas (2 puntos)

-- 2.a) Crear una vista V1 que contenga todos los satélites cuyo estado sea ACTIVO y que tengan una vida útil estimada superior a 10 años.

-- La vista debe ser automáticamente actualizable en PostgreSQL siempre que sea posible.

CREATE OR REPLACE VIEW v1 AS
SELECT *
FROM satélite s  
WHERE s.estado = 'ACTIVO' AND s.vida_util_estimad > 10

-- 2.b) Analice la siguiente vista y seleccione las afirmaciones correctas:

CREATE VIEW V2 AS
SELECT *
FROM satelite s
WHERE EXISTS (
    SELECT 1
    FROM sensor se
    WHERE se.id_satelite = s.id_satelite
);

-- Opciones: B - E 

-- B - EXISTS con esas sintaxis nos obtiene al menos un sensor relacionado al satélite, para verificar q exista
-- E - si lo cambiamos por NOT EXISTS verificaríamos q no exista una relación

-- 2.c) Crear una vista V3 que liste los satélites lanzados desde el año 2020 que no tengan contactos registrados.

-- Debe ser automáticamente actualizable y evitar la migración de tuplas de la vista.

CREATE OR REPLACE VIEW v3 AS 
SELECT *
FROM satélite s 
WHERE BETWEEN '2020-01-01' AND CURRENT_DATE
	AND EXIST (
		SELECT 1
		FROM contacto_estacion ce
		WHERE s.id_satelite = ce.id_satelite 
		GROUP BY ce.id_satelite
		HAVING COUNT(ce.id_satelite)
	)

-- Ejercicio 3 – Funciones y procedimientos (1 punto)

-- Se necesita consultar todas las misiones asociadas a un satélite determinado que hayan comenzado después de una fecha ingresada por el usuario.

-- Mostrar:
-- - Nombre de la misión.
-- - Objetivo.
-- - Fecha de inicio.
-- - Fecha de finalización.
-- El identificador del satélite y la fecha deben ser parámetros de entrada.

-- Resuelva utilizando el recurso que considere más conveniente y justifique.

SELECT m.nombre, m.objetivo, m.fecha_inicio, m.fecha_fin
































