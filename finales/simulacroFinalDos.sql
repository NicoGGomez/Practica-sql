-- Modelo de final 2 – Bases de Datos

-- 1) Restricciones declarativas

-- Defina las siguientes restricciones utilizando el recurso declarativo más restrictivo posible. Incluya su implementación completa en SQL estándar y justifique el tipo de restricción elegido.

-- a) Un usuario no puede tener más de 3 libros pendientes de devolución simultáneamente. Se considera pendiente un libro cuyo campo fecha_devolucion es NULL y cuyo préstamo tiene estado 'ACTIVO'.

CREATE ASSERTION chk_libro_pend
CHECK (
    NOT EXISTS (
        SELECT p.*
        FROM prestamo p
        JOIN detalle_prestamo d ON d.id_prestamo = p.id_prestamo
        WHERE d.fecha_devolucion IS NULL AND p.estado = 'ACTIVO'
        GROUP BY p.usuario_id
        HAVING COUNT(p.id_prestamo) > 3
    )
)

-- b) La fecha de devolución de un libro no puede ser anterior a la fecha en que se realizó el préstamo.

CREATE ASSERTION chk_fechas
CHECK (
    NOT EXISTS (
        SELECT 1
        FROM detalla_prestamo d 
        JOIN prestamo p ON p.id_prestamo = d.id_prestamo
        WHERE d.fecha_devolucion < p.fecha_prestamo
    )
)


-- 2) Triggers para restricciones no soportadas

-- Para cada restricción del ejercicio 1 que no pueda implementarse declarativamente en PostgreSQL, justifique todos los eventos críticos que se deben controlar (sólo los necesarios) y escriba las declaraciones de los triggers necesarios para mantener dicha restricción.

-- No implemente las funciones.

CREATE OR REPLACE TRIGGER trg_fecha_detalle_prestamo
BEFORE INSERT OR UPDATE OF fecha_devolucion ON detalle_prestamo
FOR EACH ROW 
EXECUTE FUNCTION ver_fecha()

CREATE OR REPLACE TRIGGER trg_fecha_prestamo
BEFORE INSERT OR UPDATE OF fecha_prestamo ON prestamo
FOR EACH ROW 
EXECUTE FUNCTION ver_fecha()

-- 3) Funciones de ventana

-- Realice una consulta SQL utilizando exclusivamente funciones de ventana para obtener:

-- La cantidad de préstamos realizados por cada usuario.

-- El ranking de usuarios según la cantidad de préstamos realizados, ordenados de mayor a menor.

-- En caso de empate, los usuarios deben compartir la misma posición en el ranking.

-- Mostrar el ID del usuario, nombre, cantidad de préstamos y ranking.

CREATE OR REPLACE VIEW v_funciones_ventana AS 
SELECT u.id_usuario, 
       u.nombre, 
       cant_pres_por_usuario,
       RANK() OVER ( ORDER BY cant_pres_por_usuario DESC ) AS ranking
FROM (
    SELECT u.id_usuario, 
           u.nombre, 
           COUNT(p.id_prestamo) OVER (PARTITION BY p.id_usuario) AS cant_pres_por_usuario
    FROM usuario u
    JOIN prestamo p ON p.usuario_id = u.id_usuario
)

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
    JOIN detalle_prestamo d
      ON d.id_prestamo = p.id_prestamo
    WHERE p.usuario_id = u.id_usuario
      AND d.fecha_devolucion IS NOT NULL
);

-- V2: Obtener las 5 categorías que tienen mayor cantidad de libros registrados en la biblioteca, mostrando todos los datos de cada categoría.

CREATE OR REPLACE VIEW v2 AS
SELECT c.*
FROM categoria_libro c
JOIN libro l ON c.id_tipo_cat = l.id_tipo_cat
            AND c.id_categoria = l.id_categoria
GROUP BY c.id_categoria, c.id_tipo_cat
ORDER BY COUNT(id_libro) DESC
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

-- Esta vista no es automáticamente actualizable en PostgreSQL debido a que utiliza funciones de agregación como COUNT() y MAX(), además de GROUP BY y un JOIN. Estas operaciones generan resultados agrupados y derivados de múltiples registros

-- 5) Automatización del registro histórico

-- Se desea automatizar el registro histórico de los préstamos. Implemente en PostgreSQL los triggers y funciones necesarios para cumplir los siguientes requerimientos:

-- a) Cada vez que se registre un nuevo préstamo, se debe insertar en HISTORIAL_PRESTAMO el evento 'NUEVO PRESTAMO' junto con la fecha de creación del préstamo.

CREATE OR REPLACE TRIGGER nuevo_prestamo
AFTER INSERT ON prestamo
FOR EACH ROW 
EXECUTE FUNCTION nuevo_prestamo()

CREATE OR REPLACE FUNCTION nuevo_prestamo()
RETURNS TRIGGER AS $$
BEGIN 

    INSERT INTO historial_prestamo(evento, fecha)
    VALUES('Nuevo prestamo', NEW.fecha_prestamo);

    RETURN NEW;

END;
$$ LANGUAGE plpgsql;

-- b) Cuando se elimine un libro de un préstamo, se debe registrar en HISTORIAL_PRESTAMO el evento 'LIBRO ELIMINADO' junto con el identificador del libro eliminado.

CREATE OR REPLACE TRIGGER eliminacion_prestamo
AFTER DELETE ON detalle_prestamo
FOR EACH ROW 
EXECUTE FUNCTION eliminacion_prestamo()

CREATE OR REPLACE FUNCTION eliminacion_prestamo()
RETURNS TRIGGER AS $$
BEGIN 

    INSERT INTO historial_prestamo (evento)
    VALUE('Libro eliminado:' || OLD.id_libro)

END;
$$ LANGUAGE plpgsql;

-- c) Cuando un préstamo quede sin libros pendientes de devolución, su estado debe cambiar automáticamente a 'FINALIZADO' y debe registrarse el evento 'PRESTAMO FINALIZADO' en HISTORIAL_PRESTAMO.

CREATE OR REPLACE TRIGGER actualizacion_estado
AFTER UPDATE OR DELETE ON detalle_prestamo
FOR EACH ROW
EXECUTE FUNCTION actualizacion_estado()

CREATE OR REPLACE FUNCTION fn_actualizacion_estado()
RETURNS TRIGGER AS $$
DECLARE
    v_id_prestamo INT;
BEGIN

    IF TG_OP = 'DELETE' THEN
        v_id_prestamo := OLD.id_prestamo;
    ELSE
        v_id_prestamo := NEW.id_prestamo;
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM detalle_prestamo
        WHERE id_prestamo = v_id_prestamo
          AND fecha_devolucion IS NULL
    ) THEN

        UPDATE prestamo
        SET estado = 'FINALIZADO'
        WHERE id_prestamo = v_id_prestamo;

        INSERT INTO historial_prestamo(evento)
        VALUES ('PRESTAMO FINALIZADO');

    END IF;

    RETURN NULL;

END;
$$ LANGUAGE plpgsql;

-- 6) Preguntas teóricas

-- Responda brevemente y justifique:

-- a) ¿Qué diferencia existe entre una restricción CHECK y una ASSERTION? ¿Cuál de ellas permite controlar condiciones que involucran varias tablas?

-- check verifica una fila, assertion varias

-- b) ¿Qué sucede si se intenta eliminar un usuario que posee préstamos registrados? ¿Qué acciones referenciales podrían definirse para la FK de PRESTAMO hacia USUARIO? Justifique.

-- se podria hacer casacade, restrict, set null para q dependiendo cual se elija se haga una en cuanto se elimine.

-- c) ¿Qué diferencia existe entre UNIQUE y PRIMARY KEY? ¿Cómo se comportan frente a los valores NULL?

-- unique hace q dos valores no puedan ser iguales y permite null, primary key tiene la misma particularidad pero no permite null y ademas tiene el comportamiento de ser el identificador de la clave primaria de la tabla.

-- d) ¿Qué diferencia existe entre una vista común y una vista materializada? ¿Cuál elegiría para una consulta de estadísticas que se ejecuta constantemente y cuyos datos no necesitan estar actualizados en tiempo real?

-- e) Explique la diferencia entre un trigger BEFORE y AFTER. Mencione un ejemplo de uso adecuado para cada uno.

-- before antes de q ocurra la accion ya se insert, delete, update y after despues de q ocurra la accion

-- f) ¿Qué diferencia existe entre un trigger FOR EACH ROW y FOR EACH STATEMENT? Dé un ejemplo de cuándo utilizaría cada uno.

-- for each row analiza todas las filas, for STATEMENT una vez por sentencia sql








