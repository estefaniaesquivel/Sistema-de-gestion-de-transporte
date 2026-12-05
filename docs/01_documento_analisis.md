# 1. Documento de Análisis — Sistema de Gestión de Transporte (Equipo 7)

## 1.1 Planteamiento del Problema
Una empresa de transporte terrestre de pasajeros opera múltiples rutas interurbanas y requiere centralizar la administración de su flota vehicular, su plantilla de conductores, la definición de rutas con paradas ordenadas, la programación de viajes (corridas) y el control de reservaciones y pagos de pasajeros.

Actualmente, cuando esta información se maneja de forma dispersa o sin integridad referencial, se presentan problemas críticos:
- **Traslapes operativos:** asignación simultánea de un mismo vehículo o conductor a dos viajes con horarios empalmados.
- **Sobreventa (overbooking):** emisión de más boletos que la capacidad física del vehículo o duplicidad de un mismo número de asiento.
- **Pérdida de trazabilidad histórica:** cambios posteriores en tarifas base, vehículos o rutas alteran los montos históricos de reservaciones pasadas, o la eliminación de registros rompe el historial operativo.
- **Falta de visibilidad analítica:** dificultad para conocer ocupación promedio por ruta, viajes sin demanda, carga de trabajo por conductor e ingresos reales cobrados por periodo.

Para resolverlo, se diseña e implementa una base de datos relacional normalizada hasta la Tercera Forma Normal (3FN) en **MySQL 8.0**, que garantiza consistencia, integridad referencial, reglas de negocio automatizadas y rendimiento óptimo en consultas operativas y gerenciales.

---

## 1.2 Actores del Sistema

| Actor | Descripción y responsabilidades |
| :--- | :--- |
| **Administrador de Flota y RH** | Registra y actualiza vehículos, capacidades, estados de mantenimiento y el padrón de conductores con vigencia de licencias. |
| **Planificador de Rutas y Despacho** | Administra el catálogo de ciudades, paradas y rutas; define el orden secuencial de paradas por ruta y programa los viajes asignando vehículo y conductor sin traslapes. |
| **Agente de Taquilla / Ventas** | Registra pasajeros, crea reservaciones asignando asiento y tarifa vigente, procesa cancelaciones y registra los pagos asociados. |
| **Pasajero** | Cliente final que solicita reservaciones en viajes programados, ocupa un asiento y realiza pagos. |
| **Gerente de Operaciones** | Consulta indicadores clave (ocupación promedio por ruta, productividad de conductores, viajes sin demanda y reportes de ingresos por periodo). |

---

## 1.3 Requerimientos Funcionales (12 RF)
1. **RF-01 (Gestión de ciudades y paradas):** Registrar, consultar y actualizar el catálogo de ciudades y las paradas (terminales, paradores o casetas) ubicadas en cada ciudad.
2. **RF-02 (Gestión de vehículos):** Registrar, actualizar y consultar los vehículos de la flota con su número económico, placa, tipo de unidad, capacidad de pasajeros y estado operativo (`ACTIVO`, `MANTENIMIENTO`, `BAJA`).
3. **RF-03 (Gestión de conductores):** Registrar, actualizar y consultar conductores con su número de licencia, datos de contacto, fechas de contratación/vencimiento y estado (`ACTIVO`, `INACTIVO`, `SUSPENDIDO`).
4. **RF-04 (Gestión de rutas y secuencia de paradas):** Crear rutas comerciales y asociarles múltiples paradas indicando su orden estricto (`numero_secuencia`), tiempo y distancia acumulada desde el origen.
5. **RF-05 (Programación de viajes):** Programar viajes vinculados a una ruta, un vehículo y un conductor en un intervalo de salida y llegada estimada, heredando o definiendo la tarifa del viaje.
6. **RF-06 (Control de disponibilidad de recursos):** Validar automáticamente que un vehículo o conductor no sea asignado a viajes traslapados ni en estado no activo.
7. **RF-07 (Registro de pasajeros):** Registrar y consultar pasajeros mediante un documento de identidad único, nombre completo desglosado, teléfono, correo y fecha de nacimiento.
8. **RF-08 (Gestión de reservaciones y asientos):** Crear, confirmar, marcar como abordadas o cancelar reservaciones de pasajeros para un viaje específico, asignando número de asiento y congelando el precio aplicado.
9. **RF-09 (Control de capacidad y no duplicidad de asientos):** Impedir que las reservaciones activas superen la capacidad del vehículo asignado o que dos pasajeros activos ocupen el mismo asiento en un viaje.
10. **RF-10 (Registro de pagos):** Registrar pagos vinculados a una reservación (efectivo, tarjeta o transferencia), conservando fecha, monto, referencia y estado (`APROBADO` o `REEMBOLSADO`).
11. **RF-11 (Consultas operativas):** Consultar paradas ordenadas por ruta, viajes por fecha, historial de reservaciones por pasajero, ocupación por viaje y viajes sin reservaciones.
12. **RF-12 (Reportes analíticos y gerenciales):** Generar rankings de conductores con más viajes, rutas más utilizadas, ocupación promedio por ruta y reportes de viajes e ingresos cobrados por periodo.

---

## 1.4 Reglas de Negocio

| Código | Regla de negocio | Mecanismo de cumplimiento en MySQL |
| :--- | :--- | :--- |
| **RN-01** | Una ruta puede incluir varias paradas en orden secuencial, y una parada puede pertenecer a distintas rutas. | Relación `N:M` resuelta mediante la tabla asociativa `ruta_parada` con PK compuesta `(id_ruta, id_parada)` y restricción `UNIQUE (id_ruta, numero_secuencia)`. |
| **RN-02** | Cada parada pertenece exactamente a una ciudad, y no pueden repetirse dos paradas con el mismo nombre dentro de la misma ciudad. | FK `parada.id_ciudad` (`NOT NULL`, `ON DELETE RESTRICT`) y `UNIQUE (id_ciudad, nombre_parada)`. |
| **RN-03** | Cada viaje corresponde a una ruta y tiene asignado exactamente un vehículo y un conductor; su hora estimada de llegada debe ser posterior a la de salida. | FKs obligatorias en `viaje` (`id_ruta`, `id_vehiculo`, `id_conductor`) + restricción `CHECK (fecha_hora_llegada_estimada > fecha_hora_salida)`. |
| **RN-04** | Las asignaciones de vehículo y conductor no deben traslaparse entre viajes `PROGRAMADO` o `EN_CURSO`, y ambos recursos deben estar en estado `ACTIVO`. | Triggers `trg_viaje_before_insert` y `trg_viaje_before_update` con validación de intervalos `[salida, llegada)` y estado `ACTIVO`. |
| **RN-05** | Un pasajero puede reservar múltiples viajes; una reservación activa identifica un viaje, un pasajero, un asiento válido (`1 <= asiento <= capacidad`) y no puede duplicar un asiento ya ocupado (salvo que la reservación previa haya sido `CANCELADA`). | Tabla asociativa `reservacion` + triggers `trg_reservacion_before_insert` y `trg_reservacion_before_update`. |
| **RN-06** | La capacidad máxima de pasajeros del vehículo asignado a un viaje no puede excederse, ni se permiten nuevas reservaciones en viajes `FINALIZADO` o `CANCELADO`. | Triggers `trg_reservacion_before_insert` y `trg_reservacion_before_update`. |
| **RN-07** | Los precios aplicados en reservaciones (`precio_aplicado`) y tarifas históricas (`tarifa_viaje`) se conservan por separado de `ruta.tarifa_base` para no alterar registros históricos ante cambios futuros de tarifa. | Atributos `viaje.tarifa_viaje` y `reservacion.precio_aplicado`. |
| **RN-08** | El historial operativo y financiero no debe perderse por borrados en cascada accidentales. | Políticas `ON DELETE RESTRICT` en claves foráneas hacia `ciudad`, `parada`, `ruta`, `vehiculo`, `conductor`, `viaje`, `pasajero` y `reservacion`. |
| **RN-09** | Cada pago pertenece a una reservación existente y su monto debe ser estrictamente positivo. | FK `pago.id_reservacion` + `CHECK (monto > 0)`. |

---

## 1.5 Resumen de Relaciones y Cardinalidades
El modelo cuenta con **10 entidades/tablas** y **7 relaciones lógicas** (5 relaciones `1:N` y 2 relaciones `N:M` resueltas con tabla asociativa), superando el mínimo requerido de 6 entidades, 6 relaciones, 3 relaciones `1:N` y 2 relaciones `N:M`:

1. `ciudad` **(1) : (N)** `parada` *(obligatoria en parada, opcional `0..N` en ciudad)*.
2. `ruta` **(N) : (M)** `parada` — resuelta con `ruta_parada` (`ruta 1:N ruta_parada` y `parada 1:N ruta_parada`).
3. `ruta` **(1) : (N)** `viaje` *(cada viaje pertenece a 1 ruta; una ruta tiene `0..N` viajes históricos)*.
4. `vehiculo` **(1) : (N)** `viaje` *(cada viaje usa 1 vehículo; un vehículo opera `0..N` viajes históricos)*.
5. `conductor` **(1) : (N)** `viaje` *(cada viaje tiene 1 conductor; un conductor realiza `0..N` viajes históricos)*.
6. `pasajero` **(N) : (M)** `viaje` — resuelta con `reservacion` (`viaje 1:N reservacion` y `pasajero 1:N reservacion`).
7. `reservacion` **(1) : (N)** `pago` *(una reservación puede tener `0..N` pagos asociados, por ejemplo pendiente sin pago, pago único o reembolso)*.
