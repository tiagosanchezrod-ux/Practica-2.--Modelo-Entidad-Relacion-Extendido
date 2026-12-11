-- ============================================================================
-- EJERCICIO 2.4: EDICION DE VALORES EN LOTE (TRANSACCION)
-- Combinacion de INSERT ... SELECT, UPDATE y DELETE con subconsulta
-- ============================================================================

-- Tabla historica para archivar recepciones ya clasificadas
CREATE TABLE IF NOT EXISTS recepciones_historicas (
    id_recepcion INT PRIMARY KEY,
    folio VARCHAR(30) UNIQUE NOT NULL,
    fecha_recepcion DATE NOT NULL,
    id_donante INT NOT NULL,
    tipo_aparato VARCHAR(80) NOT NULL,
    peso_kg NUMERIC(10, 2) NOT NULL,
    estado VARCHAR(40) NOT NULL,
    id_responsable INT NOT NULL,
    fecha_archivo TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- 1. CONTEOS Y PESO TOTAL ANTES DE LA TRANSACCION
SELECT 'ANTES - recepciones' AS etapa,
       COUNT(*) AS total_filas,
       COALESCE(SUM(peso_kg), 0) AS peso_total_kg
FROM recepciones
UNION ALL
SELECT 'ANTES - recepciones_historicas',
       COUNT(*),
       COALESCE(SUM(peso_kg), 0)
FROM recepciones_historicas;

-- 2. TRANSACCION EN LOTE
BEGIN;

-- A) INSERT desde consulta: archivar recepciones que ya estan 'Clasificado'
INSERT INTO recepciones_historicas (
    id_recepcion, folio, fecha_recepcion, id_donante,
    tipo_aparato, peso_kg, estado, id_responsable
)
SELECT
    id_recepcion, folio, fecha_recepcion, id_donante,
    tipo_aparato, peso_kg, estado, id_responsable
FROM recepciones
WHERE estado = 'Clasificado'
ON CONFLICT (id_recepcion) DO NOTHING;

-- B) UPDATE: pasar a 'Clasificado' las recepciones de 300 kg o mas que seguian 'En Desensamble'
UPDATE recepciones
SET estado = 'Clasificado'
WHERE estado = 'En Desensamble'
  AND peso_kg >= 300.00;

-- C) DELETE con subconsulta: eliminar de recepciones unicamente lo que ya quedo respaldado en historicas
DELETE FROM recepciones
WHERE id_recepcion IN (
    SELECT id_recepcion
    FROM recepciones_historicas
);

COMMIT;

-- 3. CONTEOS Y PESO TOTAL DESPUES DE LA TRANSACCION
SELECT 'DESPUES - recepciones' AS etapa,
       COUNT(*) AS total_filas,
       COALESCE(SUM(peso_kg), 0) AS peso_total_kg
FROM recepciones
UNION ALL
SELECT 'DESPUES - recepciones_historicas',
       COUNT(*),
       COALESCE(SUM(peso_kg), 0)
FROM recepciones_historicas;

-- 4. COMPROBACION DE QUE NO SE PERDIO NI SE DUPLICO NINGUN RENGLON
-- Suma de filas en ambas tablas debe seguir siendo 6, y sin duplicados ni huecos perdidos
SELECT
    (SELECT COUNT(*) FROM recepciones) + (SELECT COUNT(*) FROM recepciones_historicas) AS total_combinado_filas,
    (SELECT COALESCE(SUM(peso_kg), 0) FROM recepciones) + (SELECT COALESCE(SUM(peso_kg), 0) FROM recepciones_historicas) AS peso_total_combinado_kg,
    (SELECT COUNT(*)
     FROM recepciones r
     JOIN recepciones_historicas h ON r.id_recepcion = h.id_recepcion) AS duplicados_entre_tablas;
