-- ============================================================================
-- EJERCICIO 2.2: TRES VISTAS (REPORTE, SEGURIDAD/ROL Y PRUEBA DE UPDATE)
-- Ejecutar conectado a la base: ecotrace_practica2
-- ============================================================================

-- 1. Vista de reporte (une 3 tablas: recepciones, donantes y responsables_almacen)
CREATE OR REPLACE VIEW vista_reporte_recepciones AS
SELECT
    r.id_recepcion,
    r.folio,
    r.fecha_recepcion,
    r.tipo_aparato,
    r.peso_kg,
    r.estado,
    d.nombre_donante,
    d.tipo_donante,
    a.nombre_responsable
FROM recepciones r
JOIN donantes d ON r.id_donante = d.id_donante
JOIN responsables_almacen a ON r.id_responsable = a.id_responsable;

-- 2. Vista de seguridad (omite tipo_donante y id_donante; expone solo consulta segura)
CREATE OR REPLACE VIEW vista_seguridad_donantes AS
SELECT
    id_donante,
    nombre_donante
FROM donantes;

-- Rol de consulta (solo lectura sobre la vista de seguridad, sin acceso a donantes)
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'rol_consulta_practica2') THEN
        CREATE ROLE rol_consulta_practica2 LOGIN PASSWORD 'consulta_pass_123';
    END IF;
END
$$;

GRANT USAGE ON SCHEMA public TO rol_consulta_practica2;
GRANT SELECT ON vista_seguridad_donantes TO rol_consulta_practica2;
REVOKE ALL ON donantes FROM rol_consulta_practica2;

-- 3. Vista para probar UPDATE (vista simple filtrada sobre recepciones)
CREATE OR REPLACE VIEW vista_recepciones_desensamble AS
SELECT
    id_recepcion,
    folio,
    peso_kg,
    estado
FROM recepciones
WHERE estado = 'En Desensamble';

-- --- COMPROBACIONES ---
-- A) Consulta de la vista de reporte
SELECT * FROM vista_reporte_recepciones ORDER BY id_recepcion;

-- B) Intento de UPDATE sobre la vista
UPDATE vista_recepciones_desensamble
SET estado = 'Clasificado'
WHERE id_recepcion = 1;

-- Revisar si se actualizó en la vista/tabla base
SELECT id_recepcion, folio, estado FROM recepciones WHERE id_recepcion = 1;

-- C) Prueba con el rol de consulta:
-- 1) Puede leer la vista de seguridad:
SET ROLE rol_consulta_practica2;
SELECT * FROM vista_seguridad_donantes ORDER BY id_donante;

-- 2) Intento de leer la tabla original donantes (debe marcar permission denied):
SELECT * FROM donantes;
RESET ROLE;
