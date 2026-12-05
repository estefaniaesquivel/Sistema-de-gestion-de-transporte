# 6. Respuestas a las Preguntas Sugeridas para la Defensa Oral (Equipo 7)

Este documento prepara a cada integrante del equipo para responder con precisión técnica las **12 preguntas sugeridas** de la guía del proyecto, aplicadas específicamente al **Sistema de Gestión de Transporte**.

---

### 1. ¿Por qué se creó esta entidad?
*(Ejemplos clave para responder según la tabla por la que pregunte el docente)*
- **`ciudad`:** Se creó para normalizar en 3FN la ubicación geográfica de las paradas. Si `nombre_ciudad` y `estado_entidad` estuvieran dentro de `parada`, existiría una dependencia transitiva (`id_parada -> ciudad -> estado`) y redundancia al repetir el nombre de la ciudad y estado en múltiples terminales de una misma ciudad.
- **`ruta_parada`:** Se creó porque entre `ruta` y `parada` existe una relación `N:M` y además es necesario guardar atributos propios de la asociación, como `numero_secuencia` (el orden exacto de la parada en esa ruta), `tiempo_desde_origen_min` y `distancia_desde_origen_km`.
- **`viaje`:** Separa la definición comercial abstracta (`ruta`) de cada salida física programada en fecha y hora con un `vehiculo` y `conductor` específicos. Permite conservar historial operativo y tarifas aplicadas por salida.
- **`reservacion`:** Resuelve la relación `N:M` entre `pasajero` y `viaje`, permitiendo registrar el `numero_asiento`, el estado del boleto y el `precio_aplicado` histórico.
- **`pago`:** Permite separar la obligación comercial (`reservacion`) de las transacciones financieras (`pago`), registrando método de pago, referencia, fecha y reembolsos sin mezclar atributos contables dentro de la reservación.

---

### 2. ¿Qué regla de negocio representa esta relación?
- **`ruta` 1:N `viaje`:** Una ruta comercial puede operarse en múltiples corridas o salidas a lo largo del tiempo, pero cada viaje pertenece exactamente a una ruta definida.
- **`vehiculo` 1:N `viaje` y `conductor` 1:N `viaje`:** Un vehículo y un conductor pueden participar en muchos viajes históricos, pero cada viaje tiene exactamente un vehículo y un conductor responsable (complementado con triggers para que sus horarios no se traslapen en viajes activos).
- **`ruta` N:M `parada` (vía `ruta_parada`):** Una ruta recorre múltiples paradas en un orden específico, y una misma parada (por ejemplo, la *Terminal de Autobuses Valladolid* o el *Parador Kantunil*) puede formar parte de varias rutas distintas.
- **`pasajero` N:M `viaje` (vía `reservacion`):** Un pasajero puede viajar en múltiples salidas, y un viaje transporta a múltiples pasajeros hasta el límite de `vehiculo.capacidad_pasajeros`.
- **`reservacion` 1:N `pago`:** Una reservación puede tener cero pagos (si aún está `PENDIENTE`), un pago aprobado, o múltiples registros (ej. un pago y posteriormente un reembolso/ajuste).

---

### 3. ¿Por qué la cardinalidad es 1:N o N:M?
- **Ejemplo `1:N` (`vehiculo` a `viaje`):** Un autobús físico realiza decenas o cientos de viajes durante su vida útil (`N` viajes), pero un viaje individual no puede dividirse entre dos autobuses bajo el mismo registro de salida (`1` vehículo por viaje). Por eso es `1:N`.
- **Ejemplo `N:M` (`ruta` a `parada`):** Una ruta como *Mérida CAME - Cancún Centro* pasa por 4 paradas (`1` ruta -> `N` paradas), y al mismo tiempo la *Terminal CAME Mérida* es punto de partida de 3 rutas distintas (`1` parada -> `M` rutas). Al haber multiplicidad en ambos sentidos, la relación es `N:M`.

---

### 4. ¿Cómo se resolvió una relación N:M?
En el modelo relacional **no existen relaciones `N:M` directas entre dos tablas**, por lo que ambas relaciones `N:M` se resolvieron creando **tablas asociativas (puente)** con dos claves foráneas:
1. **`ruta` N:M `parada` -> `ruta_parada`:** Contiene `id_ruta` (FK a `ruta`) e `id_parada` (FK a `parada`) formando una PK compuesta `(id_ruta, id_parada)`, más la restricción `UNIQUE (id_ruta, numero_secuencia)` para evitar dos paradas en el mismo orden dentro de una ruta.
2. **`pasajero` N:M `viaje` -> `reservacion`:** Contiene `id_viaje` (FK a `viaje`) e `id_pasajero` (FK a `pasajero`), más su PK propia `id_reservacion` (que permite identificar cada boleto/asiento y asociarle pagos, así como volver a reservar si una reservación previa fue cancelada).

---

### 5. ¿Cuál es la PK y por qué?
- En la mayoría de las tablas (`ciudad`, `parada`, `ruta`, `vehiculo`, `conductor`, `viaje`, `pasajero`, `reservacion`, `pago`) se usó una **clave primaria subrogada entera (`INT UNSIGNED AUTO_INCREMENT`)** porque:
  1. Ocupa solo 4 bytes, haciendo más rápidos los `JOIN` y más compactos los índices secundarios en InnoDB.
  2. Es inmutable: si un pasajero corrige su documento de identidad o un vehículo cambia de placas, no hay que actualizar claves primarias propagadas en tablas hijas (las claves naturales como `placa`, `numero_licencia`, `codigo_ruta` o `documento_identidad` se protegen con restricciones `UNIQUE`).
- En **`ruta_parada`** se usó una **clave primaria compuesta natural `(id_ruta, id_parada)`** porque la fila representa precisamente la pertenencia única de una parada a una ruta (no tiene sentido repetir la misma parada dos veces en la misma ruta) y no tiene tablas hijas que la referencien.

---

### 6. ¿Qué anomalía se evita con la normalización?
- **Anomalía de actualización:** Si `nombre_ciudad` y `estado_entidad` estuvieran dentro de `parada`, o si `nombre_ruta` estuviera repetido en `viaje`, corregir un nombre obligaría a modificar cientos de filas; con la normalización basta actualizar **una sola fila** en `ciudad` o `ruta`.
- **Anomalía de inserción:** Al separar `parada` de `ruta_parada` y `vehiculo` de `viaje`, se puede registrar un autobús nuevo o una terminal nueva antes de que tengan un viaje o ruta asignados.
- **Anomalía de eliminación:** Al separar `pasajero` de `reservacion` y `viaje`, eliminar o cancelar una reservación no borra la información del pasajero ni la del viaje.

---

### 7. ¿Por qué el modelo cumple 3FN?
Porque cumple progresivamente las tres formas normales:
1. **1FN:** Todas las columnas son atómicas (por ejemplo, nombres separados en `nombre`, `apellido_paterno`, `apellido_materno`; paradas en filas separadas en `ruta_parada`) y todas las tablas tienen PK.
2. **2FN:** En tablas con PK simple no puede haber dependencias parciales; y en la única tabla con PK compuesta (`ruta_parada`), sus atributos (`numero_secuencia`, `tiempo_desde_origen_min`, `distancia_desde_origen_km`) dependen de la pareja completa `(id_ruta, id_parada)`.
3. **3FN:** Ningún atributo no clave determina funcionalmente a otro atributo no clave. Se evitó la dependencia transitiva en `parada` extrayendo `ciudad`, y en `viaje` y `reservacion` solo se almacenan las FKs hacia sus catálogos junto con los valores históricos propios de la transacción (`tarifa_viaje`, `precio_aplicado`).

---

### 8. ¿Qué garantiza esta FK o restricción?
- **Claves Foráneas (`FK`):** Garantizan la **integridad referencial**: no puede existir un `viaje` con un `id_ruta`, `id_vehiculo` o `id_conductor` inexistente, ni una `reservacion` huérfana sin `viaje` o `pasajero`.
- **Restricciones `UNIQUE`:** Evitan duplicados lógicos como dos vehículos con la misma `placa` o `numero_economico`, dos rutas con el mismo `codigo_ruta`, o dos paradas en el mismo `numero_secuencia` dentro de una ruta (`uk_ruta_secuencia`).
- **Restricciones `CHECK` y `ENUM`:** Validan dominios de negocio directamente en el motor: tarifas positivas (`tarifa_base > 0`), horarios coherentes (`fecha_hora_llegada_estimada > fecha_hora_salida`), capacidades válidas (`1..80`) y estados permitidos.
- **Triggers (`BEFORE INSERT` / `BEFORE UPDATE`):** Garantizan reglas complejas entre tablas que un `CHECK` simple no puede expresar: no traslape de horarios para vehículos y conductores, recursos en estado `ACTIVO`, y límite de `capacidad_pasajeros` junto con unicidad de asiento activo.

---

### 9. ¿Qué ocurre al eliminar un registro relacionado?
Depende de la política definida en cada FK:
- **En todas las relaciones operativas e históricas (`viaje`, `reservacion`, `pago`, `parada` en `ruta_parada` y `ciudad` en `parada`) se configuró `ON DELETE RESTRICT`:** Si se intenta ejecutar `DELETE` sobre una ruta que tiene viajes, un vehículo que tiene viajes, un pasajero con reservaciones o una reservación con pagos, **MySQL bloquea la eliminación** (Error `1451`) para proteger la integridad histórica y contable.
- **En `ruta -> ruta_parada` se configuró `ON DELETE CASCADE`:** Si se elimina una ruta recién creada que aún no tiene viajes, sus asociaciones de secuencia en `ruta_parada` se limpian automáticamente; pero si la ruta ya tiene al menos un viaje, `fk_viaje_ruta` (`ON DELETE RESTRICT`) bloqueará el borrado desde la raíz.

---

### 10. ¿Por qué se creó este índice?
- **`idx_viaje_fecha_estado (fecha_hora_salida, estado_viaje)`:** Para acelerar consultas que filtran viajes por día o periodo mensual (Consultas 3, 7 y 10) mediante búsqueda por rango (`type = range`).
- **`idx_viaje_vehiculo_horario` e `idx_viaje_conductor_horario`:** Porque cada inserción o actualización en `viaje` dispara el trigger que verifica traslapes de horario filtrando por `id_vehiculo` / `id_conductor`, `estado_viaje` y las fechas; estos índices cubrientes evitan escaneos completos de la tabla `viaje`.
- **`idx_reservacion_viaje_estado (id_viaje, estado_reservacion, numero_asiento)`:** Acelera el conteo de asientos ocupados en los triggers y en las Consultas 5, 6 y 9 leyendo únicamente del índice (`Using index`).
- **`idx_pasajero_apellidos_nombre`:** Acelera las búsquedas alfabéticas de pasajeros en taquilla.

---

### 11. ¿Qué hace el JOIN de esta consulta?
- **`INNER JOIN` (ej. Consulta 2 y Consulta 3):** Combina filas donde existe coincidencia exacta en ambas tablas (por ejemplo, unir `viaje` con `ruta`, `vehiculo` y `conductor` para mostrar el nombre de la ruta, el número económico y el nombre del chofer en lugar de solo ver IDs numéricos).
- **`LEFT JOIN` (ej. Consulta 5, Consulta 6 y Consulta 8):** Mantiene **todas las filas de la tabla izquierda** (`viaje` o `ruta`) aunque no tengan registros coincidentes en la tabla derecha (`reservacion`).
  - En la **Consulta 5**, permite que los viajes sin reservaciones aparezcan con `0` pasajeros en lugar de desaparecer del reporte.
  - En la **Consulta 6**, combinando `LEFT JOIN` con `WHERE res.id_reservacion IS NULL`, permite detectar exactamente los viajes que no tienen ninguna reservación activa.

---

### 12. ¿Cómo podría optimizarse?
1. **Evitar funciones sobre columnas indexadas (consultas SARGables):** Reemplazar `WHERE DATE(fecha_hora_salida) = '2026-12-10'` por `WHERE fecha_hora_salida >= '2026-12-10 00:00:00' AND fecha_hora_salida < '2026-12-11 00:00:00'` para habilitar el uso del índice `idx_viaje_fecha_estado`.
2. **Pre-agregar en CTEs antes de unir múltiples relaciones `1:N` (como en Consulta 10):** Pre-agregar `pago` por `id_reservacion` antes de unir con `reservacion` y `viaje` evita productos cartesianos y reduce filas intermedias en memoria.
3. **Índices cubrientes (*covering indexes*):** Incluir las columnas de filtrado y agrupación en el orden adecuado dentro del índice (como `(id_viaje, estado_reservacion, numero_asiento)`) para que MySQL resuelva conteos sin acceder a las páginas de datos (`Using index`).
4. **A mayor escala (millones de viajes históricos):** Se podría implementar **particionamiento por rango de año/mes** en `viaje` sobre `fecha_hora_salida` o archivar viajes finalizados antiguos en una tabla histórica para mantener pequeños los índices activos.
