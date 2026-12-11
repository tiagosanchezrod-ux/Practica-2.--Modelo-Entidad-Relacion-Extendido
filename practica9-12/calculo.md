# Parte 1. Cálculo relacional

## Ejercicio 1.1. Consultas en cálculo de tuplas

### 1. Donantes que han registrado al menos una recepción de equipo (con `EXISTS`)
* **Pregunta del dominio:** ¿Qué donantes han realizado al menos una recepción de equipo?
* **Expresión en cálculo de tuplas (TRC):**
```text
{ d.id_donante, d.nombre_donante | donantes (d) and
  exists r (recepciones (r) and r.id_donante = d.id_donante) }
```
* **SQL equivalente:**
```sql
SELECT DISTINCT d.id_donante, d.nombre_donante
FROM donantes d
WHERE EXISTS (
    SELECT 1
    FROM recepciones r
    WHERE r.id_donante = d.id_donante
);
```

---

### 2. Responsables de almacén asignados a todas las recepciones (con `NOT EXISTS` / doble negación)
- **Pregunta del dominio:** ¿Qué responsables de almacén han atendido todas las recepciones registradas?
* **Expresión en cálculo de tuplas (TRC):**
```text
{ a.id_responsable, a.nombre_responsable | responsables_almacen (a) and
  not exists r (recepciones (r) and
    not exists r2 (recepciones (r2) and
      r2.id_recepcion = r.id_recepcion and r2.id_responsable = a.id_responsable)) }
```
* **SQL equivalente:**
```sql
SELECT a.id_responsable, a.nombre_responsable
FROM responsables_almacen a
WHERE NOT EXISTS (
    SELECT 1
    FROM recepciones r
    WHERE NOT EXISTS (
        SELECT 1
        FROM recepciones r2
        WHERE r2.id_recepcion = r.id_recepcion
          AND r2.id_responsable = a.id_responsable
    )
);
```

---

### 3. Donantes registrados de tipo empresa
- **Pregunta del dominio:** ¿Qué donantes están clasificados bajo el tipo `DONANTE_EMPRESA`?
* **Expresión en cálculo de tuplas (TRC):**
```text
{ d.id_donante, d.nombre_donante, d.tipo_donante | donantes (d) and
  d.tipo_donante = 'DONANTE_EMPRESA' }
```
* **SQL equivalente:**
```sql
SELECT id_donante, nombre_donante, tipo_donante
FROM donantes
WHERE tipo_donante = 'DONANTE_EMPRESA';
```

---

### 4. Recepciones en desensamble con peso igual o superior a 100 kg
- **Pregunta del dominio:** ¿Qué recepciones en estado `'En Desensamble'` tienen un peso de al menos 100 kg?
* **Expresión en cálculo de tuplas (TRC):**
```text
{ r.folio, r.tipo_aparato, r.peso_kg | recepciones (r) and
  r.peso_kg >= 100 and r.estado = 'En Desensamble' }
```
* **SQL equivalente:**
```sql
SELECT folio, tipo_aparato, peso_kg
FROM recepciones
WHERE peso_kg >= 100
  AND estado = 'En Desensamble';
```


---

### 5. Detalle de recepciones con su donante y responsable asignado
- **Pregunta del dominio:** ¿Cuál es el folio de cada recepción junto con el nombre de su donante y el responsable de almacén asignado?
* **Expresión en cálculo de tuplas (TRC):**
```text
{ r.folio, d.nombre_donante, a.nombre_responsable | recepciones (r) and
  donantes (d) and responsables_almacen (a) and
  r.id_donante = d.id_donante and r.id_responsable = a.id_responsable }
```
* **SQL equivalente:**
```sql
SELECT r.folio, d.nombre_donante, a.nombre_responsable
FROM recepciones r
JOIN donantes d ON r.id_donante = d.id_donante
JOIN responsables_almacen a ON r.id_responsable = a.id_responsable;
```

---

## Ejercicio 1.2. Cálculo relacional de dominios (DRC)

### Consulta seleccionada (Consulta 1)
Obtener el identificador y el nombre de los donantes que han registrado al menos una recepción de residuos electrónicos.

### Expresión en Cálculo Relacional de Tuplas (TRC)

{ d.id_donante, d.nombre_donante |
  d in donantes and
  exists r (r in recepciones and r.id_donante = d.id_donante)
}

Expresión equivalente en Cálculo Relacional de Dominios (DRC)

Según el esquema normalizado:

donantes(id_donante, tipo_donante, nombre_donante)

recepciones(id_recepcion, folio, fecha_recepcion, id_donante, tipo_aparato, peso_kg, estado, id_responsable)

La consulta formulada sobre dominios de atributos queda:

{ <id_d, nombre> | exists tipo (
    donantes(id_d, tipo, nombre) and
    exists id_r, folio, fecha, id_don_r, aparato, peso, estado, id_resp (
      recepciones(id_r, folio, fecha, id_don_r, aparato, peso, estado, id_resp) and
      id_don_r = id_d
    )
  ) }

Análisis de variables

Variables libres: En TRC se proyectan los atributos mediante las variables de tupla d.id_donante y d.nombre_donante. En DRC se proyecta directamente la tupla de valores de dominio <id_d, nombre>, donde id_d y nombre son las únicas variables libres de la fórmula.

Variables ligadas: En TRC basta con declarar dos variables de tupla d sobre donantes y r sobre recepciones. En cambio, en DRC es necesario declarar explícitamente variables individuales para cada atributo restante de ambas relaciones tipo para donantes, y id_r, folio, fecha, id_don_r, aparato, peso, estado, id_resp para recepciones y ligarlas mediante cuantificadores existenciales para indicar que existen valores válidos en esas columnas sin proyectarlos en la salida.

Comparación de claridad

Resulta más claro y práctico el Cálculo Relacional de Tuplas, ya que permite referirse a cada fila completa mediante una sola variable d o r y acceder únicamente a los campos relevantes usando notación de punto (d.id_donante, r.id_donante).

En el Cálculo Relacional de Dominios, aunque se vuelve explícita la posición y el dominio de cada atributo, la consulta crece considerablemente en longitud y es más propensa a errores de posición cuando las tablas tienen muchos atributos.

## Ejercicio 1.3. Una pregunta en tres lenguajes (División)

**Pregunta:** ¿Qué donantes han entregado residuos a **todos** los responsables de almacén registrados?

* **Álgebra relacional:**
```text
π id_donante, nombre_donante (
  donantes ⋈ (π id_donante, id_responsable (recepciones) ÷ π id_responsable (responsables_almacen))
)
```

* **Cálculo de tuplas:**
```text
{ d.id_donante, d.nombre_donante |
  d in donantes and
  not exists a (
    a in responsables_almacen and
    not exists r (
      r in recepciones and
      r.id_donante = d.id_donante and
      r.id_responsable = a.id_responsable
    )
  )
}
```

* **SQL:**
```sql
SELECT d.id_donante, d.nombre_donante
FROM donantes d
WHERE NOT EXISTS (
    SELECT 1
    FROM responsables_almacen a
    WHERE NOT EXISTS (
        SELECT 1
        FROM recepciones r
        WHERE r.id_donante = d.id_donante
          AND r.id_responsable = a.id_responsable
    )
);
```

- **¿Cuál dice cómo obtenerlo y cuáles dicen solo qué se quiere?**
  El **álgebra relacional** y el plan de ejecución de SQL describe cómo ir construyendo el resultado mediante operadores proyecciones, reunión y división, mientras que el **cálculo relacional** y la forma declarativa de **SQL** especifican qué condición debe cumplir el conjunto resultado sin fijar el orden de ejecución.


---

## Evidencias y capturas

Todas las capturas de ejecución en RelaX (TRC) y las comprobaciones en SQL (PostgreSQL) correspondientes a las consultas 1 a 5, al ejercicio 1.2 y al ejercicio 1.3 se encuentran organizadas por número de consulta en el siguiente documento del repositorio:

* [Ver documento de evidencias y capturas (PDF)](Capturas relax.pdf)
* [Ver documento de evidencias y capturas (PDF)](Consulta SQL.pdf)
