-- Ejercicio 1. Cantidad de inscripciones

-- Cada alumno puede estar inscripto como máximo en 3 materias diferentes simultáneamente.

CREATE ASSERTION chk_inscr_max
CHECK (
    NOT EXISTS (
        SELECT 1 
        FROM alumno a 
        WHERE (
            SELECT COUNT(DISTINCT i.cod_materia)
            FROM inscrcipion i
            WHERE i.legajo = a.legajo
            AND i.estado = 'A'
        ) > 3
    )
)

-- Ejercicio 2. Cupo de comisiones

-- La cantidad de alumnos inscriptos en una comisión no puede superar el cupo establecido para dicha comisión.

CREATE ASSERTION chk_cant_inscr
CHECK (
    NOT EXISTS (
        SELECT c.cupo, COUNT(i.legajo) as inscripciones 
        FROM comision c
        JOIN inscripcion i 
            ON i.cod_departamento = c.cod_departamento
            AND i.cod_materia = c.cod_materia
            AND i.nro_comision = c.nro_comision
        GROUP BY c.cod_departamento,
                 c.cod_materia,
                 c.nro_comision,
                 c.cupo
        HAVING COUNT(i.legajo) > c.cupo
    )
)

-- Ejercicio 3. Inscripciones por materia

-- Un alumno no puede estar inscripto simultáneamente en más de una comisión de la misma materia.

CREATE ASSERTION chk_insc_simul
CHECK (
    NOT EXISTS (
        SELECT 1
        FROM inscripcion i
        WHERE i.estado = 'A'
        GROUP BY i.legajo, i.cod_materia
        HAVING COUNT(*) > 1
     )
)

-- Ejercicio 4. Fecha de inscripción

-- La fecha de inscripción de un alumno no puede ser anterior a su fecha de ingreso a la universidad.

CREATE ASSERTION chk_inscr_ingr
CHECK (
    NOT EXISTS (
        SELECT 1
        FROM alumno a
        JOIN inscripcion i ON i.legajo = a.legajo 
        WHERE a.fecha_ingreso > i.fecha_inscripcion
    )
)

-- Ejercicio 5. Departamentos

-- Los departamentos de tipo Investigación no pueden ofrecer materias cuyo año de plan sea anterior a 2015 y cuyas comisiones se encuentren abiertas.

CREATE ASSERTION chk_dep_tip_inv
CHECK (
    NOT EXISTS (
        SELECT 1
        FROM departamento d
        JOIN materia m ON m.cod_departamento = d.cod_departamento
        JOIN comision c ON c.cod_departamento = m.cod_departamento
                        AND c.cod_materia = m.cod_materia
        WHERE d.tipo_departamento = 'Investigacion'
        AND m.anio_plan < 2015
        AND c.estado = 'A'
    )
)

-- Ejercicio 6. Alumnos y materias

-- Todo alumno que tenga una inscripción activa debe estar inscripto en una comisión perteneciente a un departamento de tipo Académico.

CREATE ASSERTION chk_inscr_dep
CHECK (
    NOT EXISTS (
        SELECT 1
        FROM alumno a 
        JOIN inscripcion i ON i.legajo = a.legajo
        JOIN comision c ON c.cod_departamento = i.cod_departamento
                        AND c.cod_materia = i.cod_materia 
                        AND c.nro_comision = i.nro_comision
        JOIN materia m ON m.cod_departamento = c.cod_departamento
                        AND m.cod_materia = c.cod_materia
        JOIN departamento d ON d.cod_departamento = m.cod_departamento
        WHERE i.estado <> 'A'
        AND d.tipo_departamento = 'academico'
    )
)