-- tenemos la tabla:

-- Atributo	        Tipo	        Restricción
-- id_producto	    INT	            PRIMARY KEY
-- nombre	        VARCHAR(80)	    NOT NULL
-- precio	        DECIMAL(10,2)	CHECK (precio > 0)
-- stock	        INT	            CHECK (stock >= 0)
-- codigo	        VARCHAR(20)	    UNIQUE

-- Generara las restricciones de integridad

CREATE TABLE producto (
    id_producto INT,
    nombre VARCHAR(80),
    precio DECIMAL(10,2),
    stock INT,
    codigo VARCHAR(20)
)

ALTER TABLE producto
ADD CONSTRAINT pk_prod
PRIMARY KEY (id_producto)

ALTER TABLE producto
ALTER COLUMN nombre SET NOT NULL

ALTER TABLE producto
ADD CONSTRAINT chk_precio_prod
CHECK ( precio > 0 )

ALTER TABLE producto
ADD CONSTRAINT chk_stock_prod
CHECK ( stock >= 0 )

ALTER TABLE producto
ADD CONSTRAINT uq_codigo_prod
UNIQUE (codigo)

-- Ejercicio 1 – Básico

-- Tabla: alumno

-- Atributo	Tipo	        Restricción
-- legajo	INT	            PRIMARY KEY
-- nombre	VARCHAR(50)	    NOT NULL
-- apellido	VARCHAR(50)	    NOT NULL
-- edad	    INT	            CHECK (edad >= 18)
-- email	VARCHAR(100)	UNIQUE

-- Consigna: generar todas las restricciones de integridad.

ALTER TABLE alumno 
ADD CONSTRAINT pk_alumno
PRIMARY KEY (legajo);

ALTER TABLE alumno
ALTER COLUMN nombre SET NOT NULL;

ALTER TABLE alumno 
ALTER COLUMN apellido SET NOT NULL;

ALTER TABLE alumno 
ADD CONSTRAINT chk_edad
CHECK (edad >= 18);

ALTER TABLE alumno
ADD CONSTRAINT uq_email
UNIQUE (email)

-- Ejercicio 2 – Restricciones nombradas

-- Tabla: materia

-- Atributo	    Tipo	    Restricción
-- cod_materia	INT	        PRIMARY KEY
-- nombre	    VARCHAR(80)	NOT NULL
-- creditos	    INT	        CHECK (creditos BETWEEN 1 AND 12)
-- codigo	    VARCHAR(20)	UNIQUE

-- Consigna: todas las restricciones deben tener nombres explícitos.

ALTER TABLE materia 
ADD CONSTRAINT pk_materia 
PRIMARY KEY (cod_materia);

ALTER TABLE materia 
ALTER COLUMN nombre SET NOT NULL;

ALTER TABLE materia 
ADD CONSTRAINT chk_creditos_materia
CHECK (creditos BETWEEN 1 AND 12);

ALTER TABLE materia 
ADD CONSTRAINT uq_codigo_materia
UNIQUE (codigo);

-- Ejercicio 3 – Clave foránea

-- Tablas:

-- DEPARTAMENTO
-- Atributo	        Tipo	        Restricción
-- cod_departamento	INT	            PRIMARY KEY
-- nombre	        VARCHAR(50)	    NOT NULL y UNIQUE

-- EMPLEADO
-- Atributo	        Tipo	        Restricción
-- legajo	        INT	            PRIMARY KEY
-- nombre	        VARCHAR(60)	    NOT NULL
-- sueldo	        DECIMAL(10,2)	CHECK (sueldo > 0)
-- cod_departamento	INT	            FK a departamento

-- Consigna: generar las restricciones de ambas tablas.

ALTER TABLE departamento
ADD CONSTRAINT pk_departamento
PRIMARY KEY (cod_departamento);

ALTER TABLE departamento
ADD CONSTRAINT uq_nombre_departamento
UNIQUE (nombre);

ALTER TABLE departamento
ALTER COLUMN nombre SET NOT NULL;

ALTER TABLE empleado
ADD CONSTRAINT pk_empleado
PRIMARY KEY (legajo);

ALTER TABLE empleado 
ALTER COLUMN nombre SET NOT NULL;

ALTER TABLE empleado 
ADD CONSTRAINT chk_sueldo_empleado
CHECK (sueldo > 0);

ALTER TABLE empleado
ADD CONSTRAINT fk_departamento
FOREIGN KEY (cod_departamento)
REFERENCES departamento (cod_departamento);

-- Ejercicio 4 – Clave primaria compuesta

-- Tabla: inscripcion

-- Atributo	        Tipo	        Restricción
-- legajo	        INT	            PK compuesta
-- cod_materia	    INT	            PK compuesta
-- fecha	        DATE	        NOT NULL
-- nota	            DECIMAL(4,2)	CHECK (nota BETWEEN 0 AND 10)

-- Consigna: la clave primaria debe estar formada por legajo y cod_materia.

ALTER TABLE inscripcion 
ADD CONSTRAINT pk_inscripcion
PRIMARY KEY (legajo, cod_materia);

ALTER TABLE inscripcion
ALTER COLUMN fecha SET NOT NULL;

ALTER TABLE inscripcion
ADD CONSTRAINT chk_nota_inscripcion
CHECK (nota BETWEEN 0 AND 10);

-- Ejercicio 5 – Restricciones con valores predeterminados

-- Tabla: producto

-- Atributo	        Tipo	        Restricción
-- id_producto	    INT	            PRIMARY KEY
-- nombre	        VARCHAR(80)	    NOT NULL
-- precio	        DECIMAL(10,2)	CHECK (precio > 0)
-- stock	        INT	            DEFAULT 0 y CHECK (stock >= 0)
-- estado	        VARCHAR(20)	    DEFAULT 'Activo'
-- codigo	        VARCHAR(30)	    UNIQUE

-- Consigna: generar todas las restricciones de integridad.

ALTER TABLE producto 
ADD CONSTRAINT pk_producto
PRIMARY KEY (id_producto);

ALTER TABLE producto
ALTER COLUMN nombre SET NOT NULL;

ALTER TABLE producto
ADD CONSTRAINT chk_precio_producto
CHECK (precio > 0);

ALTER TABLE producto
ALTER COLUMN stock SET DEFAULT 0;

ALTER TABLE producto
ADD CONSTRAINT chk_stock_producto
CHECK (stock >= 0);

ALTER TABLE producto
ALTER COLUMN estado SET DEFAULT 'Activo';

ALTER TABLE producto
ADD CONSTRAINT uq_codigo_producto
UNIQUE (codigo)

-- Ejercicio 6 – ON DELETE y ON UPDATE
-- Tablas:

-- CLIENTE
-- Atributo	Tipo	Restricción
-- id_cliente	INT	PRIMARY KEY
-- nombre	VARCHAR(60)	NOT NULL

-- PEDIDO
-- Atributo	Tipo	Restricción
-- id_pedido	INT	PRIMARY KEY
-- fecha	DATE	NOT NULL
-- total	DECIMAL(10,2)	CHECK (total >= 0)
-- id_cliente	INT	FK a cliente

-- Consigna:
-- - Si se elimina un cliente, eliminar sus pedidos (ON DELETE CASCADE).
-- - Si cambia el identificador del cliente, actualizar los pedidos (ON UPDATE CASCADE).



-- Ejercicio 7 – Restricciones combinadas
-- Tabla: venta
-- Atributo	Tipo	Restricción
-- id_venta	SERIAL	PRIMARY KEY
-- numero	INT	NOT NULL y UNIQUE
-- monto	DECIMAL(10,2)	CHECK (monto > 0)
-- descuento	DECIMAL(10,2)	CHECK (descuento BETWEEN 0 AND 100)
-- fecha	DATE	NOT NULL
-- estado	VARCHAR(20)	DEFAULT 'Pendiente'

-- Consigna: generar todas las restricciones con nombres explícitos.





-- Ejercicio 8 – Nivel examen

-- Tablas:

-- CURSO

-- Atributo	    Tipo	    Restricción
-- cod_curso	INT	        PK compuesta
-- anio	        INT	        PK compuesta
-- nombre	    VARCHAR(80)	NOT NULL

-- ALUMNO_CURSO

-- Atributo	            Tipo	    Restricción
-- legajo	            INT	        FK a alumno
-- cod_curso	        INT	        FK compuesta
-- anio	                INT	        FK compuesta
-- fecha_inscripcion	DATE	    NOT NULL
-- estado	            VARCHAR(20)	DEFAULT 'Activo'

-- Consignas:
-- 1. La PK de curso es (cod_curso, anio).
-- 2. La PK de alumno_curso es (legajo, cod_curso, anio).
-- 3. legajo referencia a alumno(legajo).
-- 4. (cod_curso, anio) referencia a la PK de curso.
-- 5. El estado solo puede ser 'Activo', 'Baja' o 'Finalizado' mediante CHECK.

ALTER TABLE curso 
ADD CONSTRAINT pk_curso 
PRIMARY KEY (cod_curso, anio);

ALTER TABLE curso
ALTER COLUMN nombre SET NOT NULL;

ALTER TABLE alumno_curso
ADD CONSTRAINT pk_alumno_curso
PRIMARY KEY (legajo, cod_curso, anio);

ALTER TABLE alumno_curso
ADD CONSTRAINT fk_alumno
FOREIGN KEY (legajo)
REFERENCES alumno (legajo)

ALTER TABLE alumno_curso 
ADD CONSTRAINT fk_curso
FOREIGN KEY (cod_curso, anio)
REFERENCES curso (cod_curso, anio);

ALTER TABLE alumno_curso 
ALTER COLUMN estado SET DEFAULT 'Activo'

ALTER TABLE alumno_curso
ADD CONSTRAINT chk_estado_alumno_curso
CHECK (
    estado = 'Activo' OR estado = 'Baja' OR estado = 'Finalizado'
)


