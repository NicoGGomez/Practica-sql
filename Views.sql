-- Vistas – Ejercicio 1 de 3
-- Tenemos las siguientes tablas:

-- ALUMNO
-- legajo	nombre	apellido	edad
-- INT	VARCHAR(50)	VARCHAR(50)	INT

-- INSCRIPCION
-- legajo	cod_materia	nota
-- INT	INT	DECIMAL(4,2)

-- Consigna
-- Crear una vista llamada vista_alumnos que muestre:
-- - Legajo.
-- - Nombre.
-- - Apellido.
-- - Edad.

-- Condición: mostrar solamente los alumnos mayores de 18 años.

CREATE OR REPLACE VIEW vista_alumnos AS
SELECT a.legajo, a.nombre, a.apellido, a.edad
FROM alumno a
WHERE a.edad > 18;

-- Vistas – Ejercicio 2 de 3
-- Tenemos las tablas:

-- ALUMNO
-- legajo, nombre, apellido

-- INSCRIPCION
-- legajo, cod_materia, nota

-- Consigna
-- Crear una vista llamada vista_promedios_alumnos que muestre:
-- - Legajo del alumno.
-- - Nombre del alumno.
-- - Promedio de sus notas.

-- Condiciones:
-- 1. Utilizar JOIN entre alumno e inscripcion.
-- 2. Agrupar por legajo y nombre.
-- 3. Mostrar solamente alumnos cuyo promedio sea mayor o igual a 7.

CREATE OR REPLACE VIEW vista_promedios_alumnos AS 
SELECT a.legajo, a.nombre, AVG(i.nota) AS promedio
FROM alumno a
JOIN inscripcion i ON i.legajo = a.legajo
GROUP BY a.legajo, a.nombre
HAVING AVG(i.nota) >= 7

-- Vistas – Ejercicio 3 de 3

-- Tenemos las tablas:

-- PRODUCTO
-- - id_producto
-- - nombre
-- - precio
-- - id_categoria

-- CATEGORIA
-- - id_categoria
-- - nombre

-- VENTA_PRODUCTO
-- - id_producto
-- - cantidad

-- Consigna
-- Crear una vista llamada vista_ventas_productos que muestre:
-- 1. ID del producto.
-- 2. Nombre del producto.
-- 3. Nombre de la categoría.
-- 4. Precio del producto.
-- 5. Cantidad total vendida de cada producto.

-- Condiciones:
-- - Utilizar los JOIN necesarios.
-- - Utilizar SUM() para calcular las cantidades.
-- - Agrupar correctamente.
-- - Mostrar solamente productos que hayan vendido más de 10 unidades.
-- - con check option

CREATE OR REPLACE VIEW vista_ventas_productos AS
SELECT p.id_producto, p.nombre, c.nombre, p.precio, SUM(v.cantidad)
FROM producto p
JOIN categoria c ON c.id_categoria = p.id_categoria
JOIN venta_producto v ON v.id_producto = p.id_producto
GROUP BY p.id_producto, p.nombre, c.nombre, p.precio
HAVING SUM(v.cantidad) > 10
WITH CHECK OPTION;

-- Funciones ventana – Ejercicio 1
-- Tenemos esta tabla:

-- VENTAS

-- id_venta	vendedor	monto
-- 1	    Juan	    100
-- 2	    Ana	        200
-- 3	    Juan	    300
-- 4	    Ana	        150
-- 5	    Pedro	    400

-- Consigna: mostrar todas las ventas y agregar una columna llamada promedio_general que muestre el promedio de todas las ventas, sin agrupar ni perder registros.

CREATE OR REPLACE VIEW vista_mostrar_ventas AS
SELECT vendedor, monto, AVG(monto) OVER() AS promedio_general
FROM venta

-- Ejercicio 2 – PARTITION BY
-- Ahora queremos mostrar todas las ventas, pero agregar una columna promedio_vendedor que muestre el promedio de ventas de cada vendedor.

-- Consigna: utilizá AVG() y OVER() para calcular el promedio por vendedor, sin perder registros.

CREATE OR REPLACE VIEW vista_promedio_vendedores AS 
SELECT vendedor, monto, AVG(monto) OVER(PARTITION BY vendedor) AS promedio_vendedor
FROM venta

-- Ejercicio 3 – ROW_NUMBER()
-- Ahora tenemos que numerar las ventas de cada vendedor, ordenadas de mayor a menor monto.

-- Queremos mostrar:
-- - id_venta
-- - vendedor
-- - monto
-- - numero_venta
-- Consigna: utilizá ROW_NUMBER() con OVER() y PARTITION BY para que cada vendedor tenga su propia numeración, comenzando desde 1.

CREATE OR REPLACE VIEW vista_ventas_vendedores AS
SELECT id_venta, vendedor, monto, ROW_NUMBER() OVER(PARTITION BY vendedor ORDER BY monto DESC) AS numero_venta
FROM venta

-- 6 ejercicios, de menor a mayor dificultad.

-- VENTAS(
--     id_venta INT,
--     vendedor VARCHAR(50),
--     categoria VARCHAR(50),
--     monto DECIMAL(10,2),
--     cantidad INT
-- );

-- Ejercicio 1 – COUNT() OVER()
-- Mostrar todas las ventas y agregar una columna total_ventas que indique cuántas ventas existen en total.

-- Condiciones:
-- - Utilizar COUNT().
-- - Utilizar OVER().
-- - No perder registros.

CREATE OR REPLACE VIEW vista_ventas AS 
SELECT vendedor, categoria, monto, cantidad, COUNT(*) OVER() AS total_ventas
FROM ventas

-- Ejercicio 2 – COUNT() PARTITION BY
-- Mostrar todas las ventas y agregar ventas_por_vendedor, indicando cuántas ventas realizó cada vendedor.

-- Condiciones:
-- - Utilizar COUNT().
-- - Agrupar las particiones por vendedor.
-- - Mantener todas las filas.

CREATE OR REPLACE VIEW vista_ventas_vendedor AS 
SELECT vendedor, categoria, monto, cantidad, COUNT(*) OVER(PARTITION BY vendedor) AS ventas_por_vendedor
FROM ventas

-- Ejercicio 3 – AVG() PARTITION BY
-- Mostrar todas las ventas y agregar promedio_categoria, indicando el promedio de los montos vendidos por cada categoría.

-- Condiciones:
-- - Utilizar AVG().
-- - PARTITION BY categoria.

CREATE OR REPLACE VIEW vista_ventas_promedio AS
SELECT vendedor, categoria, monto, cantidad, AVG(monto) OVER(PARTITION BY categoria) AS promedio_categoria
FROM ventas

-- Ejercicio 4 – SUM() OVER()
-- Mostrar todas las ventas y agregar total_recaudado, indicando la suma de todos los montos de venta.

-- Condiciones:
-- - Utilizar SUM().
-- - No utilizar PARTITION BY.

CREATE OR REPLACE VIEW vista_ventas_total_recau AS
SELECT vendedor, categoria, monto, cantidad, SUM(monto) OVER() AS total_recaudado
FROM ventas

-- Ejercicio 5 – SUM() PARTITION BY
-- Mostrar todas las ventas y agregar recaudacion_vendedor, indicando cuánto dinero recaudó cada vendedor en total.
-- Condiciones:
-- - Utilizar SUM().
-- - PARTITION BY vendedor.

CREATE OR REPLACE VIEW vista_venta_recaud_vend AS
SELECT vendedor, categoria, monto, cantidad, SUM(monto) OVER(PARTITION BY vendedor) AS recaudacion_vendedor 
FROM ventas

-- Ejercicio 6 – Nivel examen
-- Mostrar todas las ventas con estas columnas adicionales:
-- - total_ventas_vendedor: cantidad de ventas por vendedor.
-- - promedio_vendedor: promedio de monto por vendedor.
-- - recaudacion_vendedor: suma total de montos por vendedor.
-- Condiciones:
-- - Utilizar COUNT(), AVG() y SUM().
-- - Utilizar OVER() y PARTITION BY.
-- - No perder registros.

CREATE OR REPLACE VIEW vista_venta_completo AS 
SELECT v.*, 
       COUNT(id_venta) OVER(PARTITION BY vendedor) AS total_ventas_vendedor, 
       AVG(monto) OVER(PARTITION BY vendedor) AS promedio_vendedor,
       SUM(monto) OVER(PARTITION BY vendedor) AS recaudacion_vendedor
FROM ventas v