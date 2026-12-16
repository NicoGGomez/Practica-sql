-- Modelo de final 2 – Bases de Datos

-- 1) Restricciones declarativas

-- Defina las siguientes restricciones utilizando el recurso declarativo más restrictivo posible. Incluya su implementación completa en SQL estándar y justifique el tipo de restricción elegido.

-- a) Un usuario no puede tener más de 3 libros pendientes de devolución simultáneamente. Se considera pendiente un libro cuyo campo fecha_devolucion es NULL y cuyo préstamo tiene estado 'ACTIVO'.

CREATE ASSERTION chk_libro_prestamo
CHECK (
    NOT EXISTS (
            SELECT p.usuario_id
            FROM prestamo p
            JOIN d.id_prestamo = p.id_prestamo
            WHERE d.fecha_devolucion IS NULL
            AND p.estado = 'ACTIVO'
            GROUP BY p.usuario_id
            HAVING COUNT(d.id_libro) > 3
    )
)

-- b) La fecha de devolución de un libro no puede ser anterior a la fecha en que se realizó el préstamo.

CREATE ASSERTION chk_fecha_devol
CHECK (
    NOT EXISTS (
        SELECT 1 
        FROM detalle_prestamo d
        JOIN prestamo p ON p.id_prestamo = d.id_prestamo
        WHERE d.fecha_devolucion < p.fecha_prestamo
    )
)

-- 2) Triggers para restricciones no soportadas

-- Para cada restricción del ejercicio 1 que no pueda implementarse declarativamente en PostgreSQL, justifique todos los eventos críticos que se deben controlar (sólo los necesarios) y escriba las declaraciones de los triggers necesarios para mantener dicha restricción.

-- No implemente las funciones.

CREATE OR REPLACE TRIGGER trg_fecha_dev_detalle
BEFORE INSERT OR UPDATE ON detalle_prestamo
FOR EACH ROW
EXECUTE FUNCTION analizar_fecha_devol()

CREATE OR REPLACE TRIGGER trg_fecha_dev_prestamo
BEFORE UPDATE OF fecha_prestamo ON prestamo
FOR EACH ROW 
EXECUTE FUNCTION analizar_fecha_devol()

-- 3) Funciones de ventana

-- Realice una consulta SQL utilizando exclusivamente funciones de ventana para obtener:

-- La cantidad de préstamos realizados por cada usuario.

-- El ranking de usuarios según la cantidad de préstamos realizados, ordenados de mayor a menor.

-- En caso de empate, los usuarios deben compartir la misma posición en el ranking.

-- Mostrar el ID del usuario, nombre, cantidad de préstamos y ranking.

CREATE OR REPLACE VIEW v1 AS
SELECT
    id_usuario,
    nombre,
    cant_prest_user,
    RANK() OVER (
        ORDER BY cant_prest_user DESC
    ) AS ranking
FROM (
    SELECT
        u.id_usuario,
        u.nombre,
        COUNT(p.id_prestamo) OVER (
            PARTITION BY u.id_usuario
        ) AS cant_prest_user
    FROM usuario u
    LEFT JOIN prestamo p
        ON p.usuario_id = u.id_usuario
) AS sub;

-- 4) Vistas

-- Se requiere definir las siguientes vistas sobre el esquema dado, de manera que resulten automáticamente actualizables en PostgreSQL siempre que sea posible.

-- a) Defina las siguientes vistas:

-- V1: Obtener los usuarios que tienen más de un préstamo registrado y cuyos préstamos no contienen libros devueltos.

CREATE OR REPLACE VIEW v1 AS
SELECT u.*
FROM usuario u
WHERE (
    SELECT COUNT(*)
    FROM prestamo p
    WHERE p.usuario_id = u.id_usuario
) > 1
AND NOT EXISTS (
    SELECT 1
    FROM prestamo p
    JOIN detalle_prestamo dp
        ON dp.id_prestamo = p.id_prestamo
    WHERE p.usuario_id = u.id_usuario
      AND dp.fecha_devolucion IS NOT NULL
);

-- V2: Obtener las 5 categorías que tienen mayor cantidad de libros registrados en la biblioteca, mostrando todos los datos de cada categoría.

CREATE OR REPLACE VIEW v2 AS 
SELECT c.*
FROM categoria_libro c 
JOIN libro l ON l.id_categoria = c.id_categoria
            AND l.id_tipo_cat = c.id_tipo_cat
GROUP BY c.id_categoria, c.id_tipo_cat
ORDER BY COUNT(l.id_libro) DESC
LIMIT 5

-- b) Discuta si la siguiente vista resulta automáticamente actualizable en PostgreSQL. Justifique claramente su respuesta.

CREATE VIEW vw_resumen_usuarios AS
SELECT
    u.id_usuario,
    u.nombre,
    u.apellido,
    COUNT(p.id_prestamo) AS cantidad_prestamos,
    MAX(p.fecha_prestamo) AS ultimo_prestamo
FROM usuario u
LEFT JOIN prestamo p
    ON p.usuario_id = u.id_usuario
GROUP BY
    u.id_usuario,
    u.nombre,
    u.apellido;