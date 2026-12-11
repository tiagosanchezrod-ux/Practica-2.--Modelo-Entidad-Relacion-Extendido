# Trabajo por integrante

- **Nombre:** Santiago Sánchez Rodríguez
- **Proyecto:** EcoTrace 
- **Base de datos:** `ecotrace_practica2` (PostgreSQL)

---

## 1. Tres consultas propias

### Consulta 1 (Subconsulta correlacionada): Recepciones con peso mayor al promedio de su donante
- **Pregunta:** ¿Qué recepciones tienen un peso en kilogramos mayor al promedio de las recepciones del mismo donante?
- **SQL:**

```sql
SELECT
    r1.id_recepcion,
    r1.folio,
    d.nombre_donante,
    r1.tipo_aparato,
    r1.peso_kg
FROM recepciones r1
JOIN donantes d ON r1.id_donante = d.id_donante
WHERE r1.peso_kg > (
    SELECT AVG(r2.peso_kg)
    FROM recepciones r2
    WHERE r2.id_donante = r1.id_donante
)
ORDER BY r1.id_recepcion;
```

- **Cálculo relacional de tuplas:**

$$\{ t \mid \exists r_1 \in \text{recepciones},\ \exists d \in \text{donantes}\ (r_1.\text{id\_donante} = d.\text{id\_donante} \land r_1.\text{peso\_kg} > \text{AVG}(\{ r_2.\text{peso\_kg} \mid r_2 \in \text{recepciones} \land r_2.\text{id\_donante} = r_1.\text{id\_donante} \}) \land t.\text{id\_recepcion} = r_1.\text{id\_recepcion} \land t.\text{folio} = r_1.\text{folio} \land t.\text{nombre\_donante} = d.\text{nombre\_donante} \land t.\text{tipo\_aparato} = r_1.\text{tipo\_aparato} \land t.\text{peso\_kg} = r_1.\text{peso\_kg}) \}$$

- **Resultado obtenido:**

| id_recepcion | folio | nombre_donante | tipo_aparato | peso_kg |
| :--- | :--- | :--- | :--- | :--- |
| 3 | REC-2026-003 | TechCorp México S.A. | Monitores CRT | 320.00 |

### Consulta 2 (Diferencia con `NOT EXISTS`): Responsables sin recepciones en estado `'Recibido'`
- **Pregunta:** ¿Qué responsables de almacén no tienen ninguna recepción en estado `'Recibido'`?
- **SQL:**

```sql
SELECT
    a.id_responsable,
    a.nombre_responsable
FROM responsables_almacen a
WHERE NOT EXISTS (
    SELECT 1
    FROM recepciones r
    WHERE r.id_responsable = a.id_responsable
      AND r.estado = 'Recibido'
)
ORDER BY a.id_responsable;
```

- **Álgebra relacional:**

$$\pi_{\text{id\_responsable},\ \text{nombre\_responsable}}(\text{responsables\_almacen}) - \pi_{\text{id\_responsable},\ \text{nombre\_responsable}}\big(\text{responsables\_almacen} \bowtie \sigma_{\text{estado} = \text{'Recibido'}}(\text{recepciones})\big)$$

- **Resultado obtenido:**

| id_responsable | nombre_responsable |
| :--- | :--- |
| 2 | Roberto García |
| 3 | Mariana Torres |

### Consulta 3 (Agrupación y `HAVING`): Donantes con peso acumulado mayor a 200 kg
- **Pregunta:** ¿Qué donantes suman más de 200 kg en total, cuántas recepciones tienen y cuánto pesa su acumulado?
- **SQL:**

```sql
SELECT
    d.id_donante,
    d.nombre_donante,
    COUNT(r.id_recepcion) AS total_recepciones,
    SUM(r.peso_kg) AS peso_acumulado_kg
FROM donantes d
JOIN recepciones r ON d.id_donante = r.id_donante
GROUP BY d.id_donante, d.nombre_donante
HAVING SUM(r.peso_kg) > 200.00
ORDER BY peso_acumulado_kg DESC;
```

- **Álgebra relacional:**

$$\sigma_{\text{peso\_acumulado\_kg} > 200}\Big(\ _{\text{id\_donante},\ \text{nombre\_donante}}\mathcal{G}_{\text{COUNT(id\_recepcion) AS total\_recepciones},\ \text{SUM(peso\_kg) AS peso\_acumulado\_kg}}(\text{donantes} \bowtie \text{recepciones})\Big)$$

- **Resultado obtenido:**

| id_donante | nombre_donante | total_recepciones | peso_acumulado_kg |
| :--- | :--- | :--- | :--- |
| 1 | TechCorp México S.A. | 3 | 550.50 |
| 4 | Soluciones Digitales Norte | 1 | 350.00 |
| 3 | Universidad Politécnica | 1 | 210.00 |

---

## 2. Explicación de un disparador del equipo

El disparador de auditoría y control de estado sobre `recepciones` (`BEFORE UPDATE FOR EACH ROW`) se ejecuta automáticamente justo antes de modificar un registro existente en la tabla `recepciones`, cuando se actualiza su columna `estado`. Compara el estado anterior (`OLD.estado`) contra el nuevo estado propuesto (`NEW.estado`) para evitar retrocesos inválidos en el flujo operativo del almacén o valores de peso no válidos. Si detecta una transición indebida, cancela la actualización lanzando un error (`RAISE EXCEPTION`) para proteger la integridad de los datos si el cambio es válido, permite la actualización y registra la transición en la bitácora.