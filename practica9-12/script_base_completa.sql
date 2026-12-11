-- ============================================================================
-- EJERCICIO 2.1: LA BASE DESDE CERO (DROP + CREATE + MIGRACIONES + SEED + CONTEO)
-- ============================================================================

-- 1. Cerrar conexiones activas si la base ya existe
SELECT pg_terminate_backend(pid)
FROM pg_stat_activity
WHERE datname = 'ecotrace_practica2'
  AND pid <> pg_backend_pid();

-- 2. Borrar y volver a crear la base completa
DROP DATABASE IF EXISTS ecotrace_practica2;
CREATE DATABASE ecotrace_practica2;

-- 3. Conectarse a la base recién creada
\c ecotrace_practica2

-- 4. Migraciones (creación de tablas en orden de dependencias)
CREATE TABLE donantes (
    id_donante SERIAL PRIMARY KEY,
    tipo_donante VARCHAR(30) NOT NULL,
    nombre_donante VARCHAR(120) NOT NULL
);

CREATE TABLE responsables_almacen (
    id_responsable SERIAL PRIMARY KEY,
    nombre_responsable VARCHAR(120) NOT NULL
);

CREATE TABLE recepciones (
    id_recepcion SERIAL PRIMARY KEY,
    folio VARCHAR(30) UNIQUE NOT NULL,
    fecha_recepcion DATE NOT NULL,
    id_donante INT NOT NULL REFERENCES donantes(id_donante),
    tipo_aparato VARCHAR(80) NOT NULL,
    peso_kg NUMERIC(10, 2) NOT NULL CHECK (peso_kg > 0),
    estado VARCHAR(40) NOT NULL,
    id_responsable INT NOT NULL REFERENCES responsables_almacen(id_responsable)
);

-- 5. Carga de datos semilla
INSERT INTO donantes (tipo_donante, nombre_donante) VALUES
('DONANTE_EMPRESA', 'TechCorp México S.A.'),
('DONANTE_PARTICULAR', 'Carlos Mendoza'),
('DONANTE_INSTITUCION', 'Universidad Politécnica'),
('DONANTE_EMPRESA', 'Soluciones Digitales Norte');

INSERT INTO responsables_almacen (nombre_responsable) VALUES
('Ana López'),
('Roberto García'),
('Mariana Torres');

INSERT INTO recepciones (folio, fecha_recepcion, id_donante, tipo_aparato, peso_kg, estado, id_responsable) VALUES
('REC-2026-001', '2026-01-15', 1, 'Servidor Rack', 145.50, 'En Desensamble', 1),
('REC-2026-002', '2026-02-10', 1, 'Lote Laptops', 85.00, 'Clasificado', 2),
('REC-2026-003', '2026-03-05', 1, 'Monitores CRT', 320.00, 'En Desensamble', 3),
('REC-2026-004', '2026-04-12', 2, 'PC Escritorio', 18.50, 'Recibido', 1),
('REC-2026-005', '2026-05-20', 3, 'Equipos de Red', 210.00, 'En Desensamble', 2),
('REC-2026-006', '2026-06-08', 4, 'Impresoras Láser', 350.00, 'En Desensamble', 1);

-- 6. Conteo final de renglones por tabla
SELECT 'donantes' AS tabla, COUNT(*) AS total_renglones FROM donantes
UNION ALL
SELECT 'responsables_almacen', COUNT(*) FROM responsables_almacen
UNION ALL
SELECT 'recepciones', COUNT(*) FROM recepciones;
-- Verificacion CI PR exitoso
