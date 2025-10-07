-- SPRINT 4

-- === NIVEL 1 ===

/* Descarga los archivos CSV, estudiales y diseña una base de datos con un esquema de estrella que contenga, 
	al menos 4 tablas de las que puedas realizar las siguientes consultas:
	- Ejercicio 1
		Realiza una subconsulta que muestre a todos los usuarios con más de 80 transacciones utilizando al menos 2 tablas.
    - Ejercicio 2
		Muestra la media de amount por IBAN de las tarjetas de crédito en la compañía Donec Ltd., utiliza por lo menos 2 tablas.*/

-- PASOS PRELIMINARES PARA RESPONDER A LOS EJERCICIOS

-- 1.CREACIÓN DEL DATABASE
CREATE DATABASE IF NOT EXISTS sales_analytics;

USE sales_analytics;

-- 2.CREO LAS TABLAS
-- con los campos cargados como VARCHAR (conozco la longitud del VARCHAR porqué he mirado preventivamente la longitud maxima
-- de cada campo en una hoja de calculo)

CREATE TABLE IF NOT EXISTS transactions (
	id VARCHAR(40) NOT NULL,
	card_id VARCHAR(10),
	business_id VARCHAR(10),
	timestamp VARCHAR(20),
	amount VARCHAR(10),
	declined VARCHAR(1),
	product_ids VARCHAR(100),
	user_id VARCHAR(10),
	lat VARCHAR(30),
	longitude VARCHAR(30)
);

CREATE TABLE IF NOT EXISTS products (
	id VARCHAR(20) NOT NULL,
	product_name VARCHAR(100),
	price VARCHAR(10),
	colour VARCHAR(10),
	weight VARCHAR(10),
	warehouse_id VARCHAR(10)
);

CREATE TABLE IF NOT EXISTS european_users (
	id VARCHAR(10) NOT NULL,
	name VARCHAR(100),
	surname VARCHAR(100),
	phone VARCHAR(20),
	email VARCHAR(40),
	birth_date VARCHAR(15),
	country VARCHAR(100),
	city VARCHAR(200),
	postal_code VARCHAR(10),
	address VARCHAR(50)
);

CREATE TABLE IF NOT EXISTS american_users LIKE european_users;

CREATE TABLE IF NOT EXISTS credit_cards (
	id VARCHAR(10) NOT NULL,
	user_id VARCHAR(10),
	iban VARCHAR(35),
	pan VARCHAR(25),
	pin VARCHAR(5),
	cvv VARCHAR(4),
	track1 VARCHAR(200),
	track2 VARCHAR(200),
	expiring_date VARCHAR(10)
);

CREATE TABLE IF NOT EXISTS companies (
	company_id VARCHAR(10) NOT NULL,
    company_name VARCHAR(100),
    phone VARCHAR(20),
    email VARCHAR(40),
    country VARCHAR(100),
    website VARCHAR(100)
);


/*
LOAD DATA [LOCAL] INFILE 'percorso/del/file.csv'
INTO TABLE nome_tabella
FIELDS TERMINATED BY ';' 
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;
*/

-- 3.CARGO DATOS DESDE LOS ARCHIVOS CSV

-- Miro la ruta donde MySQL permite leer archivos
SHOW VARIABLES LIKE 'secure_file_priv';

-- NOTA: Antes de ejecutar la query que sigue, tengo que mover los srchivos CSV en la carpeta MySQL (mira query anterior).

-- Cargo los datos desde el CSV transactions
LOAD DATA INFILE "C:\\ProgramData\\MySQL\\MySQL Server 8.0\\Uploads\\transactions.csv"
INTO TABLE transactions
FIELDS TERMINATED BY ";"
LINES TERMINATED BY "\n"
IGNORE 1 LINES;

-- Comparo el número de filas con las del CSV para comprobar que se haya cargado todo
SELECT COUNT(*) AS filas_cargadas FROM transactions;


-- Cargo los datos desde el CSV american_users
LOAD DATA INFILE "C:\\ProgramData\\MySQL\\MySQL Server 8.0\\Uploads\\american_users.csv"
INTO TABLE american_users
FIELDS TERMINATED BY ","
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY "\n"
IGNORE 1 LINES;

-- Comparo el número de filas con las del CSV para comprobar que se haya cargado todo
SELECT COUNT(*) AS filas_cargadas FROM american_users;


-- Cargo los datos desde el CSV european_users
LOAD DATA INFILE "C:\\ProgramData\\MySQL\\MySQL Server 8.0\\Uploads\\european_users.csv"
INTO TABLE european_users
FIELDS TERMINATED BY ","
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY "\n"
IGNORE 1 LINES;

-- Comparo el número de filas con las del CSV para comprobar que se haya cargado todo
SELECT COUNT(*) AS filas_cargadas FROM european_users;


-- Cargo los datos desde el CSV credit_cards
LOAD DATA INFILE "C:\\ProgramData\\MySQL\\MySQL Server 8.0\\Uploads\\credit_cards.csv"
INTO TABLE credit_cards
FIELDS TERMINATED BY ","
LINES TERMINATED BY "\n"
IGNORE 1 LINES;

-- Comparo el número de filas con las del CSV para comprobar que se haya cargado todo
SELECT COUNT(*) AS filas_cargadas FROM credit_cards;


-- Cargo los datos desde el CSV products
LOAD DATA INFILE "C:\\ProgramData\\MySQL\\MySQL Server 8.0\\Uploads\\products.csv"
INTO TABLE products
FIELDS TERMINATED BY ","
LINES TERMINATED BY "\n"
IGNORE 1 LINES;

-- Comparo el número de filas con las del CSV para comprobar que se haya cargado todo
SELECT COUNT(*) AS filas_cargadas FROM products;


-- Cargo los datos desde el CSV companies
LOAD DATA INFILE "C:\\ProgramData\\MySQL\\MySQL Server 8.0\\Uploads\\companies.csv"
INTO TABLE companies
FIELDS TERMINATED BY ","
LINES TERMINATED BY "\r\n"
IGNORE 1 LINES;

-- Comparo el número de filas con las del CSV para comprobar que se haya cargado todo
SELECT COUNT(*) AS filas_cargadas FROM companies;


-- 4.TRANSFORMACIÓN DE DATOS Y DEFINICIÓN DE RELACIONES ENTRE TABLAS

-- Unifico usuarios europeos y americanos en una sola tabla "users"
CREATE TABLE users AS
	SELECT *
	FROM american_users
    UNION
    SELECT * 
    FROM european_users
;


-- Ajusto los tipos de datos
-- Establezco claves primarias (PK) y claves foráneas (FK) para definir las relaciones entre tablas

-- Conecto "transactions" con "credit_cards", "companies" y "users" mediante claves foráneas
ALTER TABLE companies
	MODIFY COLUMN company_id VARCHAR(10) NOT NULL,
    ADD PRIMARY KEY (company_id)
;

ALTER TABLE credit_cards
	MODIFY COLUMN id VARCHAR(10) NOT NULL,
    ADD PRIMARY KEY (id)
;

ALTER TABLE users
	MODIFY COLUMN id VARCHAR(10) NOT NULL,
    ADD PRIMARY KEY (id)
;

ALTER TABLE transactions
	MODIFY COLUMN id VARCHAR(40) NOT NULL,
	ADD PRIMARY KEY (id),
	ADD CONSTRAINT fk_card
		FOREIGN KEY (card_id) REFERENCES credit_cards(id),
	ADD CONSTRAINT fk_company
		FOREIGN KEY (business_id) REFERENCES companies(company_id),
	ADD CONSTRAINT fk_user
		FOREIGN KEY (user_id) REFERENCES users(id),
	MODIFY COLUMN lat FLOAT,
	MODIFY COLUMN longitude FLOAT,
	MODIFY COLUMN timestamp TIMESTAMP,
	MODIFY COLUMN amount DECIMAL(10,2),
	MODIFY COLUMN declined TINYINT
;

-- MIRA ESQUEMA ER - (ESTRELLA; 4 TABLAS)

-- *** NIVEL 1 - EJERCICIO 1 ***
-- Realiza una subconsulta que muestre a todos los usuarios con más de 80 transacciones utilizando al menos 2 tablas.
SELECT
	u.name AS user_name,
    u.surname AS user_surname,
    u.id AS user_id,
    ut.user_transactions
FROM users AS u
INNER JOIN (
		SELECT
			user_id,
			COUNT(id) AS user_transactions
		FROM transactions
        WHERE declined = 0
		GROUP BY user_id
		HAVING user_transactions > 80
	) AS ut
ON u.id = ut.user_id;

-- *** NIVEL 1 - EJERCICIO 2 ***
-- Muestra la media de amount por IBAN de las tarjetas de crédito en la compañía Donec Ltd., utiliza por lo menos 2 tablas.
SELECT
	c.company_name,
	cc.iban,
    AVG(t.amount) AS avg_amount_spent
FROM credit_cards AS cc
INNER JOIN transactions AS t
	ON cc.id = t.card_id
INNER JOIN companies AS c
	ON t.business_id = c.company_id
WHERE c.company_name = "Donec Ltd"
	AND t.declined = 0
GROUP BY cc.iban;


-- === NIVEL 2 ===

-- *** NIVEL 2 - EJERCICIO 1 ***
/*Crea una nueva tabla que refleje el estado de las tarjetas de crédito basado en si las últimas tres transacciones
	fueron declinadas y genera la siguiente consulta:
	- Ejercicio 1
		Cuántas tarjetas están activas?*/
        
-- Creacion tabla
-- Analizo las últimas 3 transacciones por tarjeta para ver si sigue activa
CREATE TABLE IF NOT EXISTS credit_cards_status AS (
WITH last_three_transactions AS (
	SELECT *
	FROM (
		SELECT 
			cc.id,
			t.declined,
			t.timestamp,
			ROW_NUMBER() OVER(PARTITION BY cc.id ORDER BY t.timestamp DESC) AS last_transactions_order -- Aplico función de ventana para numerar las transacciones de cada tarjeta en orden descendente
		FROM credit_cards AS cc
		INNER JOIN transactions AS t
			ON cc.id = t.card_id
		) AS last_transactions
	WHERE last_transactions_order IN (1, 2, 3)
)
SELECT
	id AS id_card,
    IF(SUM(declined) < 3, -- Si hay al menos una transacción no rechazada entre las 3 últimas, la tarjeta está activa
		1,
        0
		) AS is_active
FROM last_three_transactions
GROUP BY id_card
); 

-- Ejercicio 2: Cuántas tarjetas están activas?
SELECT COUNT(*) AS active_cards
FROM credit_cards_status
WHERE is_active = 1;

-- Nota: No he creado relaciones con la tabla credit_cards_status porque no era necesario para resolver los ejercicios.


-- === NIVEL 3 ===

-- *** NIVEL 3 - EJERCICIO 1 ***
/*Crea una tabla con la que podamos unir los datos del nuevo archivo products.csv con la base de datos creada,
	teniendo en cuenta que desde transaction tienes product_ids. Genera la siguiente consulta:
	-Ejercicio 1
		Necesitamos conocer el número de veces que se ha vendido cada producto.*/


-- Para poder responder al ejercicio, tengo que preparar previamente una tabla puente que relacione cada transacción con cada producto individual. 

-- Primero asigno la PK a la tabla products, ya que más adelante voy a crear una relación foránea hacia esa columna:
ALTER TABLE products
MODIFY COLUMN id VARCHAR(20) NOT NULL,
ADD PRIMARY KEY (id);

-- Creación tabla puente
-- Creo una tabla puente para separar los múltiples product_id en "transactions" y relacionarlos individualmente
CREATE TABLE transaction_products (
  transaction_id VARCHAR(40) NOT NULL,
  product_id VARCHAR(20) NOT NULL,
  PRIMARY KEY (transaction_id, product_id),
  FOREIGN KEY (transaction_id) REFERENCES transactions(id),
  FOREIGN KEY (product_id) REFERENCES products(id)
);

-- Inserto los datos con la CTE recursiva (WITH RECURSIVE) que me permite dividir cada valor de product_ids en filas individuales
INSERT INTO transaction_products (transaction_id, product_id)
WITH RECURSIVE product_ids_splitted AS ( -- CTE recursiva que separa los "product_ids" separados por comas en filas individuales
  SELECT
    id AS transaction_id,
    TRIM(SUBSTRING_INDEX(product_ids, ",", 1)) AS product_id, -- TRIM elimina posibles espacios o caracteres invisibles que impedirían las claves foráneas
    SUBSTRING(product_ids, LENGTH(SUBSTRING_INDEX(product_ids, ",", 1)) + 2) AS rest
  FROM transactions

  UNION ALL

  SELECT
    transaction_id,
    TRIM(SUBSTRING_INDEX(rest, ",", 1)), -- TRIM elimina posibles espacios o caracteres invisibles que impedirían las claves foráneas
    SUBSTRING(rest, LENGTH(SUBSTRING_INDEX(rest, ",", 1)) + 2)
  FROM product_ids_splitted
  WHERE rest != ""
)
SELECT transaction_id, product_id
FROM product_ids_splitted
WHERE product_id IN (SELECT TRIM(id) FROM products); -- Me aseguro de insertar sólo los productos que existen en la tabla "products"

-- Compruebo el resultado (la tabla recien creada)
SELECT *
FROM transaction_products
LIMIT 10;

-- NOTA: habría podido conseguir el mismo resultado también utilizando la función FIND_IN_SET():
/*
-- Primero asigno la PK a la tabla products (esto sigue igual)
ALTER TABLE products
MODIFY COLUMN id VARCHAR(20) NOT NULL,
ADD PRIMARY KEY (id);

-- Creo una tabla puente usando FIND_IN_SET() para separar los product_ids y relacionarlos con cada producto
CREATE TABLE transaction_products AS (
  SELECT 
    t.id AS transaction_id,
    p.id AS product_id
  FROM transactions AS t
  INNER JOIN products AS p
    ON FIND_IN_SET(p.id, REPLACE(t.product_ids, " ", "")) > 0 -- JOIN condicional
);
-- REPLACE: reemplaza todos los espacios en blanco dentro de la columna product_ids con una cadena vacía (o sea: elimina todos los espacios de la lista de IDs).
-- Nota: aqui no utilizo TRIM() porqué solo elimina espacios al principio y al final de una cadena, mientras podria ser, por ejemplo: "1, 2, 3"

-- JOIN condicional: une cada fila de transactions con cada fila de products solo si el ID del producto p.id está en la lista de product_ids de la transacción.
*/

-- Ejercicio 1: Cual es el número de veces que se ha vendido cada producto?
SELECT
	p.id AS product_id,
    p.product_name,
	COUNT(tp.product_id) AS units_sold
FROM products AS p
INNER JOIN transaction_products AS tp
	ON p.id = tp.product_id
GROUP BY p.id
ORDER BY p.product_name; -- no necesario