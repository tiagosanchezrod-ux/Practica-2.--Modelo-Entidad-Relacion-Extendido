# Parte 2. Vistas y transacciones

## 1. Vistas

### Vista 1: Detalle operativo de recepciones (`vista_recepciones_detalle`)
- **Propósito:** Unir las tablas `recepciones`, `donantes` y `responsables_almacen` para consultar en una sola tabla virtual cada recepción junto con el nombre y tipo de donante y el responsable asignado.

```sql
CREATE OR REPLACE VIEW vista_recepciones_detalle AS
SELECT
    r.id_recepcion,
    r.folio,
    r.fecha_recepcion,
    r.tipo_aparato,
    r.peso_kg,
    r.estado,
    d.id_donante,
    d.nombre_donante,
    d.tipo_donante,
    a.id_responsable,
    a.nombre_responsable
FROM recepciones r
JOIN donantes d ON r.id_donante = d.id_donante
JOIN responsables_almacen a ON r.id_responsable = a.id_responsable;
```

### Vista 2: Carga de trabajo por responsable de almacén (`vista_carga_responsables`)
- **Propósito:** Resumir mediante funciones de agregación (`COUNT` y `SUM`) cuántas recepciones y cuántos kilogramos totales tiene asignados cada responsable.

```sql
CREATE OR REPLACE VIEW vista_carga_responsables AS
SELECT
    a.id_responsable,
    a.nombre_responsable,
    COUNT(r.id_recepcion) AS total_recepciones,
    COALESCE(SUM(r.peso_kg), 0) AS peso_total_kg
FROM responsables_almacen a
LEFT JOIN recepciones r ON a.id_responsable = r.id_responsable
GROUP BY a.id_responsable, a.nombre_responsable;
```

### Consulta de verificación sobre las vistas

```sql
SELECT * FROM vista_recepciones_detalle ORDER BY id_recepcion;
SELECT * FROM vista_carga_responsables ORDER BY peso_total_kg DESC;
```

### Prueba de actualización (`UPDATE`) sobre una vista

```sql
-- Intento de actualización sobre vista con JOIN:
UPDATE vista_recepciones_detalle
SET estado = 'Clasificado'
WHERE id_recepcion = 1;

-- Intento de actualización sobre vista con agregación:
UPDATE vista_carga_responsables
SET total_recepciones = 10
WHERE id_responsable = 1;
```

- **Comportamiento esperado:** En PostgreSQL, las vistas que incluyen `JOIN` de múltiples tablas o cláusulas `GROUP BY` / funciones de agregado (`COUNT`, `SUM`) no son actualizables de forma directa de manera automática (a menos que se defina un trigger `INSTEAD OF`), ya que el gestor no puede traducir sin ambigüedad la modificación hacia una única fila de una tabla base.
- **Resultado obtenido en el gestor:** *(pendiente de ejecutar en la otra PC)*

---

## 2. Transacción en lote

- **Objetivo:** Procesar de forma atómica un lote de actualizaciones operativas sobre la tabla `recepciones` (clasificar recepciones pesadas que estaban en desensamble y reasignar la carga de un responsable), asegurando que si ocurre algún error a mitad del proceso se pueda revertir todo con `ROLLBACK` sin dejar datos inconsistentes.

```sql
BEGIN;

-- 1. Pasar a 'Clasificado' las recepciones de 300 kg o más que estaban 'En Desensamble'
UPDATE recepciones
SET estado = 'Clasificado'
WHERE estado = 'En Desensamble'
  AND peso_kg >= 300.00;

-- 2. Reasignar recepciones del responsable 4 al responsable 1
UPDATE recepciones
SET id_responsable = 1
WHERE id_responsable = 4;

-- 3. Verificar cómo quedaron los cambios antes de confirmar
SELECT id_recepcion, folio, tipo_aparato, peso_kg, estado, id_responsable
FROM recepciones
ORDER BY id_recepcion;

-- Confirmar los cambios de forma permanente (usar ROLLBACK; si algo falla):
COMMIT;
```

---

## 3. Evidencias y capturas

- **Creación y consulta de `vista_recepciones_detalle` y `vista_carga_responsables`:** *(pendiente)*
- **Prueba de `UPDATE` sobre vistas y mensaje del gestor:** *(pendiente)*
- **Ejecución de la transacción en lote (`BEGIN` / `UPDATE` / `COMMIT`):** *(pendiente)*