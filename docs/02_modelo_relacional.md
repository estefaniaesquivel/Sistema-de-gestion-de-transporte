# 2. Modelo Relacional — Sistema de Gestión de Transporte (Equipo 7)

El modelo relacional traduce el Diagrama Entidad-Relación a **10 tablas** implementadas sobre el motor **InnoDB** en MySQL 8.0 (`utf8mb4_unicode_ci`). El diagrama visual editable se encuentra en [modelo_relacional.drawio.xml](file:///c:/REPO-GESTION-TRANSPORTE-BD/Sistema-de-gestion-de-transporte/diagramas/modelo_relacional.drawio.xml).

---

## 2.1 Diccionario de Tablas, Atributos y Restricciones

### 1. `ciudad`
| Columna | Tipo de dato | Nulidad | Clave / Restricción | Descripción |
| :--- | :--- | :--- | :--- | :--- |
| `id_ciudad` | `INT UNSIGNED` | `NOT NULL` | `PK`, `AUTO_INCREMENT` | Identificador único de ciudad. |
| `nombre_ciudad` | `VARCHAR(80)` | `NOT NULL` | `UK (nombre_ciudad, estado_entidad)` | Nombre de la ciudad. |
| `estado_entidad` | `VARCHAR(80)` | `NOT NULL` | `UK (nombre_ciudad, estado_entidad)` | Entidad federativa o estado. |

### 2. `parada`
| Columna | Tipo de dato | Nulidad | Clave / Restricción | Descripción |
| :--- | :--- | :--- | :--- | :--- |
| `id_parada` | `INT UNSIGNED` | `NOT NULL` | `PK`, `AUTO_INCREMENT` | Identificador único de parada. |
| `id_ciudad` | `INT UNSIGNED` | `NOT NULL` | `FK -> ciudad(id_ciudad)`, `UK` | Ciudad donde se ubica la parada. |
| `nombre_parada` | `VARCHAR(120)` | `NOT NULL` | `UK (id_ciudad, nombre_parada)` | Nombre comercial u operativo de la parada. |
| `tipo_parada` | `ENUM('TERMINAL','PARADOR','CASETA')` | `NOT NULL` | `DEFAULT 'TERMINAL'` | Clasificación de la parada. |
| `direccion` | `VARCHAR(200)` | `NOT NULL` | — | Domicilio o referencia carretera. |
| `activo` | `TINYINT(1)` | `NOT NULL` | `DEFAULT 1`, `CHECK (activo IN (0,1))` | Indica si la parada está habilitada. |

### 3. `ruta`
| Columna | Tipo de dato | Nulidad | Clave / Restricción | Descripción |
| :--- | :--- | :--- | :--- | :--- |
| `id_ruta` | `INT UNSIGNED` | `NOT NULL` | `PK`, `AUTO_INCREMENT` | Identificador único de ruta. |
| `codigo_ruta` | `VARCHAR(20)` | `NOT NULL` | `UK (codigo_ruta)` | Código operativo único (ej. `RUT-01`). |
| `nombre_ruta` | `VARCHAR(120)` | `NOT NULL` | — | Nombre descriptivo de la ruta. |
| `distancia_total_km` | `DECIMAL(7,2)` | `NOT NULL` | `CHECK (distancia_total_km > 0)` | Distancia total del recorrido en km. |
| `duracion_estimada_min` | `SMALLINT UNSIGNED` | `NOT NULL` | `CHECK (duracion_estimada_min > 0)` | Duración estándar en minutos. |
| `tarifa_base` | `DECIMAL(10,2)` | `NOT NULL` | `CHECK (tarifa_base > 0)` | Tarifa base de referencia en MXN. |
| `activa` | `TINYINT(1)` | `NOT NULL` | `DEFAULT 1`, `CHECK (activa IN (0,1))` | Indica si la ruta se encuentra activa. |

### 4. `ruta_parada` *(Tabla asociativa N:M entre `ruta` y `parada`)*
| Columna | Tipo de dato | Nulidad | Clave / Restricción | Descripción |
| :--- | :--- | :--- | :--- | :--- |
| `id_ruta` | `INT UNSIGNED` | `NOT NULL` | `PK (id_ruta, id_parada)`, `FK -> ruta` | Ruta asociada. |
| `id_parada` | `INT UNSIGNED` | `NOT NULL` | `PK (id_ruta, id_parada)`, `FK -> parada` | Parada incluida en la ruta. |
| `numero_secuencia` | `TINYINT UNSIGNED` | `NOT NULL` | `UK (id_ruta, numero_secuencia)`, `CHECK (>= 1)` | Orden secuencial dentro de la ruta. |
| `tiempo_desde_origen_min` | `SMALLINT UNSIGNED` | `NOT NULL` | `DEFAULT 0` | Minutos estimados desde la parada 1. |
| `distancia_desde_origen_km` | `DECIMAL(7,2)` | `NOT NULL` | `DEFAULT 0.00`, `CHECK (>= 0)` | Kilómetros acumulados desde la parada 1. |

### 5. `vehiculo`
| Columna | Tipo de dato | Nulidad | Clave / Restricción | Descripción |
| :--- | :--- | :--- | :--- | :--- |
| `id_vehiculo` | `INT UNSIGNED` | `NOT NULL` | `PK`, `AUTO_INCREMENT` | Identificador único del vehículo. |
| `numero_economico` | `VARCHAR(20)` | `NOT NULL` | `UK (numero_economico)` | Código interno de flota (ej. `ECO-101`). |
| `placa` | `VARCHAR(15)` | `NOT NULL` | `UK (placa)` | Matrícula oficial de circulación. |
| `marca` | `VARCHAR(50)` | `NOT NULL` | — | Fabricante de la unidad. |
| `modelo` | `VARCHAR(50)` | `NOT NULL` | — | Modelo comercial. |
| `anio` | `SMALLINT UNSIGNED` | `NOT NULL` | `CHECK (anio BETWEEN 2000 AND 2035)` | Año del vehículo. |
| `tipo_unidad` | `ENUM('AUTOBUS','SPRINTER','VAN')` | `NOT NULL` | `DEFAULT 'AUTOBUS'` | Categoría física de la unidad. |
| `capacidad_pasajeros` | `SMALLINT UNSIGNED` | `NOT NULL` | `CHECK (capacidad_pasajeros BETWEEN 1 AND 80)` | Número máximo de asientos. |
| `estado_vehiculo` | `ENUM('ACTIVO','MANTENIMIENTO','BAJA')` | `NOT NULL` | `DEFAULT 'ACTIVO'` | Estado operativo actual. |

### 6. `conductor`
| Columna | Tipo de dato | Nulidad | Clave / Restricción | Descripción |
| :--- | :--- | :--- | :--- | :--- |
| `id_conductor` | `INT UNSIGNED` | `NOT NULL` | `PK`, `AUTO_INCREMENT` | Identificador único del conductor. |
| `numero_licencia` | `VARCHAR(30)` | `NOT NULL` | `UK (numero_licencia)` | Número de licencia federal. |
| `nombre` | `VARCHAR(60)` | `NOT NULL` | — | Nombre(s) de pila. |
| `apellido_paterno` | `VARCHAR(60)` | `NOT NULL` | — | Primer apellido. |
| `apellido_materno` | `VARCHAR(60)` | `NULL` | — | Segundo apellido (opcional). |
| `telefono` | `VARCHAR(20)` | `NOT NULL` | — | Teléfono de contacto. |
| `email` | `VARCHAR(120)` | `NOT NULL` | `UK (email)` | Correo corporativo o personal. |
| `fecha_contratacion` | `DATE` | `NOT NULL` | — | Fecha de ingreso a la empresa. |
| `fecha_vencimiento_licencia` | `DATE` | `NOT NULL` | `CHECK (> fecha_contratacion)` | Vigencia de la licencia. |
| `estado_conductor` | `ENUM('ACTIVO','INACTIVO','SUSPENDIDO')` | `NOT NULL` | `DEFAULT 'ACTIVO'` | Estado laboral/operativo. |

### 7. `viaje`
| Columna | Tipo de dato | Nulidad | Clave / Restricción | Descripción |
| :--- | :--- | :--- | :--- | :--- |
| `id_viaje` | `INT UNSIGNED` | `NOT NULL` | `PK`, `AUTO_INCREMENT` | Identificador único del viaje. |
| `id_ruta` | `INT UNSIGNED` | `NOT NULL` | `FK -> ruta(id_ruta)` | Ruta que recorre el viaje. |
| `id_vehiculo` | `INT UNSIGNED` | `NOT NULL` | `FK -> vehiculo(id_vehiculo)` | Unidad asignada. |
| `id_conductor` | `INT UNSIGNED` | `NOT NULL` | `FK -> conductor(id_conductor)` | Conductor asignado. |
| `fecha_hora_salida` | `DATETIME` | `NOT NULL` | `IDX` | Fecha y hora programada de salida. |
| `fecha_hora_llegada_estimada` | `DATETIME` | `NOT NULL` | `CHECK (> fecha_hora_salida)` | Fecha y hora estimada de llegada. |
| `tarifa_viaje` | `DECIMAL(10,2)` | `NOT NULL` | `CHECK (tarifa_viaje > 0)` | Tarifa vigente asignada a la salida. |
| `estado_viaje` | `ENUM('PROGRAMADO','EN_CURSO','FINALIZADO','CANCELADO')` | `NOT NULL` | `DEFAULT 'PROGRAMADO'` | Estado operativo del viaje. |
| `observaciones` | `VARCHAR(255)` | `NULL` | — | Notas operativas opcionales. |

### 8. `pasajero`
| Columna | Tipo de dato | Nulidad | Clave / Restricción | Descripción |
| :--- | :--- | :--- | :--- | :--- |
| `id_pasajero` | `INT UNSIGNED` | `NOT NULL` | `PK`, `AUTO_INCREMENT` | Identificador único del pasajero. |
| `documento_identidad` | `VARCHAR(25)` | `NOT NULL` | `UK (documento_identidad)` | Folio de identificación oficial (INE/Pasaporte). |
| `nombre` | `VARCHAR(60)` | `NOT NULL` | — | Nombre(s) del pasajero. |
| `apellido_paterno` | `VARCHAR(60)` | `NOT NULL` | — | Primer apellido. |
| `apellido_materno` | `VARCHAR(60)` | `NULL` | — | Segundo apellido (opcional). |
| `telefono` | `VARCHAR(20)` | `NOT NULL` | — | Teléfono de contacto. |
| `email` | `VARCHAR(120)` | `NULL` | — | Correo electrónico (opcional). |
| `fecha_nacimiento` | `DATE` | `NOT NULL` | — | Fecha de nacimiento. |
| `fecha_registro` | `DATETIME` | `NOT NULL` | `DEFAULT CURRENT_TIMESTAMP` | Fecha de alta en el sistema. |

### 9. `reservacion` *(Tabla asociativa N:M entre `viaje` y `pasajero`)*
| Columna | Tipo de dato | Nulidad | Clave / Restricción | Descripción |
| :--- | :--- | :--- | :--- | :--- |
| `id_reservacion` | `INT UNSIGNED` | `NOT NULL` | `PK`, `AUTO_INCREMENT` | Identificador único de reservación. |
| `codigo_reservacion` | `VARCHAR(20)` | `NOT NULL` | `UK (codigo_reservacion)` | Localizador único de boleto/reserva. |
| `id_viaje` | `INT UNSIGNED` | `NOT NULL` | `FK -> viaje(id_viaje)` | Viaje reservado. |
| `id_pasajero` | `INT UNSIGNED` | `NOT NULL` | `FK -> pasajero(id_pasajero)` | Pasajero titular. |
| `numero_asiento` | `SMALLINT UNSIGNED` | `NOT NULL` | `CHECK (numero_asiento >= 1)` | Número de asiento asignado. |
| `precio_aplicado` | `DECIMAL(10,2)` | `NOT NULL` | `CHECK (precio_aplicado >= 0)` | Monto histórico pactado al reservar. |
| `estado_reservacion` | `ENUM('PENDIENTE','CONFIRMADA','ABORDADA','CANCELADA')` | `NOT NULL` | `DEFAULT 'PENDIENTE'` | Estado del boleto/reservación. |
| `fecha_reservacion` | `DATETIME` | `NOT NULL` | `DEFAULT CURRENT_TIMESTAMP` | Marca temporal de la reserva. |

### 10. `pago`
| Columna | Tipo de dato | Nulidad | Clave / Restricción | Descripción |
| :--- | :--- | :--- | :--- | :--- |
| `id_pago` | `INT UNSIGNED` | `NOT NULL` | `PK`, `AUTO_INCREMENT` | Identificador único del pago. |
| `id_reservacion` | `INT UNSIGNED` | `NOT NULL` | `FK -> reservacion(id_reservacion)` | Reservación pagada. |
| `fecha_pago` | `DATETIME` | `NOT NULL` | `DEFAULT CURRENT_TIMESTAMP` | Fecha y hora del pago. |
| `monto` | `DECIMAL(10,2)` | `NOT NULL` | `CHECK (monto > 0)` | Importe del pago en MXN. |
| `metodo_pago` | `ENUM('EFECTIVO','TARJETA','TRANSFERENCIA')` | `NOT NULL` | — | Forma de pago utilizada. |
| `referencia_pago` | `VARCHAR(50)` | `NULL` | — | Folio bancario o de taquilla. |
| `estado_pago` | `ENUM('APROBADO','REEMBOLSADO')` | `NOT NULL` | `DEFAULT 'APROBADO'` | Estado contable del movimiento. |

---

## 2.2 Política de Integridad Referencial (`ON UPDATE` / `ON DELETE`)

| Relación | Clave Foránea | `ON UPDATE` | `ON DELETE` | Justificación |
| :--- | :--- | :--- | :--- | :--- |
| `ciudad -> parada` | `fk_parada_ciudad` | `CASCADE` | `RESTRICT` | Impide borrar una ciudad si tiene paradas registradas. |
| `ruta -> ruta_parada` | `fk_rutaparada_ruta` | `CASCADE` | `CASCADE` | Si se elimina una ruta sin viajes asociados, su secuencia de paradas se elimina con ella. |
| `parada -> ruta_parada` | `fk_rutaparada_parada` | `CASCADE` | `RESTRICT` | Protege paradas que forman parte de alguna ruta activa. |
| `ruta -> viaje` | `fk_viaje_ruta` | `CASCADE` | `RESTRICT` | Conserva la trazabilidad histórica de viajes operados. |
| `vehiculo -> viaje` | `fk_viaje_vehiculo` | `CASCADE` | `RESTRICT` | Impide eliminar unidades que ya registran historial de viajes. |
| `conductor -> viaje` | `fk_viaje_conductor` | `CASCADE` | `RESTRICT` | Preserva el historial de viajes por operador. |
| `viaje -> reservacion` | `fk_reservacion_viaje` | `CASCADE` | `RESTRICT` | Evita pérdida de boletos/reservaciones al intentar borrar un viaje. |
| `pasajero -> reservacion` | `fk_reservacion_pasajero` | `CASCADE` | `RESTRICT` | Preserva el historial comercial y contable del pasajero. |
| `reservacion -> pago` | `fk_pago_reservacion` | `CASCADE` | `RESTRICT` | Impide borrar reservaciones que tienen movimientos financieros registrados. |
