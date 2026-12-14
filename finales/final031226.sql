-- 1) Restricciones declarativas

-- a) Un mismo libro no puede estar incluido en más de un préstamo activo simultáneamente.
-- Un préstamo está activo cuando fecha_devolucion IS NULL.

-- La restricción se expresa mediante una ASSERTION, porque involucra varias filas de DETALLE_PRESTAMO.

CREATE ASSERTION chk_fecha_dev
CHECK (
    NOT EXISTS (
        SELECT id_libro
        FROM detalle_prestamo
        WHERE fecha_devolucion IS NULL
        GROUP BY id_libro
        HAVING COUNT(*) > 1
    )
)

-- es una restricción de integridad general, porque compara múltiples filas de una tabla.

-- b) Si la fecha de devolución no es nula, debe consignarse el estado del ejemplar.

ALTER TABLE detalle_prestamo 
ADD CONSTRAINT chk_fecha_dev_nula
CHECK (
    fecha_devolucion IS NULL
    OR estado_ejemplar IS NOT NULL
)

-- Justificación: es una restricción CHECK, porque valida una condición sobre los atributos de una misma fila.

-- 2) Restricción no soportada por PostgreSQL
-- PostgreSQL no implementa CREATE ASSERTION. Por lo tanto, debemos controlar la restricción del punto 1.a mediante triggers.

-- Hay que controlar estos eventos:
-- - INSERT: cuando se agrega un libro a un préstamo.
-- - UPDATE: cuando se modifica id_libro, id_prestamo o fecha_devolucion.
-- - DELETE: cuando se elimina un detalle de préstamo.

CREATE TRIGGER trg_control_insert
BEFORE INSERT ON detalle_prestamo
FOR EACH ROW 
EXECUTE FUNCTION controlar_libro()

CREATE TRIGGER trg_mod_libro
BEFORE UPDATE ON detalle_prestamo
FOR EACH ROW 
EXECUTE FUNCTION controlar_libro()

CREATE TRIGGER trg_elim_detalle
BEFORE DELETE ON detalle_prestamo
FOR EACH ROW 
EXECUTE FUNCTION controlar_libro() 

-- 3) Cantidad de préstamos por usuario y ranking
-- Se utilizan exclusivamente funciones de ventana: COUNT() OVER y RANK() OVER.

CREATE OR REPLACE VIEW v_cant_prestamos AS

WITH cantidad AS (
    SELECT
        u.id_usuario,
        u.nombre,
        u.apellido,
        COUNT(p.id_prestamo) OVER (
            PARTITION BY u.id_usuario
        ) AS cant_prestamos
    FROM usuario u
    LEFT JOIN prestamo p
        ON p.usuario_id = u.id_usuario
),
ranking AS (
    SELECT DISTINCT
        id_usuario,
        nombre,
        apellido,
        cant_prestamos,
        RANK() OVER (
            ORDER BY cant_prestamos DESC
        ) AS ranking
    FROM cantidad
)
SELECT *
FROM ranking
ORDER BY ranking;

-- 4) Vistas
-- a) V1: Usuarios sin dirección registrada y con préstamos con libros pendientes de devolución.

CREATE OR REPLACE VIEW V1 AS
SELECT u.*
FROM usuario u
WHERE NOT EXISTS (
    SELECT 1
    FROM direccion_usuario d
    WHERE d.usuario_id = u.id_usuario
)
AND EXISTS (
    SELECT 1
    FROM prestamo p
    JOIN detalle_prestamo dp
        ON dp.id_prestamo = p.id_prestamo
    WHERE p.usuario_id = u.id_usuario
      AND dp.fecha_devolucion IS NULL
);

-- V2: Top 5 categorías cuyos libros fueron menos prestados.

CREATE OR REPLACE VIEW V2 AS 
SELECT c.*, COUNT(dp.id_libro) AS cantidad_prestamos
FROM categoria_libro c
LEFT JOIN libro l ON l.id_tipo_cat = c.id_tipo_cat
    AND l.id_categoria = c.id_categoria
LEFT JOIN detalle_prestamo dp
    ON dp.id_libro = l.id_libro
GROUP BY
    c.id_tipo_cat,
    c.id_categoria,
    c.nombre,
    c.descripcion
ORDER BY cantidad_prestamos ASC
LIMIT 5;

-- 4.b) ¿La vista propuesta es automáticamente actualizable?
-- No.

-- La vista vw_prestamos_completa contiene subconsultas en el SELECT:
-- - Una para obtener el nombre del usuario.
-- - Otra para calcular la cantidad de libros del préstamo.
-- Aunque la consulta parte de una única tabla (PRESTAMO), las subconsultas en la lista de selección impiden que PostgreSQL la considere automáticamente actualizable.

-- 5) Automatización del historial mediante triggers

-- Se necesita registrar cada devolución y, cuando corresponda, finalizar el préstamo.

CREATE OR REPLACE FUNCTION registrar_devolucion()
RETURNS TRIGGER AS $$
BEGIN

    -- Registrar la devolución del libro
    INSERT INTO historial_prestamo (
        prestamo_id,
        fecha,
        evento
    )
    VALUES (
        NEW.id_prestamo,
        NEW.fecha_devolucion,
        'DEVOLUCION LIBRO ' || NEW.id_libro
    );

    -- Comprobar si quedan libros pendientes
    IF NOT EXISTS (
        SELECT 1
        FROM detalle_prestamo
        WHERE id_prestamo = NEW.id_prestamo
          AND fecha_devolucion IS NULL
    ) THEN

        -- Finalizar el préstamo
        UPDATE prestamo
        SET estado = 'FINALIZADO'
        WHERE id_prestamo = NEW.id_prestamo
          AND estado IS DISTINCT FROM 'FINALIZADO';

        -- Registrar la finalización si cambió el estado
        IF FOUND THEN
            INSERT INTO historial_prestamo (
                prestamo_id,
                fecha,
                evento
            )
            VALUES (
                NEW.id_prestamo,
                NEW.fecha_devolucion,
                'PRESTAMO FINALIZADO'
            );
        END IF;

    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_registrar_devolucion
AFTER UPDATE OF fecha_devolucion
ON detalle_prestamo
FOR EACH ROW
WHEN (
    OLD.fecha_devolucion IS NULL
    AND NEW.fecha_devolucion IS NOT NULL
)
EXECUTE FUNCTION registrar_devolucion();