# Normalización del esquema — Ejercicio 1.1: Pautas de diseño

## 1. Descripción por tabla («cada fila es...») y revisión contra las 4 pautas

* **`DONANTES`** (`id_donante` PK; `tipo_donante`, `nombre_donante`)
  * **Cada fila es:** Una persona física, empresa o institución registrada que entrega residuos o aparatos electrónicos al sistema.
  * **Semántica clara:** Cumple por que representa únicamente al sujeto donante.
  * **Sin anomalías:** Cumple para los atributos propios en `nombre_donante` y `tipo_donante` actúan como clave candidata alternativa, se evita repetir su identidad en cada entrega.
  * **Pocos nulos:** Cumple por que los datos de identificación del donante aplican a todos los registros.
  * **Sin tuplas espurias:** Cumple al separarse de `RECEPCIONES` y relacionarse por `id_donante`, no se generan combinaciones falsas.

* **`RECEPCIONES`** (`id_recepcion` PK; `id_donante` FK; `folio`, `fecha_recepcion`, `tipo_aparato`, `peso_kg`, `responsable_almacen`, `estado`)
  * **Cada fila es:** El registro de ingreso de una entrega de residuos electrónicos hecha por un donante en una fecha dada, identificada con un folio, peso reportado, responsable de almacén y estado.
  * **Semántica clara:** **Falla parcial.** Mezcla atributos propios del evento de recepción (`folio`, `fecha_recepcion`, `responsable_almacen`, `estado`) con atributos del objeto recibido (`tipo_aparato`, `peso_kg`). Si una misma abarca varios aparatos o distintos tipos, el modelo se queda corto o fuerza a resumirlos.
  * **Sin anomalías:** **Falla parcial.** Si un mismo `responsable_almacen` opera múltiples recepciones, su dato se repite en cada fila. Además, `peso_kg` aquí puede entrar en conflicto con la suma de `peso_kg` de sus `COMPONENTE`s.
  * **Pocos nulos:** Cumple si todos los campos son obligatorios al registrar la entrada puede haber nulos si algún dato se completa después.
  * **Sin tuplas espurias:** Cumple mientras cada recepción apunte a un `id_donante` válido.

* **`COMPONENTE`** (`id_recepcion` PK/FK, `id_componente` PK; `estado_funcional`, `peso_kg`, `tipo_componente`)
  * **Cada fila es:** Un componente o pieza identificada dentro de una recepción, con su estado funcional y peso.
  * **Semántica clara:** Cumple cuando describir el componente asociado a una recepción, aunque debe aclarar si `id_componente` es único globalmente o numerado por cada `id_recepcion`.
  * **Sin anomalías:** **Falla potencial.** Al repetir `peso_kg` tanto en `RECEPCIONES` y `COMPONENTE`, actualizar el peso de los componentes sin actualizar la recepción genera datos contradictorios.
  * **Pocos nulos:** Cumple si cada componente registrado tiene tipo, estado funcional y peso.
  * **Sin tuplas espurias:** Cumple si la clave y la referencia a `RECEPCIONES` están bien definidas.

* **`MATERIAL`** (`id_material` PK; `nombre_material`, `valormercado_kg`, `es_peligroso`)
  * **Cada fila es:** Un tipo de material recuperable o valorizable definido por su nombre, valor de mercado por kilogramo y condición de peligrosidad.
  * **Semántica clara:** Cumple por que define una sola entidad del catálogo de materiales.
  * **Sin anomalías:** Cumple por que centraliza `valormercado_kg` y `es_peligroso` para evitar repetirlos en cada componente o envío.
  * **Pocos nulos:** Cumple en todos los campos describen propiedades base del material.
  * **Sin tuplas espurias:** Cumple es una tabla catálogo referenciada por llave foránea.

* **`COMPONENTE_MATERIAL`** (`id_recepcion` PK/FK, `id_material` PK/FK, `id_componente` PK/FK)
  * **Cada fila es:** La vinculación entre un componente y un material presente en dicho componente.
  * **Semántica clara:** **Falla parcial.** Solo guarda las llaves de asociación y carece de un atributo que indique la proporción, cantidad o peso del material dentro del componente, lo que limita el significado operativo de la relación.
  * **Sin anomalías:** Al no tener atributos descriptivos propios, no hay redundancia de valores no clave, pero sí falta información propia del vínculo.
  * **Pocos nulos:** Cumple respecto a nulos, pero deja sin modelar un dato relevante del dominio.
  * **Sin tuplas espurias:** **Falla potencial.** Al tener `id_recepcion`, `id_material` e `id_componente` como columnas separadas en la PK/FK en lugar de respaldar de forma estricta la relación con el componente específico, debe cuidarse que no se registren combinaciones inconsistentes entre recepción y componente.

* **`PLANTA_TRATAMIENTO`** (`id_planta` PK; `nombre_planta`, `licencia_ambiental`, `contacto_telefono`)
  * **Cada fila es:** Una planta o instalación externa de reciclaje autorizada para recibir despachos, con su nombre, licencia ambiental y teléfono de contacto.
  * **Semántica clara:** Cumple ya que representa únicamente a la planta de tratamiento.
  * **Sin anomalías:** Cumple por los datos de contacto y licencia de la planta se mantienen en un solo lugar.
  * **Pocos nulos:** Cumple en los campos corresponden a datos básicos de la planta.
  * **Sin tuplas espurias:** Cumple ya que se enlaza por `id_planta` con `ENVIO_DESPACHO`.

* **`ENVIO_DESPACHO`** (`id_envio` PK; `id_planta` FK; `fecha_envio`, `codigo_manifiesto`)
  * **Cada fila es:** Un envío o despacho de materiales realizado hacia una planta de tratamiento en una fecha específica y amparado por un código de manifiesto.
  * **Semántica clara:** Cumple al modelar de forma clara el evento de envío hacia la planta.
  * **Sin anomalías:** Cumple en `fecha_envio`, `codigo_manifiesto` e `id_planta` se registran una sola vez por envío.
  * **Pocos nulos:** Cumple para cada despacho tiene fecha, manifiesto y planta destino.
  * **Sin tuplas espurias:** Cumple al referenciar `id_planta` en `PLANTA_TRATAMIENTO`.

* **`DETALLE_DESPACHO`** (`id_envio` PK/FK, `id_material` PK/FK; `cantidad_kg`)
  * **Cada fila es:** La cantidad en kilogramos de un material específico incluida dentro de un envío de despacho.
  * **Semántica clara:** Cumple al representar con precisión la línea de detalle entre envío y material.
  * **Sin anomalías:** Cumple en `cantidad_kg` depende exactamente de la combinación `(id_envio, id_material)` y no se repite innecesariamente.
  * **Pocos nulos:** Cumple en `cantidad_kg` aplica a cada renglón de material despachado.
  * **Sin tuplas espurias:** Cumple al unir `ENVIO_DESPACHO` y `MATERIAL` mediante sus claves.

## 2. Resumen de tablas que fallan y por qué

* **`RECEPCIONES`:** Falla en **semántica clara** Mezcla datos del evento de recepción con `tipo_aparato` y `peso_kg` del objeto recibido y en **sin anomalías** repite `responsable_almacen` en cada recepción y puede desalinearse respecto al peso total de los componentes.
* **`COMPONENTE_MATERIAL`:** Falla en **semántica clara** No registra cuánto material hay en el componente y presenta riesgo de **tuplas espurias / inconsistencia referencial** si las claves de recepción y componente no se validan en conjunto.
* **`COMPONENTE`:** Presenta riesgo de **anomalías** por duplicar información de peso `peso_kg` que también existe en `RECEPCIONES`.

## Ejercicio 1.2. Las dependencias funcionales

### 1. Conjunto F desde las reglas del negocio
* `DONANTES`: `id_donante -> tipo_donante, nombre_donante` y `tipo_donante, nombre_donante -> id_donante` Si el par tipo y nombre identifica unívocamente al donante.
* `RECEPCIONES`: `id_recepcion -> folio, fecha_recepcion, id_donante, tipo_aparato, peso_kg, responsable_almacen, estado` y `folio -> id_recepcion, fecha_recepcion, id_donante, tipo_aparato, peso_kg, responsable_almacen, estado`.
* `COMPONENTE`: `id_recepcion, id_componente -> tipo_componente, estado_funcional, peso_kg`.
* `MATERIAL`: `id_material -> nombre_material, valormercado_kg, es_peligroso`.
* `COMPONENTE_MATERIAL`: Sin DF adicionales entre atributos no clave; clave completa `{id_recepcion, id_componente, id_material}`.
* `PLANTA_TRATAMIENTO`: `id_planta -> nombre_planta, licencia_ambiental, contacto_telefono`.
* `ENVIO_DESPACHO`: `id_envio -> fecha_envio, codigo_manifiesto, id_planta` y `codigo_manifiesto -> id_envio`.
* `DETALLE_DESPACHO`: `id_envio, id_material -> cantidad_kg`.

### 2. Cierres de atributos y claves candidatas
* `DONANTES`: `({id_donante})+` y `({tipo_donante, nombre_donante})+` cubren todos los atributos por que son claves candidatas.
* `RECEPCIONES`: `({id_recepcion})+` y `({folio})+` cubren todos los atributos en ambas son claves candidatas.
* `COMPONENTE`: `({id_recepcion, id_componente})+` cubre toda la tabla y ningún subconjunto propio alcanza todos los atributos; es clave candidata.
* `MATERIAL`: `({id_material})+` cubre todos sus atributos ya que es clave candidata.
* `PLANTA_TRATAMIENTO`: `({id_planta})+` cubre todos sus atributos por que es clave candidata.
* `ENVIO_DESPACHO`: `({id_envio})+` y `({codigo_manifiesto})+` cubren todos los atributos en ambas son claves candidatas.
* `DETALLE_DESPACHO`: `({id_envio, id_material})+` cubre `cantidad_kg`; es clave candidata.
* `COMPONENTE_MATERIAL`: `{id_recepcion, id_componente, id_material}` es la clave candidata.

### 3. Reducción a conjunto mínimo
* Separar lados derechos simples.
* Comprobar que al quitar un atributo de un determinante compuesto como `id_recepcion` o `id_componente` en `COMPONENTE`, su cierre con las demás DF no alcance el lado derecho entonces, no sobra.
* Quitar temporalmente una DF y revisar si el cierre del lado izquierdo con el resto sigue alcanzando el lado derecho, solo se elimina si ya se deriva sin ella.

### 4. Equivalencia con otro equipo
* Conjunto G recibido:
  * `Persona`: `Identificador -> PrimerNombre, SegundoNombre, ApellidoPaterno, ApellidoMaterno, TipoPersona`
  * `Cliente`: `Identificador -> Identificador`
  * `Empleado`: `Identificador -> Puesto`
  * `Proveedores`: `Identificador -> Calle, Ciudad, Num_Calle`
  * `PersonaTeléfono`: `Identificador, Teléfono -> Identificador, Teléfono`
  * `ClienteCorreo`: `Identificador, Correo -> Identificador, Correo`
  * `ProveedorCorreo`: `Identificador, Correo -> Identificador, Correo`
  * `Productos`: `Cod_Barra -> Nombre, Marca, Precio`
  * `Categoria`: `Identificador -> Nombre`
  * `Inventario`: `Cod_Barra, Fecha_Actu -> Cantidad`
  * `Surtir`: `Cod_Barra, Identificador -> Cod_Barra, Identificador`
  * `Venta`: `Ticket -> Identificador_cliente, Identificador_empleado, Total, Dia, Mes, Año, Empleadoventas` y `Identificador_empleado -> Empleadoventas`
  * `Incluir`: `Ticket, Cod_Barra -> Ticket, Cod_Barra`
* Conclusión de equivalencia: F y G no son equivalentes sobre el mismo esquema porque G pertenece a otro dominio (ventas, productos e inventario) con atributos y relaciones distintos a los del sistema de e-waste de F.

## Ejercicio 1.3. Las formas normales

### 1. Forma normal actual de cada tabla
* `donantes`: está en BCNF y por tanto en 3FN, 2FN y 1FN, ya que toda DF no trivial parte de una clave candidata.
* `recepciones` con `responsable_almacen`: está en 2FN, pero no en 3FN ni en BCNF, por la dependencia transitiva/repetitiva asociada a `responsable_almacen`.
* Resto de tablas (`COMPONENTE`, `MATERIAL`, `COMPONENTE_MATERIAL`, `PLANTA_TRATAMIENTO`, `ENVIO_DESPACHO`, `DETALLE_DESPACHO`): cumplen 1FN, las tablas de catálogo con clave simple cumplen 2FN y 3FN/BCNF bajo sus DF declaradas, y las tablas de asociación cumplen 2FN y 3FN/BCNF mientras sus atributos dependan de la clave completa y no entre sí.

### 2. Normalización a 3FN y comprobación de BCNF
* Se separa `responsable_almacen` de `recepciones` hacia `responsables_almacen(id_responsable, nombre_responsable)` y se deja `id_responsable` como clave foránea en `recepciones`.
* Con ello, las DF no triviales quedan determinadas por claves candidatas, alcanzando 3FN y BCNF en las tablas migradas.

### 3. Reunión sin pérdida y preservación de dependencias
* Al descomponer `recepciones` en la tabla de recepciones (con `id_responsable`) y `responsables_almacen`, su intersección es `{id_responsable}`, que es clave de `responsables_almacen`; por la prueba de atributos comunes, la reunión natural no pierde filas ni genera tuplas espurias y preserva las dependencias.

### 4. Migración sobre la base poblada
* Implementada en `003_normalizar_responsables.sql`, moviendo los responsables existentes (`Carlos Mendoza` y `Ana Ramírez`) a `responsables_almacen` y actualizando `recepciones` sin volver a cargar los datos a mano.
EOF

# Almacén dimensional y formas normales — Ejercicio 1.4

## 1. Forma normal de cada dimensión del almacén asignado

* **`dim_tiempo` (`año`, `mes`, `día`, `trimestre`):** Cumple **1FN** y **2FN** con su llave sustituta o clave de fecha como determinante. Si el atributo `trimestre` se deriva funcionalmente del `mes` dentro de la dimensión, presenta una dependencia transitiva (`id_tiempo -> mes -> trimestre`), por lo que en ese escenario estaría en **2FN** y **no en 3FN** ni en BCNF; si se trata cada columna como atributo descriptivo directo de la clave temporal sin dependencias entre atributos no clave, se mantiene en **3FN/BCNF**.
* **`dim_planta` (`nombre_planta`, `región`, `capacidad`):** Cumple **1FN** y **2FN**. Si la `región` queda determinada por la ubicación o identificador de la planta dentro de la dimensión sin dependencias entre atributos no clave, opera en **3FN/BCNF**; si `región` depende a su vez de otro atributo descriptivo no clave por ejemplo, zona o entidad administrativa, conservaría una dependencia transitiva que la deja en **2FN**.
* **`dim_donante` (`tipo_donante`, `categoría`):** Cumple **1FN** y **2FN**. Si `categoría` es un atributo descriptivo directo asociado a la clave del donante sin otras dependencias internas, cumple **3FN/BCNF**; si en la carga `categoría` queda determinada de manera transitiva por `tipo_donante` o por otro atributo no clave, se mantiene desnormalizada en **2FN**.
* **`dim_material` (`tipo_material`, `nivel_toxicidad`):** Cumple **1FN** y **2FN**. Si `nivel_toxicidad` se asocia directamente al registro dimensional sin cadenas transitivas entre columnas no clave, está en **3FN/BCNF**; si `nivel_toxicidad` es una propiedad intrínseca determinada por `tipo_material` o por el catálogo base, conserva una dependencia transitiva que la deja en **2FN**.

## 2. Dependencia transitiva conservada y qué gana el almacén

En un diseño dimensional desnormalizado a propósito como el modelo estrella con `hechos_donaciones` y las dimensiones `dim_tiempo`, `dim_planta`, `dim_donante` y `dim_material`, se conservan dependencias transitivas dentro de las dimensione, jerarquías de calendario, agrupaciones geográficas o de capacidad en `dim_planta`, clasificaciones de `dim_donante` o atributos de clasificación/riesgo como `tipo_material -> nivel_toxicidad` en `dim_material` en lugar de fragmentar cada nivel en múltiples tablas en copo de nieve.

Al conservar estas dependencias en la dimensión, el almacén gana **rapidez y simplicidad en consultas analíticas y reportes OLAP/BI**, ya que se evitan múltiples `JOIN` adicionales entre tablas de hechos y dimensiones, se facilita filtrar y agrupar por atributos descriptivos como trimestre, región o nivel de toxicidad en una sola pasada y se simplifica la lectura del esquema para análisis multidimensional.

## 3. Cuándo desnormalizar y qué vigilar

Conviene desnormalizar cuando la carga de lectura analítica, los reportes agregados o la latencia de consultas con muchos `JOIN` pesan más que el costo de mantener datos redundantes, o cuando se requiere una foto descriptiva estable para análisis histórico sin depender de uniones complejas en tiempo de consulta. Si aplicara este enfoque en e-waste (`donantes`, `recepciones`, `componente`, `material`, `planta_tratamiento`, `envio_despacho`, `detalle_despacho`), tendría que vigilar estrictamente las **anomalías de actualización e inserción** por ejemplo, que un cambio en `valormercado_kg`, `es_peligroso`, `responsable_almacen` o `peso_kg` no quede desincronizado entre tablas o copias, asegurar procesos ETL idempotentes que mantengan la coherencia de los datos y validar de forma explícita las relaciones para evitar cifras contradictorias o registros huérfanos en los reportes.