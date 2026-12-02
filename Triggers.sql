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

CREATE OR REPLACE FUNCTION mod_cred
RETURNS TRIGGER AS $$
BEGIN 

    

-- Ejercicio 3 – OLD y NEW
-- Intermedio

-- Cuando se modifique el nombre de una materia, registrar el nombre anterior y el nuevo.




-- Ejercicio 4 – Validación
-- Difícil

-- No permitir que se modifique una materia si los créditos nuevos son menores a 2. En ese caso, cancelar la operación.




-- Ejercicio 5 – Statement vs Row
-- Nivel examen

-- Una sentencia UPDATE que modifique 10 materias debe generar un único registro en log_materia, independientemente de cuántas filas se modifiquen.