
### Consulta 1.1

1. **Pregunta del dominio:** ¿Cuáles son el identificador y el nombre de los donantes registrados como empresa?
2. **Expresión en álgebra relacional:**

$$\text{empresas} \leftarrow \sigma_{\text{tipo\_donante} = \text{'DONANTE\_EMPRESA'}}(\text{donantes})$$

$$\pi_{\text{id\_donante},\text{ nombre\_donante}}(\text{empresas})$$

Sintaxis RelaX:
`pi id_donante, nombre_donante (sigma tipo_donante = 'DONANTE_EMPRESA' (donantes))`
3. **Captura de RelaX (árbol y resultado):**

* Árbol: `![Árbol Consulta 1.1](evidencias/c1_1_relax_arbol.png)`
* Resultado: `![Resultado Consulta 1.1](evidencias/c1_1_relax_resultado.png)`

4. **SQL equivalente y comprobación en PostgreSQL:**
```sql
SELECT id_donante, nombre_donante
FROM donantes
WHERE tipo_donante = 'DONANTE_EMPRESA';

```


Comprobación: Devuelve las mismas 6 filas (`id_donante` 1, 4, 5, 7, 9 y 11) en RelaX y PostgreSQL.
Evidencia SQL: `![SQL Consulta 1.1](evidencias/c1_1_sql.png)`

---

### Consulta 1.2

1. **Pregunta del dominio:** ¿Qué folios y fechas de recepción se registraron a partir del 27 de noviembre de 2026?
2. **Expresión en álgebra relacional:**

$$\text{rec\_recientes} \leftarrow \sigma_{\text{fecha\_recepcion} \ge \text{'2026-11-27'}}(\text{recepciones})$$

$$\pi_{\text{folio},\text{ fecha\_recepcion}}(\text{rec\_recientes})$$

Sintaxis RelaX:
`pi folio, fecha_recepcion (sigma fecha_recepcion >= '2026-11-27' (recepciones))`
3. **Captura de RelaX (árbol y resultado):**

* Árbol: `![Árbol Consulta 1.2](evidencias/c1_2_relax_arbol.png)`
* Resultado: `![Resultado Consulta 1.2](evidencias/c1_2_relax_resultado.png)`

4. **SQL equivalente y comprobación en PostgreSQL:**
```sql
SELECT folio, fecha_recepcion
FROM recepciones
WHERE fecha_recepcion >= '2026-11-27';

```


Comprobación: Devuelve las mismas 7 filas (`REC-2026-093` a `REC-2026-104`) en RelaX y PostgreSQL.
Evidencia SQL: `![SQL Consulta 1.2](evidencias/c1_2_sql.png)`

---

### Consulta 1.3

1. **Pregunta del dominio:** ¿Qué donantes particulares tienen un identificador mayor que 2 y cuáles son sus datos básicos?
2. **Expresión en álgebra relacional:**

$$\text{proy\_donantes} \leftarrow \pi_{\text{id\_donante},\text{ tipo\_donante},\text{ nombre\_donante}}(\text{donantes})$$

$$\sigma_{\text{tipo\_donante} = \text{'DONANTE\_PARTICULAR'} \land \text{id\_donante} > 2}(\text{proy\_donantes})$$

Sintaxis RelaX:
`sigma tipo_donante = 'DONANTE_PARTICULAR' and id_donante > 2 (pi id_donante, tipo_donante, nombre_donante (donantes))`
3. **Captura de RelaX (árbol y resultado):**

* Árbol: `![Árbol Consulta 1.3](evidencias/c1_3_relax_arbol.png)`
* Resultado: `![Resultado Consulta 1.3](evidencias/c1_3_relax_resultado.png)`

4. **SQL equivalente y comprobación en PostgreSQL:**
```sql
SELECT id_donante, nombre_donante
FROM donantes
WHERE tipo_donante = 'DONANTE_PARTICULAR'
  AND id_donante > 2;

Comprobación: Devuelve las mismas 5 filas (`id_donante` 3, 6, 8, 10 y 12) en RelaX y PostgreSQL.
Evidencia SQL: `![SQL Consulta 1.3](evidencias/c1_3_sql.png)`


### Bloque 2 (Unión, Diferencia e Intersección)

### Consulta 2.1

1. **Pregunta del dominio:** ¿Cuáles son los nombres de los donantes particulares o responsables de almacén registrados?
2. **Expresión en álgebra relacional:**

$$\text{particulares} \leftarrow \pi_{\text{nombre\_donante}}\left(\sigma_{\text{tipo\_donante} = \text{'DONANTE\_PARTICULAR'}}(\text{donantes})\right)$$

$$\text{responsables} \leftarrow \pi_{\text{nombre\_responsable}}(\text{responsables\_almacen})$$

$$\text{particulares} \cup \text{responsables}$$

Sintaxis RelaX:
`pi nombre_donante (sigma tipo_donante = 'DONANTE_PARTICULAR' (donantes)) ∪ pi nombre_responsable (responsables_almacen)`
3. **Captura de RelaX (árbol y resultado):**

* Árbol: `![Árbol Consulta 2.1](evidencias/c2_1_relax_arbol.png)`
* Resultado: `![Resultado Consulta 2.1](evidencias/c2_1_relax_resultado.png)`

4. **SQL equivalente y comprobación en PostgreSQL:**
```sql
SELECT nombre_donante AS nombre
FROM donantes
WHERE tipo_donante = 'DONANTE_PARTICULAR'
UNION
SELECT nombre_responsable AS nombre
FROM responsables_almacen;

```


Comprobación: Ambas proyecciones tienen la misma aridad (1 columna) y dominio compatible de texto, devolviendo el mismo conjunto sin duplicados en RelaX y PostgreSQL.
Evidencia SQL: `![SQL Consulta 2.1](evidencias/c2_1_sql.png)`

---

### Consulta 2.2

1. **Pregunta del dominio:** ¿Qué nombres de donantes no figuran como nombre de ningún responsable de almacén?
2. **Expresión en álgebra relacional:**

$$\text{nombres\_donantes} \leftarrow \pi_{\text{nombre\_donante}}(\text{donantes})$$

$$\text{nombres\_responsables} \leftarrow \pi_{\text{nombre\_responsable}}(\text{responsables\_almacen})$$

$$\text{nombres\_donantes} - \text{nombres\_responsables}$$

Sintaxis RelaX:
`pi nombre_donante (donantes) - pi nombre_responsable (responsables_almacen)`
3. **Captura de RelaX (árbol y resultado):**

* Árbol: `![Árbol Consulta 2.2](evidencias/c2_2_relax_arbol.png)`
* Resultado: `![Resultado Consulta 2.2](evidencias/c2_2_relax_resultado.png)`

4. **SQL equivalente y comprobación en PostgreSQL:**
```sql
SELECT nombre_donante AS nombre
FROM donantes
EXCEPT
SELECT nombre_responsable AS nombre
FROM responsables_almacen;

```


Comprobación: Devuelve exactamente las filas presentes en `donantes.nombre_donante` que no aparecen en `responsables_almacen.nombre_responsable`.
Evidencia SQL: `![SQL Consulta 2.2](evidencias/c2_2_sql.png)`

---

### Consulta 2.3

1. **Pregunta del dominio:** ¿Qué nombres aparecen tanto en la relación de donantes como en la de responsables de almacén?
2. **Expresión en álgebra relacional:**

$$\text{nombres\_donantes} \leftarrow \pi_{\text{nombre\_donante}}(\text{donantes})$$

$$\text{nombres\_responsables} \leftarrow \pi_{\text{nombre\_responsable}}(\text{responsables\_almacen})$$

$$\text{nombres\_donantes} \cap \text{nombres\_responsables}$$

Sintaxis RelaX:
`pi nombre_donante (donantes) ∩ pi nombre_responsable (responsables_almacen)`
3. **Captura de RelaX (árbol y resultado):**

* Árbol: `![Árbol Consulta 2.3](evidencias/c2_3_relax_arbol.png)`
* Resultado: `![Resultado Consulta 2.3](evidencias/c2_3_relax_resultado.png)`

4. **SQL equivalente y comprobación en PostgreSQL:**
```sql
SELECT nombre_donante AS nombre
FROM donantes
INTERSECT
SELECT nombre_responsable AS nombre
FROM responsables_almacen;

Comprobación: Devuelve las mismas coincidencias en ambas relaciones (por ejemplo, `'Pedro'`).
Evidencia SQL: `![SQL Consulta 2.3](evidencias/c2_3_sql.png)`


### Consulta 3.1

1. **Pregunta del dominio:** ¿Cuáles son todas las combinaciones posibles entre los donantes tipo empresa y los responsables de almacén para asignar revisiones preliminares?
2. **Expresión en álgebra relacional:**

$$\text{empresas} \leftarrow \pi_{\text{id\_donante},\text{ nombre\_donante}}\left(\sigma_{\text{tipo\_donante} = \text{'DONANTE\_EMPRESA'}}(\text{donantes})\right)$$

$$\text{responsables} \leftarrow \pi_{\text{id\_responsable},\text{ nombre\_responsable}}(\text{responsables\_almacen})$$

$$\text{empresas} \times \text{responsables}$$

Sintaxis RelaX:
`pi id_donante, nombre_donante (sigma tipo_donante = 'DONANTE_EMPRESA' (donantes)) × pi id_responsable, nombre_responsable (responsables_almacen)`
3. **Captura de RelaX (árbol y resultado):**

* Árbol: `![Árbol Consulta 3.1](evidencias/c3_1_relax_arbol.png)`
* Resultado: `![Resultado Consulta 3.1](evidencias/c3_1_relax_resultado.png)`

4. **SQL equivalente y comprobación en PostgreSQL:**
```sql
SELECT d.id_donante, d.nombre_donante, r.id_responsable, r.nombre_responsable
FROM donantes d
CROSS JOIN responsables_almacen r
WHERE d.tipo_donante = 'DONANTE_EMPRESA';

```


Comprobación: Con 6 empresas y 12 responsables genera $6 \times 12 = 72$ pares. Casi nunca se usa solo en consultas reales porque empareja todas las filas sin una condición de enlace o regla de negocio válida, produciendo combinaciones irrelevantes.
Evidencia SQL: `![SQL Consulta 3.1](evidencias/c3_1_sql.png)`

---

### Consulta 4.1

1. **Pregunta del dominio:** ¿Qué folios y fechas de recepción corresponden a cada donante registrado?
2. **Expresión en álgebra relacional:**

$$\text{rec\_donantes} \leftarrow \text{recepciones} \bowtie \text{donantes}$$

$$\pi_{\text{folio},\text{ fecha\_recepcion},\text{ nombre\_donante},\text{ tipo\_donante}}(\text{rec\_donantes})$$

Sintaxis RelaX:
`pi folio, fecha_recepcion, nombre_donante, tipo_donante (recepciones ⋈ donantes)`
3. **Captura de RelaX (árbol y resultado):**

* Árbol: `![Árbol Consulta 4.1](evidencias/c4_1_relax_arbol.png)`
* Resultado: `![Resultado Consulta 4.1](evidencias/c4_1_relax_resultado.png)`

4. **SQL equivalente y comprobación en PostgreSQL:**
```sql
SELECT r.folio, r.fecha_recepcion, d.nombre_donante, d.tipo_donante
FROM recepciones r
NATURAL JOIN donantes d;

```


Comprobación: Empareja por el atributo común `id_donante`; se conservan las filas que tienen coincidencia en ambas tablas y se pierden (si hubiera) filas sin pareja en la otra relación.
Evidencia SQL: `![SQL Consulta 4.1](evidencias/c4_1_sql.png)`

---

### Consulta 4.2

1. **Pregunta del dominio:** ¿Qué recepciones tienen un `id_donante` mayor o igual que algún `id_responsable` registrado?
2. **Expresión en álgebra relacional:**

$$\text{cruce\_theta} \leftarrow \text{recepciones} \bowtie_{\text{id\_responsable} \le \text{id\_donante}} \text{responsables\_almacen}$$

$$\pi_{\text{folio},\text{ id\_donante},\text{ id\_responsable},\text{ nombre\_responsable}}(\text{cruce\_theta})$$

Sintaxis RelaX:
`pi folio, id_donante, id_responsable, nombre_responsable (recepciones ⋈[id_responsable <= id_donante] responsables_almacen)`
3. **Captura de RelaX (árbol y resultado):**

* Árbol: `![Árbol Consulta 4.2](evidencias/c4_2_relax_arbol.png)`
* Resultado: `![Resultado Consulta 4.2](evidencias/c4_2_relax_resultado.png)`

4. **SQL equivalente y comprobación en PostgreSQL:**
```sql
SELECT rec.folio, rec.id_donante, resp.id_responsable, resp.nombre_responsable
FROM recepciones rec
JOIN responsables_almacen resp
  ON resp.id_responsable <= rec.id_donante;

```


Comprobación: Al aplicar una condición de desigualdad ($\le$) en vez de igualdad, se conservan únicamente los pares que cumplen la desigualdad y se pierden los que no la satisfacen.
Evidencia SQL: `![SQL Consulta 4.2](evidencias/c4_2_sql.png)`

---

### Consulta 4.3

1. **Pregunta del dominio:** ¿Cuál es el listado de todos los donantes junto con los folios de recepción que hayan realizado, conservando donantes sin recepciones?
2. **Expresión en álgebra relacional:**

$$\text{donantes\_rec} \leftarrow \text{donantes} \mathbin{\text{⟕}} \text{recepciones}$$

$$\pi_{\text{id\_donante},\text{ nombre\_donante},\text{ folio}}(\text{donantes\_rec})$$

Sintaxis RelaX:
`pi id_donante, nombre_donante, folio (donantes ⟕ recepciones)`
3. **Captura de RelaX (árbol y resultado):**

* Árbol: `![Árbol Consulta 4.3](evidencias/c4_3_relax_arbol.png)`
* Resultado: `![Resultado Consulta 4.3](evidencias/c4_3_relax_resultado.png)`

4. **SQL equivalente y comprobación en PostgreSQL:**
```sql
SELECT d.id_donante, d.nombre_donante, r.folio
FROM donantes d
LEFT JOIN recepciones r
  ON d.id_donante = r.id_donante;

```

Comprobación: A diferencia de una reunión interna, la reunión externa izquierda conserva todas las filas de `donantes` (relación izquierda); si algún donante no tiene recepción en `recepciones`, se conserva con `null` en `folio`.
Evidencia SQL: `![SQL Consulta 4.3](evidencias/c4_3_sql.png)`

### Consulta 5.1

1. **Pregunta del dominio:** ¿Cuántos donantes hay registrados por cada `tipo_donante`?
2. **Expresión en álgebra relacional:**

$$\text{tipo\_donante} \gamma_{\text{count}(\text{id\_donante}) \rightarrow \text{total\_donantes}}(\text{donantes})$$

Sintaxis RelaX:
`tipo_donante gamma count(id_donante) -> total_donantes (donantes)`
3. **Captura de RelaX (árbol y resultado):**

* Árbol: `![Árbol Consulta 5.1](evidencias/c5_1_relax_arbol.png)`
* Resultado: `![Resultado Consulta 5.1](evidencias/c5_1_relax_resultado.png)`

4. **SQL equivalente y comprobación en PostgreSQL:**
```sql
SELECT tipo_donante, COUNT(id_donante) AS total_donantes
FROM donantes
GROUP BY tipo_donante;

```


Comprobación: Agrupa por `tipo_donante` y resume cada grupo con el conteo de registros (6 `DONANTE_EMPRESA` y 6 `DONANTE_PARTICULAR` en la muestra de 12 donantes).
Evidencia SQL: `![SQL Consulta 5.1](evidencias/c5_1_sql.png)`

---

### Consulta 5.2

1. **Pregunta del dominio:** ¿Cuántas recepciones se registraron en cada `fecha_recepcion`?
2. **Expresión en álgebra relacional:**

$$\text{fecha\_recepcion} \gamma_{\text{count}(\text{id\_recepcion}) \rightarrow \text{total\_recepciones}}(\text{recepciones})$$

Sintaxis RelaX:
`fecha_recepcion gamma count(id_recepcion) -> total_recepciones (recepciones)`
3. **Captura de RelaX (árbol y resultado):**

* Árbol: `![Árbol Consulta 5.2](evidencias/c5_2_relax_arbol.png)`
* Resultado: `![Resultado Consulta 5.2](evidencias/c5_2_relax_resultado.png)`

4. **SQL equivalente y comprobación en PostgreSQL:**
```sql
SELECT fecha_recepcion, COUNT(id_recepcion) AS total_recepciones
FROM recepciones
GROUP BY fecha_recepcion;

```


Comprobación: Resume la tabla `recepciones` por día mostrando cuántas recepciones ocurrieron en cada fecha.
Evidencia SQL: `![SQL Consulta 5.2](evidencias/c5_2_sql.png)`

---

### Consulta 6.1

1. **Pregunta del dominio:** ¿Qué donantes han participado en todas las fechas de recepción registradas en la muestra?
2. **Expresión en álgebra relacional:**

$$\text{R} \leftarrow \pi_{\text{id\_donante},\text{ fecha\_recepcion}}(\text{recepciones})$$

$$\text{S} \leftarrow \pi_{\text{fecha\_recepcion}}(\text{recepciones})$$

$$\text{R} \div \text{S}$$

Sintaxis RelaX:
`pi id_donante, fecha_recepcion (recepciones) ÷ pi fecha_recepcion (recepciones)`
3. **Captura de RelaX (árbol y resultado):**

* Árbol: `![Árbol Consulta 6.1](evidencias/c6_1_relax_arbol.png)`
* Resultado: `![Resultado Consulta 6.1](evidencias/c6_1_relax_resultado.png)`

4. **SQL equivalente y comprobación en PostgreSQL:**
```sql
SELECT d.id_donante
FROM donantes d
WHERE EXISTS (SELECT 1 FROM recepciones)
  AND NOT EXISTS (
    SELECT 1
    FROM recepciones r_todas
    WHERE NOT EXISTS (
      SELECT 1
      FROM recepciones r_don
      WHERE r_don.id_donante = d.id_donante
        AND r_don.fecha_recepcion = r_todas.fecha_recepcion
    )
  );

```


Comprobación: Evalúa qué `id_donante` cubre el conjunto completo de fechas de `recepciones` (si ningún donante abarca todas las fechas de la muestra, devuelve 0 filas de forma consistente en RelaX y PostgreSQL).
Evidencia SQL: `![SQL Consulta 6.1](evidencias/c6_1_sql.png)`

