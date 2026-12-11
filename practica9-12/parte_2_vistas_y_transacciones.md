# Parte 2. Vistas y transacciones

## 1. Vistas

### Vista 1: Reporte operativo de recepciones (`vista_reporte_recepciones`)
- **Propósito:** Unir las tablas `recepciones`, `donantes` y `responsables_almacen` para consultar en una sola vista cada recepción junto con los datos del donante y el responsable asignado.

```sql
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
```

### Vista 2: Seguridad sobre donantes (`vista_seguridad_donantes`)
- **Propósito:** Exponer únicamente la información no sensible (`id_donante` y `nombre_donante`) mediante un rol de consulta (`rol_consulta_practica2`), restringiendo el acceso directo a la tabla base `donantes`.

```sql
CREATE OR REPLACE VIEW vista_seguridad_donantes AS
SELECT
    id_donante,
    nombre_donante
FROM donantes;

GRANT USAGE ON SCHEMA public TO rol_consulta_practica2;
GRANT SELECT ON vista_seguridad_donantes TO rol_consulta_practica2;
REVOKE ALL ON donantes FROM rol_consulta_practica2;
```

### Vista 3: Recepciones en desensamble (`vista_recepciones_desensamble`)
- **Propósito:** Filtrar las recepciones en estado `'En Desensamble'` y probar el comportamiento de actualización (`UPDATE`) sobre una vista simple.

```sql
CREATE OR REPLACE VIEW vista_recepciones_desensamble AS
SELECT
    id_recepcion,
    folio,
    peso_kg,
    estado
FROM recepciones
WHERE estado = 'En Desensamble';
```

### Consultas de verificación y prueba de actualización (`UPDATE`)

```sql
SELECT * FROM vista_reporte_recepciones ORDER BY id_recepcion;

UPDATE vista_recepciones_desensamble
SET estado = 'Clasificado'
WHERE id_recepcion = 1;

SELECT id_recepcion, folio, estado
FROM recepciones
WHERE id_recepcion = 1;

SET ROLE rol_consulta_practica2;
SELECT * FROM vista_seguridad_donantes ORDER BY id_donante;
SELECT * FROM donantes;
RESET ROLE;
```

- **Comportamiento esperado:** Una vista simple construida sobre una sola tabla base sin `JOIN`, `GROUP BY`, `DISTINCT` ni funciones de agregado es actualizable directamente en PostgreSQL y propaga el cambio a la tabla subyacente; por su parte, el rol de solo lectura puede consultar `vista_seguridad_donantes`, pero recibe error de permisos al intentar leer `donantes` directamente.
- **Resultado obtenido en el gestor:** Se crearon las tres vistas, se consultaron los 6 registros de `vista_reporte_recepciones`, `UPDATE vista_recepciones_desensamble` actualizó la fila `id_recepcion = 1` (`REC-2026-001`) a `'Clasificado'`, `rol_consulta_practica2` leyó los 4 donantes de `vista_seguridad_donantes` y PostgreSQL devolvió `ERROR: permission denied for table donantes` al consultar la tabla base.

---

## 2. Transacción en lote

- **Objetivo:** Archivar en `recepciones_historicas` las recepciones ya clasificadas, actualizar a `'Clasificado'` las recepciones de 300 kg o más que estaban `'En Desensamble'` y eliminar de `recepciones` únicamente las filas ya respaldadas en la tabla histórica mediante una subconsulta, todo dentro de una transacción (`BEGIN` ... `COMMIT`) verificando conteos, pesos y ausencia de pérdidas o duplicados.

```sql
BEGIN;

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

UPDATE recepciones
SET estado = 'Clasificado'
WHERE estado = 'En Desensamble'
  AND peso_kg >= 300.00;

DELETE FROM recepciones
WHERE id_recepcion IN (
    SELECT id_recepcion
    FROM recepciones_historicas
);

COMMIT;
```

- **Resultado obtenido en el gestor:** Antes de la transacción había 6 filas (`1129.00` kg) en `recepciones` y 0 en `recepciones_historicas`. Tras ejecutar `INSERT 0 2`, `UPDATE 2`, `DELETE 2` y `COMMIT`, quedaron 4 filas (`898.50` kg) en `recepciones` y 2 filas (`230.50` kg) en `recepciones_historicas`, con un total combinado de 6 filas, `1129.00` kg y `0` duplicados entre tablas.

---

## 3. Evidencias y capturas

Las capturas de pantalla correspondientes a la doble corrida de `script_base_completa.sql`, las vistas y pruebas de permisos, la migración y consultas en MySQL 8.0 (db<>fiddle) y la transacción en lote con conteos antes y después se adjuntan en un documento aparte.
