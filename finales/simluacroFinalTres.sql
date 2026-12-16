-- 1) Restricciones declarativas
-- Defina las siguientes restricciones utilizando el recurso declarativo más restrictivo posible. Incluya su implementación SQL y justifique.

-- a) Un usuario no puede tener más de 2 préstamos activos simultáneamente. Un préstamo se considera activo cuando su estado es 'ACTIVO'.

CREATE ASSERRION chk_prestamos_act_usuario
CHECK (
    NOT EXISTS (

        SELECT 1
        FROM usuario u
        WHERE (
            
            SELECT COUNT(*) 
            FROM prestamo p
            WHERE p.usuario_id = u.id_usuario
            AND p.estado = 'ACTIVO' 

        ) > 2

    )
)

-- b) La fecha de un préstamo no puede ser posterior a la fecha actual.

ALTER TABLE prestamo 
ADD CONSTRAINT chk_fecha_prestamo
CHECK ( fecha_prestamo < CURRENT_DATE )

-- 2) Triggers para restricciones no soportadas
-- Para cada restricción del ejercicio 1 que no pueda implementarse declarativamente en PostgreSQL:
-- - Justifique por qué no puede resolverse mediante restricciones declarativas.
-- - Identifique todos los eventos críticos que deben controlarse.
-- - Escriba las declaraciones de los triggers necesarios, sin implementar las funciones.

CREATE OR REPLACE TRIGGER trg_prestamo_nuevo
BEFORE INSERT ON prestamo
FOR EACH ROW 
EXECUTE FUNCTION ver_cant_prestamos()

-- 3) Funciones de ventana
-- Realice una consulta SQL utilizando exclusivamente funciones de ventana para obtener:
-- - La cantidad de libros que tiene cada categoría.
-- - El ranking de las categorías según la cantidad de libros, de mayor a menor.
-- - En caso de empate, las categorías deben compartir la misma posición.
-- - Mostrar el identificador de la categoría, su nombre, cantidad de libros y ranking.

CREATE OR REPLACE VIEW v1 AS 
SELECT *, RANK() OVER (ORDER BY cant_libros_categ DESC) AS ranking
FROM (
    SELECT c.id_categoria, 
           c.nombre, 
           COUNT(l.id_libro) OVER (PARTITION BY c.id_categoria) AS cant_libros_categ
    FROM categoria c
    JOIN libro l ON 
        l.id_tipo_cat = c.id_tipo_cat AND
        l.id_categoria = c.id_categoria
) AS categorias

-- 4) Vistas
-- a) Defina las siguientes vistas, de manera que sean automáticamente actualizables en PostgreSQL siempre que sea posible.

-- V1: Obtener los libros cuyo autor tenga nacionalidad argentina.

CREATE OR REPLACE VIEW v1 AS 
SELECT *
FROM libro l
JOIN autor a ON a.id_autor = l.id_autor
WHERE a.pais = 'argentina'

-- actualizable

CREATE OR REPLACE VIEW v1 AS 
SELECT *
FROM libro l 
WHERE (
    SELECT a.pais
    FROM autor a 
    WHERE a.id_autor = l.id_autor
) = 'argentina'

-- V2: Obtener los autores que tienen más de 3 libros registrados en la biblioteca, mostrando todos sus datos.

-- no actualizable

CREATE OR REPLACE VIEW v2 AS 
SELECT a.*
FROM autor a
JOIN libro l ON l.id_autor = a.id_autor
GROUP BY a.id_autor
HAVING COUNT(l.id_libro) > 3 

-- actualizable

CREATE OR REPLACE VIEW v2 AS 
SELECT a.*
FROM autor a 
WHERE (
    SELECT COUNT(*)
    FROM libro l
    WHERE l.id_autor = a.id_autor
) > 3

-- b) Analice si la siguiente vista es automáticamente actualizable. Justifique.

CREATE VIEW vw_libros_autores AS
SELECT
    l.id_libro,
    l.titulo,
    a.id_autor,
    a.nombre,
    a.pais,
    COUNT(d.id_libro) AS veces_prestado
FROM libro l
JOIN autor a
    ON l.autor_id = a.id_autor
LEFT JOIN detalle_prestamo d
    ON l.id_libro = d.id_libro
GROUP BY
    l.id_libro,
    l.titulo,
    a.id_autor,
    a.nombre,
    a.pais;

-- no es actualizable automaticamente ya que usa JOIN, GROUP BY y COUNT en el SELECT

-- 5) Automatización mediante triggers y funciones
-- Se desea automatizar el registro histórico de los préstamos.

-- a) Cada vez que se modifique el estado de un préstamo, registrar en HISTORIAL_PRESTAMO el evento 'CAMBIO DE ESTADO', indicando el préstamo y la fecha del cambio.

CREATE OR REPLACE TRIGGER trg_actua_estad_prestamo
AFTER UPDATE OF estado ON historial_prestamo
FOR EACH ROW 
EXECUTE FUNCTION act_estado_prest()

CREATE OR REPLACE FUNCTION act_estado_prest()
RETURNS TRIGGERS AS $$
BEGIN 

    INSERT INTO historial_prestamo(evento, fecha)
    VALUE('Cambio de estado', fecha_prestamo)

    RETURN NEW;

END;
$$ LANGUAGE plpgsql;

-- b) Cuando se agregue un libro a un préstamo, registrar el evento 'LIBRO AGREGADO' junto con el identificador del libro.

CREATE OR REPLACE TRIGGER trg_libro_prestamo
AFTER INSERT ON detalle_prestamo 
FOR EACH ROW 
EXECUTE FUNCTION reg_evento()

CREATE OR REPLACE FUNCTION reg_evento()
RETURNS TRIGGER AS $$
BEGIN 

    INSERT INTO historial_prestamo(evento)
    VALUE('LIBRO AGREGADO: ' || NEW.id_libro)

    RETURN NEW;

END;
$$ LANGUAGE plpgsql;

-- c) Cuando todos los libros de un préstamo hayan sido devueltos, actualizar automáticamente el estado del préstamo a 'FINALIZADO' y registrar el evento correspondiente en el historial.

CREATE OR REPLACE TRIGGER trg_act_estado_prest
AFTER DELETE OR UPDATE ON detalle_prestamo 
FOR EACH ROW 
EXECUTE FUNCTION act_estado_prest()

CREATE OR REPLACE FUNCTION act_estado_prest()
RETURN TRIGGER AS $$
DECLARE 

    v_id_prestamo INT;

BEGIN 

    IF TG_OP = 'DELETE' THEN
        v_id_prestamo = OLD.id_prestamo
    ELSE IF 
        v_id_prestamo = NEW.id_prestamo
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM detalle_prestamo 
        WHERE id_prestamo = v_id_prestamo 
        AND fecha_devolucion IS NULL
    ) THEN 

        UPDATE prestamo 
        SET estado = 'FINALIZADO'
        WHERE id_prestamo = v_id_prestamo

        INSERT INTO historial_prestamo(evento, fecha)
        VALUE('estado del prestamo' || v_id_prestamo || ' actualizado.', CURRENT_DATE)

    END IF;

    RETURN NULL;

END;
$$ LANGUAGE plpgsql;

