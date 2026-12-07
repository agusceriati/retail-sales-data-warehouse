/* Productos: */

INSERT INTO dim_product VALUES
(1,'P-1001','Dell Latitude 5540','Technology','Laptops'),
(2,'P-1002','Logitech MX Master 3','Technology','Accessories'),
(3,'P-1003','HP EliteBook','Technology','Laptops');

/* Clientes: */

INSERT INTO dim_customer VALUES
(1,'C-1001','Juan Perez','Consumer','Argentina','Buenos Aires'),
(2,'C-1002','Maria Gomez','Corporate','Argentina','Cordoba'),
(3,'C-1003','Carlos Silva','Home Office','Chile','Santiago');




/* Regiones: */

INSERT INTO dim_region VALUES
(1,'Argentina','Buenos Aires','Buenos Aires'),
(2,'Argentina','Cordoba','Cordoba'),
(3,'Chile','Metropolitana','Santiago');



/* Fechas: */

INSERT INTO dim_date VALUES
(20261201,'2026-12-01',2026,4,12,'December'),
(20261202,'2026-12-02',2026,4,12,'December'),
(20261203,'2026-12-03',2026,4,12,'December');




/* Ventas: */

INSERT INTO fact_sales VALUES
(1,1,1,1,20261201,2500.00,1),
(2,2,2,2,20261202,120.00,2),
(3,3,3,3,20261203,1800.00,1);