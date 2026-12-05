# 3. Documento de Normalización hasta 3FN — Sistema de Gestión de Transporte (Equipo 7)

La normalización garantiza que la base de datos elimine redundancias innecesarias y prevenga **anomalías de inserción, actualización y eliminación**. A continuación se demuestra formalmente cómo el modelo de 10 tablas cumple con **1FN, 2FN y 3FN**.

---

## 3.1 Primera Forma Normal (1FN)
**Criterio:** Todos los atributos contienen valores atómicos (indivisibles), no existen grupos repetitivos ni arreglos de valores en una misma columna, y cada tabla cuenta con una Clave Primaria (PK) definida.

### Decisiones aplicadas para cumplir 1FN:
1. **Nombres desglosados en atributos atómicos:** En `conductor` y `pasajero`, en lugar de un campo compuesto `nombre_completo`, se separaron los atributos `nombre`, `apellido_paterno` y `apellido_materno`, facilitando búsquedas y ordenamientos exactos sin parseo de cadenas.
2. **Eliminación de grupos repetitivos de paradas en `ruta`:** En un diseño no normalizado, una ruta podría haber tenido columnas `parada_1`, `parada_2`, ..., `parada_5` o una lista separada por comas (`"Mérida, Kantunil, Valladolid"`). En nuestro diseño, las paradas de una ruta se almacenan como filas atómicas en la tabla asociativa `ruta_parada`.
3. **Eliminación de listas de asientos por reservación:** Cada asiento reservado corresponde a una fila individual en `reservacion` con su `numero_asiento` atómico, evitando cadenas como `"1,2,3"`.
4. **Claves primarias en todas las tablas:** Cada una de las 10 tablas posee una PK explícita (simple `AUTO_INCREMENT` o compuesta `(id_ruta, id_parada)` en `ruta_parada`).

---

## 3.2 Segunda Forma Normal (2FN)
**Criterio:** La tabla está en 1FN y todo atributo no clave depende funcionalmente de forma **completa** de toda la clave primaria (sin dependencias parciales en tablas con PK compuesta).

### Análisis por tipo de PK:
1. **Tablas con clave primaria simple (9 tablas):** `ciudad`, `parada`, `ruta`, `vehiculo`, `conductor`, `viaje`, `pasajero`, `reservacion`, `pago`.
   - Al tener una PK de un solo atributo, es matemáticamente imposible que exista una dependencia parcial. Todas cumplen 2FN automáticamente.
2. **Tabla con clave primaria compuesta:** `ruta_parada` con `PK = (id_ruta, id_parada)`.
   - Sus atributos no clave son: `numero_secuencia`, `tiempo_desde_origen_min` y `distancia_desde_origen_km`.
   - **¿Dependen de toda la clave?**
     - Si dependieran solo de `id_parada`, entonces la Terminal de Autobuses Valladolid tendría siempre la misma secuencia y la misma distancia desde el origen en todas las rutas — lo cual es **falso** (en `RUT-01` es la parada 3 a 160 km, mientras que en otra ruta local hacia el oriente podría ser la parada 1 a 0 km).
     - Si dependieran solo de `id_ruta`, no identificarían a qué parada corresponde cada tiempo o kilómetro.
     - Por lo tanto, `numero_secuencia`, `tiempo_desde_origen_min` y `distancia_desde_origen_km` dependen funcionalmente de la combinación completa `(id_ruta, id_parada)`. **Cumple 2FN.**
   - *Nota adicional:* El nombre de la parada (`nombre_parada`) y su dirección NO se almacenan en `ruta_parada`, porque dependerían únicamente de `id_parada` (dependencia parcial). Permanecen en `parada`.

---

## 3.3 Tercera Forma Normal (3FN)
**Criterio:** La tabla está en 2FN y ningún atributo no clave depende transitivamente de la clave primaria (es decir, no hay dependencias funcionales entre atributos no clave: $PK \rightarrow A \rightarrow B$).

### Verificación detallada tabla por tabla:

| Tabla | Dependencias funcionales | ¿Cumple 3FN? y justificación |
| :--- | :--- | :--- |
| **`ciudad`** | `id_ciudad -> {nombre_ciudad, estado_entidad}` | **Sí.** Se omitió un atributo `pais` para evitar una posible dependencia transitiva `estado_entidad -> pais`. |
| **`parada`** | `id_parada -> {id_ciudad, nombre_parada, tipo_parada, direccion, activo}` | **Sí.** Al extraer `ciudad` como tabla aparte, `parada` no almacena `nombre_ciudad` ni `estado_entidad`, evitando la dependencia transitiva `id_parada -> id_ciudad -> nombre_ciudad, estado_entidad`. |
| **`ruta`** | `id_ruta -> {codigo_ruta, nombre_ruta, distancia_total_km, duracion_estimada_min, tarifa_base, activa}` | **Sí.** Todos los atributos describen directamente a la ruta. Los datos de sus paradas viven en `ruta_parada`. |
| **`ruta_parada`** | `(id_ruta, id_parada) -> {numero_secuencia, tiempo_desde_origen_min, distancia_desde_origen_km}` | **Sí.** Ningún atributo no clave determina a otro; aunque tiempo y distancia se correlacionan físicamente, un tramo en autopista vs sierra tiene distinta velocidad promedio, por lo que no existe determinación funcional entre ellos. |
| **`vehiculo`** | `id_vehiculo -> {numero_economico, placa, marca, modelo, anio, tipo_unidad, capacidad_pasajeros, estado_vehiculo}` | **Sí.** Cada unidad física puede tener una configuración de asientos particular (ej. versión ejecutiva vs estándar sobre un mismo chasis/modelo), por lo que `capacidad_pasajeros` depende directamente de `id_vehiculo` y no transitivamente de `(marca, modelo)`. |
| **`conductor`** | `id_conductor -> {numero_licencia, nombre, apellido_paterno, apellido_materno, telefono, email, fecha_contratacion, fecha_vencimiento_licencia, estado_conductor}` | **Sí.** Todos los atributos son propios del operador y no dependen entre sí. |
| **`viaje`** | `id_viaje -> {id_ruta, id_vehiculo, id_conductor, fecha_hora_salida, fecha_hora_llegada_estimada, tarifa_viaje, estado_viaje, observaciones}` | **Sí.** No se almacenan datos redundantes de ruta, vehículo ni conductor (como capacidad o nombre del chofer). `tarifa_viaje` representa la tarifa específica fijada para esa corrida (puede diferir de `ruta.tarifa_base` por temporada o servicio expreso), por lo que depende de `id_viaje`. |
| **`pasajero`** | `id_pasajero -> {documento_identidad, nombre, apellido_paterno, apellido_materno, telefono, email, fecha_nacimiento, fecha_registro}` | **Sí.** Todos los atributos dependen directamente de `id_pasajero`. |
| **`reservacion`** | `id_reservacion -> {codigo_reservacion, id_viaje, id_pasajero, numero_asiento, precio_aplicado, estado_reservacion, fecha_reservacion}` | **Sí.** No se almacena el nombre del pasajero ni los datos del viaje. `precio_aplicado` congela el importe real pactado en el momento de la compra (puede incluir descuentos o diferir de cambios posteriores en `tarifa_viaje`), por lo que depende funcionalmente de `id_reservacion`. |
| **`pago`** | `id_pago -> {id_reservacion, fecha_pago, monto, metodo_pago, referencia_pago, estado_pago}` | **Sí.** Todos los atributos describen el movimiento financiero de ese pago específico. |

---

## 3.4 Anomalías Evitadas gracias a la Normalización

1. **Anomalía de inserción evitada:**
   - Gracias a la tabla `ciudad`, se puede registrar una ciudad nueva antes de dar de alta sus paradas.
   - Gracias a `parada`, se pueden dar de alta nuevas terminales antes de asignarlas a alguna ruta en `ruta_parada`.
   - Gracias a `vehiculo` y `conductor`, se pueden registrar nuevos recursos antes de programarles un viaje.
2. **Anomalía de actualización evitada:**
   - Si cambia la dirección de la *Terminal Central del Norte*, solo se actualiza una fila en `parada` (en lugar de actualizarla en 4 rutas distintas).
   - Si se corrige el nombre de una ciudad, solo se modifica una fila en `ciudad` y no decenas de paradas.
   - Si cambia el teléfono de un conductor o pasajero, solo se actualiza su único registro maestro.
3. **Anomalía de eliminación evitada:**
   - Si se cancela o elimina una reservación en pruebas, no se pierden los datos del pasajero (`pasajero`) ni del viaje (`viaje`).
   - Si se elimina una relación en `ruta_parada`, la parada sigue existiendo en el catálogo `parada` para otras rutas.
