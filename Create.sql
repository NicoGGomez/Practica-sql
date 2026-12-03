-- Ejercicio 1 – CREATE TABLE básico
-- Creá una tabla llamada alumno con los siguientes atributos:

-- Atributo	    Tipo	        Restricción
-- legajo	    INT	            Clave primaria
-- nombre	    VARCHAR(50)	    NOT NULL
-- apellido	    VARCHAR(50)	    NOT NULL
-- edad	        INT	            Mayor o igual a 18
-- email	    VARCHAR(100)	UNIQUE

CREATE TABLE alumno (
    legajo INT PRIMARY KEY,
    nombre VARCHAR(50) NOT NULL,
    apellido VARCHAR(50) NOT NULL,
    edad INT CHECK (edad >= 18),
    email VARCHAR(100) UNIQUE
)

-- Ejercicio 2 – CREATE TABLE con claves foráneas
-- Creá estas dos tablas:

-- DEPARTAMENTO
-- Atributo	        Tipo	        Restricción
-- cod_departamento	INT	            PRIMARY KEY
-- nombre	        VARCHAR(50)	    NOT NULL y UNIQUE

-- MATERIA
-- Atributo	        Tipo	        Restricción
-- cod_materia	    INT	            PRIMARY KEY
-- nombre	        VARCHAR(100)	NOT NULL
-- creditos	        INT	            CHECK (creditos >= 2)
-- cod_departamento	INT	            FOREIGN KEY

CREATE TABLE departamento (
    cod_departamento INT PRIMARY KEY,
    nombre VARCHAR(50) NOT NULL UNIQUE
)

CREATE TABLE materia (
    cod_materia INT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    creditos INT CHECK (creditos >= 2),
    cod_departamento INT REFERENCES departamento(cod_departamento)
)

-- Ejercicio 3 – CREATE con clave primaria compuesta
-- Creá una tabla llamada inscripcion con estos atributos:

-- Atributo	            Tipo	        Restricción
-- legajo	            INT	            PK compuesta
-- cod_materia	        INT	            PK compuesta
-- fecha_inscripcion	DATE	        NOT NULL
-- nota	                DECIMAL(4,2)	CHECK entre 0 y 10

CREATE TABLE inscripcion (
    legajo INT,
    cod_materia INT,
    fecha_inscripcion DATE NOT NULL,
    nota DECIMAL(4,2) CHECK (nota BETWEEN 0 AND 10),

    PRIMARY KEY (legajo, cod_materia)
    FOREIGN KEY (legajo) REFERENCES alumno(legajo),
    FOREIGN KEY (cod_materia) REFERENCES materia(cod_materia)
)

-- Ejercicio 4 – Restricciones combinadas
-- Creá una tabla empleado con:

-- Atributo	        Tipo	        Restricción
-- legajo	        INT	            PRIMARY KEY
-- nombre	        VARCHAR(60)	    NOT NULL
-- sueldo	        DECIMAL(10,2)	CHECK (sueldo > 0)
-- email	        VARCHAR(100)	UNIQUE
-- departamento	    VARCHAR(50)	    DEFAULT 'Sin asignar'
-- fecha_ingreso	DATE	        NOT NULL

CREATE TABLE empleado (
    legajo INT PRIMARY KEY,
    nombre VARCHAR(60) NOT NULL,
    sueldo DECIMAL(10,2) CHECK (sueldo > 0),
    email VARCHAR(100) UNIQUE,
    departamento VARCHAR(50) DEFAULT 'Sin asignar',
    fecha_ingreso DATE NOT NULL
);

-- Ejercicio 5 – CREATE con restricciones nombradas
-- Creá una tabla producto con:

-- Atributo	        Tipo	        Restricción
-- id_producto	    INT	            PRIMARY KEY
-- nombre	        VARCHAR(80)	    NOT NULL
-- precio	        DECIMAL(10,2)	CHECK (precio > 0)
-- stock	        INT	            CHECK (stock >= 0)
-- codigo	        VARCHAR(20)	    UNIQUE

-- Condición adicional: esta vez, poneles nombres explícitos a las restricciones usando CONSTRAINT.

CREATE TABLE producto (
    id_producto INT,
    nombre VARCHAR(80) NOT NULL,
    precio DECIMAL(10,2),
    stock INT,
    codigo VARCHAR(20),

    CONSTRAINT pk_prod PRIMARY KEY (id_producto),
    CONSTRAINT chk_precio_prod CHECK (precio > 0),
    CONSTRAINT chk_stock_prod CHECK (stock >= 0),
    CONSTRAINT uq_codigo_prod UNIQUE (codigo)
);

-- Ejercicio 6 – CREATE con FOREIGN KEY y ON DELETE
-- Creá las siguientes tablas:

-- CLIENTE
-- Atributo	        Tipo	    Restricción
-- id_cliente	    INT	        PRIMARY KEY
-- nombre	        VARCHAR(60)	NOT NULL

-- PEDIDO
-- Atributo	        Tipo	    Restricción
-- id_pedido	    INT	        PRIMARY KEY
-- fecha	        DATE	    NOT NULL
-- id_cliente	    INT	        FOREIGN KEY

CREATE TABLE cliente (
    id_cliente INT,
    nombre VARCHAR(60) NOT NULL,

    CONSTRAINT pk_cliente PRIMARY KEY (id_cliente)
)

CREATE TABLE pedido (
    id_pedido INT,
    fecha DATE NOT NULL,
    id_cliente INT,

    CONSTRAINT pk_pedido PRIMARY KEY (id_pedido),
    CONSTRAINT fk_cliente 
    FOREIGN KEY (id_cliente)
    REFERENCES cliente (id_cliente)
    ON DELETE CASCADE
)

-- Ejercicio 7 – CREATE con ON DELETE y ON UPDATE
-- Creá dos tablas:

-- CATEGORIA
-- - id_categoria INT → PRIMARY KEY
-- - nombre VARCHAR(50) → NOT NULL

-- PRODUCTO
-- - id_producto INT → PRIMARY KEY
-- - nombre VARCHAR(80) → NOT NULL
-- - id_categoria INT → FOREIGN KEY

-- Condiciones:
-- - Si se elimina una categoría, los productos deben quedar con id_categoria = NULL.
-- - Si cambia el identificador de una categoría, el cambio debe propagarse automáticamente a los productos.

CREATE TABLE categoria (
    id_categoria INT,
    nombre VARCHAR(50) NOT NULL,

    CONSTRAINT pk_categoria PRIMARY KEY (id_categoria)
);

CREATE TABLE producto (
    id_producto INT,
    nombre VARCHAR(80) NOT NULL,
    id_categoria INT,

    CONSTRAINT pk_producto PRIMARY KEY (id_producto),
    CONSTRAINT fk_categoria
    FOREIGN KEY (id_Categoria)
    REFERENCES categoria (id_categoria)
    ON DELETE SET NULL
    ON UPDATE CASCADE
);

-- Ejercicio 8 – CREATE con FK compuesta
-- Creá estas tablas:

-- CURSO
-- - cod_curso INT
-- - anio INT
-- - Clave primaria compuesta por ambos atributos.

-- ALUMNO_CURSO
-- - legajo INT
-- - cod_curso INT
-- - anio INT
-- - fecha_inscripcion DATE NOT NULL

-- Condiciones:
-- - legajo referencia a alumno(legajo).
-- - (cod_curso, anio) referencia a la clave primaria compuesta de curso.
-- - La clave primaria de alumno_curso debe ser (legajo, cod_curso, anio).

CREATE TABLE curso (
    cod_curso INT,
    anio INT,

    CONSTRAINT pk_curso PRIMARY KEY (cod_curso, anio)
)

CREATE TABLE alumno_curso (
    legajo INT,
    cod_curso INT,
    anio INT,
    fecha_inscripcion DATE NOT NULL,

    CONSTRAINT pk_alumno_curso PRIMARY KEY (legajo, cod_curso, anio),
    CONSTRAINT fk_curso 
        FOREIGN KEY (cod_curso, anio)
        REFERENCES curso (cod_curso, anio),
    CONSTRAINT fk_alumno
        FOREIGN KEY (legajo)
        REFERENCES alumno(legajo),
)

-- Ejercicio 9 – CREATE con restricciones y ALTER TABLE
-- Creá una tabla factura con:

-- Atributo	        Tipo	        Restricción
-- id_factura	    INT	            PRIMARY KEY
-- numero	        INT	            NOT NULL y UNIQUE
-- monto	        DECIMAL(10,2)	CHECK (monto > 0)
-- fecha	        DATE	        NOT NULL

-- Después, mediante ALTER TABLE, agregá una columna:
-- - estado VARCHAR(20)
-- - Con DEFAULT 'Pendiente'.

CREATE TABLE factura (
    id_factura INT,
    numero INT NOT NULL,
    monto DECIMAL(10,2),
    fecha DATE NOT NULL,

    CONSTRAINT pk_factura PRIMARY KEY (id_factura),
    CONSTRAINT uk_numero UNIQUE (numero),
    CONSTRAINT chk_monto CHECK (monto > 0)
)

ALTER TABLE factura
ADD COLUMN estado VARCHAR(20) DEFAULT 'Pendiente';

-- Ejercicio 10 – Nivel examen
-- Creá una tabla venta con:

-- Atributo	        Tipo	        Restricción
-- id_venta	        SERIAL	        PRIMARY KEY
-- fecha	        DATE	        NOT NULL
-- total	        DECIMAL(10,2)	CHECK (total > 0)
-- id_cliente	    INT	            FK a cliente

-- Condiciones adicionales:
-- 1. La FK debe tener el nombre fk_venta_cliente.
-- 2. Si se elimina un cliente, las ventas deben impedir su eliminación (ON DELETE RESTRICT).
-- 3. El total debe tener un valor predeterminado de 0.
-- 4. El nombre de todas las restricciones debe ser explícito.

CREATE TABLE venta (
    id_venta SERIAL,
    fecha DATE NOT NULL,
    total DECIMAL(10,2) DEFAULT 0,
    id_cliente INT,

    CONSTRAINT pk_venta PRIMARY KEY (id_venta),
    CONSTRAINT chk_total CHECK (total >= 0),
    CONSTRAINT fk_venta_cliente
    FOREIGN KEY (id_cliente)
    REFERENCES cliente (id_cliente)
    ON DELETE RESTRICT
)

-- Ejercicio 11 – Nivel examen: ALTER TABLE
-- Tenemos una tabla existente:

CREATE TABLE empleado (
    legajo INT PRIMARY KEY,
    nombre VARCHAR(50),
    sueldo DECIMAL(10,2)
);

-- Resolvé estas modificaciones mediante ALTER TABLE:
-- 1. Agregar una columna email VARCHAR(100).
-- 2. Establecer nombre como NOT NULL.
-- 3. Agregar una restricción CHECK para que el sueldo sea mayor a cero, llamada chk_sueldo.
-- 4. Renombrar la columna email a correo.
-- 5. Eliminar la columna sueldo.

ALTER TABLE empleado
ADD COLUMN email VARCHAR(100);

ALTER TABLE empleado 
ALTER COLUMN nombre SET NOT NULL;

ALTER TABLE empleado
ADD CONSTRAINT chk_sueldo
CHECK (sueldo > 0);

ALTER TABLE empleado
RENAME COLUMN email TO correo;

ALTER TABLE empleado
DROP COLUMN sueldo

-- Ejercicio 12 – ALTER TABLE
-- Tenemos esta tabla:

CREATE TABLE producto (
    id INT PRIMARY KEY,
    nombre VARCHAR(50),
    precio DECIMAL(10,2),
    stock INT
);

-- Realizá las siguientes modificaciones:
-- 1. Cambiar el tipo de nombre a VARCHAR(100).
-- 2. Establecer precio como NOT NULL.
-- 3. Eliminar la restricción NOT NULL de precio.
-- 4. Agregar una restricción UNIQUE llamada uq_nombre sobre nombre.
-- 5. Eliminar la restricción uq_nombre.

ALTER TABLE producto
ALTER COLUMN nombre TYPE VARCHAR(100);

ALTER TABLE producto 
ALTER COLUMN precio SET NOT NULL;

ALTER TABLE producto
ALTER COLUMN precio DROP NOT NULL;

ALTER TABLE producto
ADD CONSTRAINT uq_nombre UNIQUE (nombre);

ALTER TABLE producto
DROP CONSTRAINT uq_nombre;