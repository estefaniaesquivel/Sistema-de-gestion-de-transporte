-- ============================================================================
-- PROYECTO INTEGRADOR: SISTEMA DE GESTIÓN DE TRANSPORTE (EQUIPO 7)
-- ARCHIVO: 05_demostracion_funcional.sql
-- DESCRIPCIÓN: Guion SQL paso a paso para cumplir los Criterios de Demostración
--              durante la presentación frente al docente:
--              1) Crear ruta con paradas ordenadas
--              2) Programar viaje y asignar recursos
--              3) Registrar reservaciones y validar capacidad máxima
--              4) Validar rechazo de traslape de horarios
-- ============================================================================

USE gestion_transporte;

-- ----------------------------------------------------------------------------
-- PASO 1: Crear una nueva ruta con paradas ordenadas (Mérida CAME - Izamal)
-- ----------------------------------------------------------------------------
INSERT INTO ruta (codigo_ruta, nombre_ruta, distancia_total_km, duracion_estimada_min, tarifa_base, activa)
VALUES ('RUT-DEMO', 'Mérida CAME - Izamal (Demo)', 72.00, 65, 110.00, 1);

SET @id_ruta_demo = LAST_INSERT_ID();

-- Asignar paradas ordenadas (1: Terminal CAME Mérida -> 2: Terminal Centro Izamal)
INSERT INTO ruta_parada (id_ruta, id_parada, numero_secuencia, tiempo_desde_origen_min, distancia_desde_origen_km)
VALUES
(@id_ruta_demo, 1, 1, 0,  0.00),
(@id_ruta_demo, 8, 2, 65, 72.00);

-- Verificar ruta y paradas ordenadas
SELECT r.codigo_ruta, r.nombre_ruta, rp.numero_secuencia, p.nombre_parada
FROM ruta r
INNER JOIN ruta_parada rp ON r.id_ruta = rp.id_ruta
INNER JOIN parada p ON rp.id_parada = p.id_parada
WHERE r.id_ruta = @id_ruta_demo
ORDER BY rp.numero_secuencia ASC;

-- ----------------------------------------------------------------------------
-- PASO 2: Registrar un vehículo pequeño de demostración (capacidad = 2)
--         para comprobar fácilmente la regla de capacidad máxima.
-- ----------------------------------------------------------------------------
INSERT INTO vehiculo (numero_economico, placa, marca, modelo, anio, tipo_unidad, capacidad_pasajeros, estado_vehiculo)
VALUES ('ECO-DEMO', 'YZD-999D', 'Toyota', 'Hiace VIP', 2024, 'VAN', 2, 'ACTIVO');

SET @id_vehiculo_demo = LAST_INSERT_ID();

-- Programar un viaje válido con la ruta demo, vehículo demo y conductor 2
INSERT INTO viaje (id_ruta, id_vehiculo, id_conductor, fecha_hora_salida, fecha_hora_llegada_estimada, tarifa_viaje, estado_viaje, observaciones)
VALUES (@id_ruta_demo, @id_vehiculo_demo, 2, '2026-12-20 09:00:00', '2026-12-20 10:05:00', 110.00, 'PROGRAMADO', 'Viaje de demostración');

SET @id_viaje_demo = LAST_INSERT_ID();

-- ----------------------------------------------------------------------------
-- PASO 3: Registrar reservaciones hasta llenar la capacidad (2 de 2 asientos)
-- ----------------------------------------------------------------------------
INSERT INTO reservacion (codigo_reservacion, id_viaje, id_pasajero, numero_asiento, precio_aplicado, estado_reservacion)
VALUES
('RES-DEMO-01', @id_viaje_demo, 1, 1, 110.00, 'CONFIRMADA'),
('RES-DEMO-02', @id_viaje_demo, 2, 2, 110.00, 'CONFIRMADA');

-- Verificar ocupación actual (2 de 2 = 100%)
SELECT
    v.id_viaje,
    vh.numero_economico,
    vh.capacidad_pasajeros,
    COUNT(r.id_reservacion) AS asientos_ocupados
FROM viaje v
INNER JOIN vehiculo vh ON v.id_vehiculo = vh.id_vehiculo
LEFT JOIN reservacion r ON v.id_viaje = r.id_viaje AND r.estado_reservacion <> 'CANCELADA'
WHERE v.id_viaje = @id_viaje_demo
GROUP BY v.id_viaje, vh.numero_economico, vh.capacidad_pasajeros;

-- ----------------------------------------------------------------------------
-- PASO 4: PRUEBAS NEGATIVAS DE REGLAS DE NEGOCIO (Ejecutar una por una)
-- Nota: Se dejan comentadas para que pueda ejecutar el archivo completo sin
--       detenerse, y descomentarlas en vivo para demostrar los triggers.
-- ----------------------------------------------------------------------------

-- PRUEBA A (Capacidad excedida): Intentar reservar un 3er pasajero en unidad de 2 asientos.
-- Resultado esperado: Error Code 1644 - "El viaje ha alcanzado su capacidad maxima de pasajeros."
/*
INSERT INTO reservacion (codigo_reservacion, id_viaje, id_pasajero, numero_asiento, precio_aplicado, estado_reservacion)
VALUES ('RES-DEMO-03', @id_viaje_demo, 3, 2, 110.00, 'CONFIRMADA');
*/

-- PRUEBA B (Traslape de conductor/vehículo): Programar otro viaje el 2026-12-20 de 09:30 a 11:00
-- con el mismo vehículo demo o mismo conductor 2.
-- Resultado esperado: Error Code 1644 - "El vehiculo ya tiene un viaje programado que se traslapa en ese horario."
/*
INSERT INTO viaje (id_ruta, id_vehiculo, id_conductor, fecha_hora_salida, fecha_hora_llegada_estimada, tarifa_viaje, estado_viaje)
VALUES (@id_ruta_demo, @id_vehiculo_demo, 3, '2026-12-20 09:30:00', '2026-12-20 10:35:00', 110.00, 'PROGRAMADO');
*/

-- PRUEBA C (Integridad referencial): Intentar eliminar una ruta que ya tiene viajes.
-- Resultado esperado: Error Code 1451 - Cannot delete or update a parent row (ON DELETE RESTRICT).
/*
DELETE FROM ruta WHERE id_ruta = @id_ruta_demo;
*/
