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
    END IF;

    RETURN NEW;

END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER trg_imp_cambio
BEFORE UPDATE OF cod_departamento ON materia
FOR EACH ROW
EXECUTE FUNCTION imp_cambio_cod()

-- Ejercicio 7 – DELETE y OLD

-- Cada vez que se elimine una materia, registrar en log_materia el código y el nombre de la materia eliminada.

-- Condiciones:
-- - AFTER DELETE.
-- - FOR EACH ROW.
-- - Utilizar OLD.

CREATE OR REPLACE FUNCTION elim_mat_reg_log()
RETURNS TRIGGER AS $$
BEGIN 

    INSERT INTO log_materia(mensaje)
    VALUES(
        'Codigo de la materia: ' || OLD.cod_materia ||
        'Nombre de la materia: ' || OLD.nombre
    );

    RETURN OLD;

END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER trg_elim_mat_reg_log
AFTER DELETE ON materia 
FOR EACH ROW
EXECUTE FUNCTION elim_mat_reg_log()

-- Ejercicio 8 – Validación de INSERT

-- No permitir insertar una materia cuyo año de plan sea anterior a 2000.

-- Condiciones:
-- - BEFORE INSERT.
-- - FOR EACH ROW.
-- - Utilizar RAISE EXCEPTION para cancelar la operación.

CREATE OR REPLACE FUNCTION no_ins_mat_ant()
RETURNS TRIGGER AS $$
BEGIN 

    IF NEW.anio_plan < 2000 THEN
        RAISE EXCEPTION 'la materia no puede ser anterior al 2000';
    END IF;

    RETURN NEW;

END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER trg_no_ins_mat
BEFORE INSERT ON materia 
FOR EACH ROW 
EXECUTE FUNCTION no_ins_mat_ant()

-- Ejercicio 9 – Comparación OLD y NEW

-- Registrar en log_materia solamente cuando los créditos de una materia realmente hayan cambiado.

-- Condiciones:
-- - AFTER UPDATE.
-- - FOR EACH ROW.
-- - Utilizar OLD y NEW.
-- - Si los créditos no cambiaron, no registrar nada.

CREATE OR REPLACE FUNCTION reg_log_cred()
RETURNS TRIGGER AS $$
BEGIN 

    IF OLD.creditos <> NEW.creditos THEN 

        INSERT INTO log_materia(mensaje)
        VALUES('Los creditos cambiaron');

    END IF;

    RETURN NEW;

END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER trg_reg_log_cred
AFTER UPDATE ON materia
FOR EACH ROW 
EXECUTE FUNCTION reg_log_cred();

-- Ejercicio 10 – UPDATE con condición

-- No permitir que se modifique el nombre de una materia si el nuevo nombre está vacío o contiene solamente espacios.

-- Condiciones:
-- - BEFORE UPDATE.
-- - FOR EACH ROW.
-- - Utilizar TRIM() y RAISE EXCEPTION.

CREATE OR REPLACE FUNCTION no_mod_nom_mat()
RETURNS TRIGGER AS $$
BEGIN 

    IF TRIM(NEW.nombre) = '' THEN
    RAISE EXCEPTION 'el nuevo nombre no puede estar vacio';
    END IF;

    RETURN NEW;

END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER trg_no_mod_nom_mat
BEFORE UPDATE OF nombre ON materia 
FOR EACH ROW
EXECUTE FUNCTION no_mod_nom_mat()

-- Ejercicio 11 – AFTER DELETE STATEMENT

-- Cada vez que se ejecute una sentencia DELETE sobre la tabla materia, registrar un único mensaje en log_materia, independientemente de cuántas materias se eliminen.

-- Condiciones:
-- - AFTER DELETE.
-- - FOR EACH STATEMENT.
-- - No utilizar OLD ni NEW.

CREATE OR REPLACE FUNCTION reg_msg_del()
RETURNS TRIGGER AS $$
BEGIN

    INSERT INTO log_materia(mensaje)
    VALUES('Operacion realizada');

    RETURN NULL;

END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER trg_reg_msg_del
AFTER DELETE ON materia 
FOR EACH STATEMENT
EXECUTE FUNCTION reg_msg_del()

-- Ejercicio 12 – Control de modificaciones

-- No permitir que los créditos de una materia aumenten más de 3 unidades respecto de su valor anterior.

-- Ejemplo:
-- - Anterior: 3 / Nuevo: 5 → permitido.
-- - Anterior: 3 / Nuevo: 6 → permitido.
-- - Anterior: 3 / Nuevo: 7 → rechazado.
-- Condiciones:
-- - BEFORE UPDATE.
-- - FOR EACH ROW.
-- - Utilizar OLD, NEW y RAISE EXCEPTION.

CREATE OR REPLACE FUNCTION no_perm_aum_mas_tres()
RETURNS TRIGGER AS $$
BEGIN 

    IF new.creditos > OLD.creditos + 3 THEN
    RAISE EXCEPTION 'el valor no puede aumentar mas de 3 unidades respecto a su valor anterior';
    END IF;

    RETURN NEW;

END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER trg_no_perm_mas
BEFORE UPDATE OF creditos ON materia
FOR EACH ROW
EXECUTE FUNCTION no_perm_aum_mas_tres()

-- Ejercicio 13 – Registro de operaciones

-- Registrar en log_materia un mensaje diferente dependiendo de la operación realizada:
-- - INSERT: 'Se insertó una materia'.
-- - UPDATE: 'Se modificó una materia'.
-- - DELETE: 'Se eliminó una materia'.
-- Condiciones:
-- - Una única función trigger.
-- - Utilizar TG_OP.
-- - FOR EACH ROW.

CREATE OR REPLACE FUNCTION reg_log_dep()
RETURNS TRIGGER AS $$
BEGIN 

    IF TG_OP = 'INSERT' THEN
        INSERT INTO log_materia(mensaje)
        VALUES('- INSERT: Se insertó una materia.');

    ELSIF TG_OP = 'UPDATE' THEN
        INSERT INTO log_materia(mensaje)
        VALUES('- UPDATE: Se modificó una materia.');

    ELSIF TG_OP = 'DELETE' THEN
        INSERT INTO log_materia(mensaje)
        VALUES('DELETE: Se eliminó una materia.');

    END IF;

    RETURN NULL;

END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER trg_reg_log_dep
AFTER INSERT OR UPDATE OR DELETE ON materia 
FOR EACH ROW
EXECUTE FUNCTION reg_log_dep()


-- Ejercicio 14 – Nivel examen

-- Cuando se modifique una materia, se debe registrar:
-- - Código de materia.
-- - Nombre anterior.
-- - Nombre nuevo.
-- - Créditos anteriores.
-- - Créditos nuevos.
-- Pero solamente si cambió el nombre o los créditos.

-- Condiciones:
-- - AFTER UPDATE.
-- - FOR EACH ROW.
-- - Utilizar OLD y NEW.
-- - Una sola función trigger.

CREATE OR REPLACE FUNCTION mod_materia()
RETURNS TRIGGER AS $$
BEGIN 

    IF NEW.nombre <> OLD.nombre OR NEW.creditos <> OLD.creditos THEN
        INSERT INTO log_materia(mensaje)
        VALUES('Codigo de materia: ' || NEW.cod_materia ||
               'Nombre anterior: ' || OLD.nombre || 
               'Nombre nuevo: ' || NEW.nombre ||
               'Creditos anteriores: ' || OLD.creditos ||
               'Creditos Nuevos: ' || NEW.creditos 
               );
    END IF;

    RETURN NULL;

END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER trg_mod_materia
AFTER UPDATE ON materia
FOR EACH ROW
EXECUTE FUNCTION mod_materia()
