-- crear tabla de items
CREATE TABLE items (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    price INT
);

-- insertar datos de ejemplo
INSERT INTO items (name, price) VALUES ('Laptop', 1500);
INSERT INTO items (name, price) VALUES ('Teclado', 100);
INSERT INTO items (name, price) VALUES ('Mouse', 50);

\echo 'Tabla "items" creada y poblada con 3 registros.'