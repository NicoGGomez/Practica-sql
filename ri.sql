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