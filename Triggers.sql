-- Ejercicio 1 – Básico
-- Fácil

-- Cada vez que se inserte una materia, se debe registrar en log_materia el mensaje 'Nueva materia insertada'.

-- Condiciones:
-- - Utilizar una función trigger.
-- - Ejecutarse después del INSERT.
-- - Ejecutarse por cada fila.

CREATE OR REPLACE FUNCTION msg_registro_mat()
RETURNS TRIGGER AS $$
BEGIN

    INSERT INTO log_materia(mensaje)
    VALUES ('Nueva materia insertada');

    RETURN NEW;

END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER insertar_msg
AFTER INSERT ON materia 
FOR EACH ROW 
EXECUTE FUNCTION msg_registro_mat()

-- - Ejercicio 2 – NEW
--   Intermedio
  
--   Cada vez que se modifiquen los créditos de una materia, registrar el código de materia y los créditos nuevos.
-- Condiciones:
-- - BEFORE UPDATE.
-- - FOR EACH ROW.
-- - Utilizar NEW.

CREATE OR REPLACE FUNCTION mod_cred()
RETURNS TRIGGER AS $$
BEGIN

    INSERT INTO log_materia(mensaje)
    VALUES (
        'Materia: ' || NEW.cod_materia ||
        ' - Créditos nuevos: ' || NEW.creditos
    );

    RETURN NEW;

END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER trg_mod_cred
BEFORE UPDATE OF creditos ON materia
FOR EACH ROW
EXECUTE FUNCTION mod_cred();

-- Ejercicio 3 – OLD y NEW
-- Intermedio

-- Cuando se modifique el nombre de una materia, registrar el nombre anterior y el nuevo.

CREATE OR REPLACE FUNCTION mod_nom_reg()
RETURNS TRIGGER AS $$

BEGIN

    INSERT INTO log_materia(mensaje)
    VALUES (
        'Nombre anterior: ' || OLD.nombre ||
        ' - Nombre nuevo: ' || NEW.nombre
    );

    RETURN NEW;

END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER trg_mod_nom_reg
BEFORE UPDATE OF nombre ON materia
FOR EACH ROW 
EXECUTE FUNCTION mod_nom_reg()

-- Ejercicio 4 – Validación
-- Difícil

-- No permitir que se modifique una materia si los créditos nuevos son menores a 2. En ese caso, cancelar la operación.

CREATE OR REPLACE FUNCTION no_perm_mat()
RETURNS TRIGGER AS $$

BEGIN

    IF NEW.creditos < 2 THEN
        RAISE EXCEPTION 'Los creditos deben ser mayores o iguales a 2';
    END IF;

    RETURN NEW;

END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER trg_no_perm_mat
BEFORE UPDATE OF creditos ON materia 
FOR EACH ROW 
EXECUTE FUNCTION no_perm_mat()


-- Ejercicio 5 – Statement vs Row
-- Nivel examen

-- Una sentencia UPDATE que modifique 10 materias debe generar un único registro en log_materia, independientemente de cuántas filas se modifiquen.

CREATE OR REPLACE FUNCTION unico_reg()
RETURNS TRIGGER AS $$
BEGIN

    INSERT INTO log_materia(mensaje)
    VALUES (
        'registros modificados satisfactoriamente'
    );

    RETURN NULL;

END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER trg_unico_reg
AFTER UPDATE ON materia
FOR EACH STATEMENT
EXECUTE FUNCTION unico_reg()

-- Mini desafío – Nivel examen

-- Se requiere impedir que una materia cambie su código de departamento.

-- Condiciones:
-- - Ejecutarse antes de un UPDATE.
-- - Por cada fila.
-- - Si cod_departamento cambia, cancelar la operación.
-- - Si no cambia, permitir la modificación.

CREATE OR REPLACE FUNCTION imp_cambio_cod()
RETURNS TRIGGER AS $$
BEGIN 

    IF NEW.cod_departamento <> OLD.cod_departamento THEN
        RAISE EXCEPTION 'La materia no puede cambiar su codigo de departamento';
    END;

    RETURN NEW;

END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER trg_imp_cambio
BEFORE UPDATE OF cod_departamento ON materia
FOR EACH ROW
EXECUTE FUNCTION imp_cambio_cod()
