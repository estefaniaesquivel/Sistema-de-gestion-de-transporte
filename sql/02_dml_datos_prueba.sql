-- ============================================================================
-- PROYECTO INTEGRADOR: SISTEMA DE GESTIÓN DE TRANSPORTE (EQUIPO 7)
-- ARCHIVO: 02_dml_datos_prueba.sql
-- DESCRIPCIÓN: Script DML con datos de prueba realistas basados en Yucatán y
--              el corredor peninsular hacia Cancún, coherentes y suficientes
--              para probar todas las reglas de negocio y las 10 consultas.
-- PRERREQUISITO: Haber ejecutado 01_ddl_sistema_transporte.sql
-- ============================================================================

USE gestion_transporte;

-- ----------------------------------------------------------------------------
-- 1. CATÁLOGO DE CIUDADES (Yucatán y corredor peninsular)
-- ----------------------------------------------------------------------------
INSERT INTO ciudad (nombre_ciudad, estado_entidad) VALUES
('Mérida',     'Yucatán'),
('Progreso',   'Yucatán'),
('Valladolid', 'Yucatán'),
('Tizimín',    'Yucatán'),
('Izamal',     'Yucatán'),
('Cancún',     'Quintana Roo');

-- ----------------------------------------------------------------------------
-- 2. CATÁLOGO DE PARADAS
-- ----------------------------------------------------------------------------
INSERT INTO parada (id_ciudad, nombre_parada, tipo_parada, direccion, activo) VALUES
(1, 'Terminal CAME Mérida',             'TERMINAL', 'Calle 70 No. 555 x 69 y 71, Col. Centro, Mérida', 1),
(1, 'Terminal Noreste Mérida',          'TERMINAL', 'Calle 67 No. 531 x 50 y 52, Col. Centro, Mérida', 1),
(5, 'Parador Kantunil / Entronque Izamal', 'PARADOR', 'Carretera Mérida-Valladolid Km 68, Entronque Izamal', 1),
(3, 'Terminal de Autobuses Valladolid', 'TERMINAL', 'Calle 39 No. 221 x 44 y 46, Col. Centro, Valladolid', 1),
(4, 'Terminal de Autobuses Tizimín',    'TERMINAL', 'Calle 48 No. 412 x 51 y 53, Col. Centro, Tizimín', 1),
(6, 'Terminal ADO Cancún Centro',       'TERMINAL', 'Av. Tulum Esq. Uxmal, SM 23, Cancún', 1),
(2, 'Terminal AutoProgreso',            'TERMINAL', 'Calle 82 No. 142 x 29 y 31, Col. Centro, Progreso', 1),
(5, 'Terminal Centro Izamal',           'TERMINAL', 'Calle 31 No. 295 x 28 y 30, Col. Centro, Izamal', 1);

-- ----------------------------------------------------------------------------
-- 3. CATÁLOGO DE RUTAS
-- ----------------------------------------------------------------------------
INSERT INTO ruta (codigo_ruta, nombre_ruta, distancia_total_km, duracion_estimada_min, tarifa_base, activa) VALUES
('RUT-01', 'Mérida CAME - Valladolid',                160.00, 135, 280.00, 1),
('RUT-02', 'Mérida Noreste - Progreso',                36.00,  45,  55.00, 1),
('RUT-03', 'Mérida CAME - Tizimín (vía Valladolid)',  210.00, 190, 350.00, 1),
('RUT-04', 'Mérida CAME - Cancún Centro',             310.00, 260, 580.00, 1);

-- ----------------------------------------------------------------------------
-- 4. PARADAS ORDENADAS POR RUTA (Resolución N:M ruta_parada)
-- ----------------------------------------------------------------------------
-- Ruta 1: Mérida CAME -> Parador Kantunil -> Terminal Valladolid
INSERT INTO ruta_parada (id_ruta, id_parada, numero_secuencia, tiempo_desde_origen_min, distancia_desde_origen_km) VALUES
(1, 1, 1,   0,   0.00),
(1, 3, 2,  55,  68.00),
(1, 4, 3, 135, 160.00);

-- Ruta 2: Mérida Noreste -> Terminal AutoProgreso
INSERT INTO ruta_parada (id_ruta, id_parada, numero_secuencia, tiempo_desde_origen_min, distancia_desde_origen_km) VALUES
(2, 2, 1,  0,  0.00),
(2, 7, 2, 45, 36.00);

-- Ruta 3: Mérida CAME -> Parador Kantunil -> Terminal Valladolid -> Terminal Tizimín
INSERT INTO ruta_parada (id_ruta, id_parada, numero_secuencia, tiempo_desde_origen_min, distancia_desde_origen_km) VALUES
(3, 1, 1,   0,   0.00),
(3, 3, 2,  55,  68.00),
(3, 4, 3, 135, 160.00),
(3, 5, 4, 190, 210.00);

-- Ruta 4: Mérida CAME -> Parador Kantunil -> Terminal Valladolid -> Cancún Centro
INSERT INTO ruta_parada (id_ruta, id_parada, numero_secuencia, tiempo_desde_origen_min, distancia_desde_origen_km) VALUES
(4, 1, 1,   0,   0.00),
(4, 3, 2,  55,  68.00),
(4, 4, 3, 135, 160.00),
(4, 6, 4, 260, 310.00);

-- ----------------------------------------------------------------------------
-- 5. FLOTA DE VEHÍCULOS
-- ----------------------------------------------------------------------------
INSERT INTO vehiculo (numero_economico, placa, marca, modelo, anio, tipo_unidad, capacidad_pasajeros, estado_vehiculo) VALUES
('ECO-101', '742-YU-1', 'Volvo',         '9800',     2023, 'AUTOBUS',  44, 'ACTIVO'),
('ECO-102', '815-YU-2', 'Irizar',        'i8',       2024, 'AUTOBUS',  40, 'ACTIVO'),
('ECO-201', 'YZA-319A', 'Mercedes-Benz', 'Sprinter', 2023, 'SPRINTER', 18, 'ACTIVO'),
('ECO-202', 'YZB-428B', 'Mercedes-Benz', 'Sprinter', 2022, 'SPRINTER', 16, 'ACTIVO'),
('ECO-301', 'YZC-590C', 'Ford',          'Transit',  2024, 'VAN',      12, 'ACTIVO'),
('ECO-103', '904-YU-6', 'Volvo',         '9700',     2021, 'AUTOBUS',  42, 'MANTENIMIENTO');

-- ----------------------------------------------------------------------------
-- 6. CONDUCTORES
-- ----------------------------------------------------------------------------
INSERT INTO conductor (numero_licencia, nombre, apellido_paterno, apellido_materno, telefono, email, fecha_contratacion, fecha_vencimiento_licencia, estado_conductor) VALUES
('LIC-YUC-1001', 'Carlos',  'Pech',   'Canul',  '9991234501', 'cpech@transporteyucatan.mx',   '2021-03-15', '2028-03-15', 'ACTIVO'),
('LIC-YUC-1002', 'Laura',   'Dzib',   'Poot',   '9991234502', 'ldzib@transporteyucatan.mx',   '2022-06-01', '2028-06-01', 'ACTIVO'),
('LIC-YUC-1003', 'Roberto', 'Canché', 'Balam',  '9851234503', 'rcanche@transporteyucatan.mx', '2020-11-10', '2027-11-10', 'ACTIVO'),
('LIC-YUC-1004', 'Ana',     'Chan',   'May',    '9861234504', 'achan@transporteyucatan.mx',   '2023-01-20', '2029-01-20', 'ACTIVO'),
('LIC-YUC-1005', 'Javier',  'Ku',     'Chuc',   '9991234505', 'jku@transporteyucatan.mx',     '2019-08-05', '2027-08-05', 'INACTIVO');

-- ----------------------------------------------------------------------------
-- 7. VIAJES PROGRAMADOS E HISTÓRICOS
-- Nota: Los viajes 1 al 4 se insertan primero como PROGRAMADO para permitir
--       registrar sus reservaciones históricas y luego se cierran como FINALIZADO.
-- ----------------------------------------------------------------------------
INSERT INTO viaje (id_ruta, id_vehiculo, id_conductor, fecha_hora_salida, fecha_hora_llegada_estimada, tarifa_viaje, estado_viaje, observaciones) VALUES
(1, 1, 1, '2026-11-15 07:00:00', '2026-11-15 09:15:00', 280.00, 'PROGRAMADO', 'Salida matutina CAME hacia Valladolid'),
(2, 3, 2, '2026-11-18 09:00:00', '2026-11-18 09:45:00',  55.00, 'PROGRAMADO', 'Corrida directa hacia el malecón de Progreso'),
(3, 2, 1, '2026-11-22 08:00:00', '2026-11-22 11:10:00', 350.00, 'PROGRAMADO', 'Servicio fin de semana vía Valladolid'),
(4, 1, 3, '2026-12-01 06:00:00', '2026-12-01 10:20:00', 580.00, 'PROGRAMADO', 'Corrida ejecutiva Mérida - Cancún'),
(1, 4, 1, '2026-12-10 08:00:00', '2026-12-10 10:15:00', 280.00, 'PROGRAMADO', 'Corrida ordinaria'),
(2, 5, 2, '2026-12-10 10:00:00', '2026-12-10 10:45:00',  55.00, 'PROGRAMADO', 'Corrida en Van hacia Progreso'),
(3, 2, 4, '2026-12-10 14:00:00', '2026-12-10 17:10:00', 350.00, 'PROGRAMADO', 'Corrida vespertina a Tizimín'),
(1, 3, 1, '2026-12-12 07:30:00', '2026-12-12 09:45:00', 280.00, 'PROGRAMADO', 'Corrida fin de semana'),
(4, 1, 3, '2026-12-15 07:00:00', '2026-12-15 11:20:00', 580.00, 'PROGRAMADO', 'Viaje abierto sin reservaciones aún'),
(2, 5, 4, '2026-12-16 16:00:00', '2026-12-16 16:45:00',  55.00, 'PROGRAMADO', 'Viaje sin reservaciones activas');

-- ----------------------------------------------------------------------------
-- 8. PASAJEROS
-- ----------------------------------------------------------------------------
INSERT INTO pasajero (documento_identidad, nombre, apellido_paterno, apellido_materno, telefono, email, fecha_nacimiento) VALUES
('INE-900101', 'Sofía',     'Ek',       'Méndez',  '9994112201', 'sofia.ek@correo.com',        '1995-04-12'),
('INE-900102', 'Diego',     'Moo',      'Vega',    '9994112202', 'diego.moo@correo.com',       '1990-09-25'),
('INE-900103', 'Valeria',   'Canul',    'Castro',  '9854112203', 'valeria.canul@correo.com',   '1998-01-19'),
('INE-900104', 'Alejandro', 'Pech',     'Flores',  '9994112204', 'ale.pech@correo.com',        '1987-07-03'),
('INE-900105', 'Fernanda',  'Balam',    'Salinas', '9694112205', 'fer.balam@correo.com',       '2000-11-30'),
('INE-900106', 'Miguel',    'Chuc',     'Navarro', '9994112206', 'miguel.chuc@correo.com',     '1992-05-14'),
('INE-900107', 'Camila',    'Poot',     'Reyes',   '9864112207', 'camila.poot@correo.com',     '1996-08-21'),
('INE-900108', 'Andrés',    'Herrera',  'Canché',  '9994112208', 'andres.herrera@correo.com',  '1985-12-08'),
('INE-900109', 'Lucía',     'Solís',    'Dzib',    '9854112209', 'lucia.solis@correo.com',     '1999-03-17'),
('INE-900110', 'Eduardo',   'Cetina',   'Paredes', '9994112210', 'eduardo.cetina@correo.com',  '1991-10-05');

-- ----------------------------------------------------------------------------
-- 9. RESERVACIONES
-- ----------------------------------------------------------------------------
INSERT INTO reservacion (codigo_reservacion, id_viaje, id_pasajero, numero_asiento, precio_aplicado, estado_reservacion, fecha_reservacion) VALUES
-- Viaje 1 (Ruta 1 Mérida-Valladolid, cap 44): 4 pasajeros abordaron
('RES-2026-0001', 1, 1, 1,  280.00, 'ABORDADA',   '2026-11-10 10:15:00'),
('RES-2026-0002', 1, 2, 2,  280.00, 'ABORDADA',   '2026-11-11 14:20:00'),
('RES-2026-0003', 1, 3, 3,  280.00, 'ABORDADA',   '2026-11-12 09:05:00'),
('RES-2026-0004', 1, 4, 4,  280.00, 'ABORDADA',   '2026-11-14 18:30:00'),

-- Viaje 2 (Ruta 2 Mérida-Progreso, cap 18): 3 pasajeros abordaron
('RES-2026-0005', 2, 1, 1,   55.00, 'ABORDADA',   '2026-11-15 11:00:00'),
('RES-2026-0006', 2, 5, 2,   55.00, 'ABORDADA',   '2026-11-16 12:10:00'),
('RES-2026-0007', 2, 6, 5,   55.00, 'ABORDADA',   '2026-11-17 15:45:00'),

-- Viaje 3 (Ruta 3 Mérida-Tizimín, cap 40): 3 pasajeros abordaron
('RES-2026-0008', 3, 2, 10, 350.00, 'ABORDADA',   '2026-11-19 08:40:00'),
('RES-2026-0009', 3, 7, 11, 350.00, 'ABORDADA',   '2026-11-20 16:00:00'),
('RES-2026-0010', 3, 8, 12, 350.00, 'ABORDADA',   '2026-11-21 19:15:00'),

-- Viaje 4 (Ruta 4 Mérida-Cancún, cap 44): 3 pasajeros abordaron
('RES-2026-0011', 4, 1, 1,  580.00, 'ABORDADA',   '2026-11-28 09:30:00'),
('RES-2026-0012', 4, 9, 2,  580.00, 'ABORDADA',   '2026-11-29 13:20:00'),
('RES-2026-0013', 4, 10, 3, 580.00, 'ABORDADA',   '2026-11-30 17:50:00'),

-- Viaje 5 (Ruta 1 Mérida-Valladolid, cap 16): 4 activas + 1 cancelada
('RES-2026-0014', 5, 1, 1,  280.00, 'CONFIRMADA', '2026-12-02 10:00:00'),
('RES-2026-0015', 5, 3, 2,  280.00, 'CONFIRMADA', '2026-12-03 11:25:00'),
('RES-2026-0016', 5, 5, 3,  280.00, 'CONFIRMADA', '2026-12-04 14:10:00'),
('RES-2026-0017', 5, 6, 4,  280.00, 'CONFIRMADA', '2026-12-05 16:40:00'),
('RES-2026-0018', 5, 7, 5,  280.00, 'CANCELADA',  '2026-12-06 09:00:00'),

-- Viaje 6 (Ruta 2 Mérida-Progreso, cap 12): 3 confirmadas
('RES-2026-0019', 6, 2, 1,   55.00, 'CONFIRMADA', '2026-12-05 10:30:00'),
('RES-2026-0020', 6, 4, 2,   55.00, 'CONFIRMADA', '2026-12-06 12:15:00'),
('RES-2026-0021', 6, 8, 3,   55.00, 'CONFIRMADA', '2026-12-07 15:00:00'),

-- Viaje 7 (Ruta 3 Mérida-Tizimín, cap 40): 2 confirmadas + 1 pendiente de pago
('RES-2026-0022', 7, 9,  7, 350.00, 'CONFIRMADA', '2026-12-06 08:20:00'),
('RES-2026-0023', 7, 10, 8, 350.00, 'CONFIRMADA', '2026-12-07 11:45:00'),
('RES-2026-0024', 7, 4,  9, 350.00, 'PENDIENTE',  '2026-12-08 18:10:00'),

-- Viaje 8 (Ruta 1 Mérida-Valladolid, cap 18): 2 confirmadas
('RES-2026-0025', 8, 1,  1, 280.00, 'CONFIRMADA', '2026-12-08 10:00:00'),
('RES-2026-0026', 8, 5,  2, 280.00, 'CONFIRMADA', '2026-12-09 13:30:00'),

-- Viaje 9 (Ruta 4 Mérida-Cancún, cap 44): sin reservaciones (0)

-- Viaje 10 (Ruta 2 Mérida-Progreso, cap 12): únicamente 1 reservación cancelada (0 activas)
('RES-2026-0027', 10, 6, 1,  55.00, 'CANCELADA',  '2026-12-09 15:00:00');

-- ----------------------------------------------------------------------------
-- 10. PAGOS
-- ----------------------------------------------------------------------------
INSERT INTO pago (id_reservacion, fecha_pago, monto, metodo_pago, referencia_pago, estado_pago) VALUES
(1,  '2026-11-10 10:16:00', 280.00, 'TARJETA',       'TXN-88001', 'APROBADO'),
(2,  '2026-11-11 14:22:00', 280.00, 'TRANSFERENCIA', 'SPEI-88002', 'APROBADO'),
(3,  '2026-11-12 09:06:00', 280.00, 'EFECTIVO',      'TAQ-88003', 'APROBADO'),
(4,  '2026-11-14 18:31:00', 280.00, 'TARJETA',       'TXN-88004', 'APROBADO'),
(5,  '2026-11-15 11:02:00',  55.00, 'TARJETA',       'TXN-88005', 'APROBADO'),
(6,  '2026-11-16 12:12:00',  55.00, 'EFECTIVO',      'TAQ-88006', 'APROBADO'),
(7,  '2026-11-17 15:46:00',  55.00, 'TARJETA',       'TXN-88007', 'APROBADO'),
(8,  '2026-11-19 08:42:00', 350.00, 'TRANSFERENCIA', 'SPEI-88008', 'APROBADO'),
(9,  '2026-11-20 16:05:00', 350.00, 'TARJETA',       'TXN-88009', 'APROBADO'),
(10, '2026-11-21 19:16:00', 350.00, 'TARJETA',       'TXN-88010', 'APROBADO'),
(11, '2026-11-28 09:32:00', 580.00, 'TARJETA',       'TXN-88011', 'APROBADO'),
(12, '2026-11-29 13:21:00', 580.00, 'TRANSFERENCIA', 'SPEI-88012', 'APROBADO'),
(13, '2026-11-30 17:52:00', 580.00, 'EFECTIVO',      'TAQ-88013', 'APROBADO'),
(14, '2026-12-02 10:02:00', 280.00, 'TARJETA',       'TXN-88014', 'APROBADO'),
(15, '2026-12-03 11:26:00', 280.00, 'TARJETA',       'TXN-88015', 'APROBADO'),
(16, '2026-12-04 14:12:00', 280.00, 'EFECTIVO',      'TAQ-88016', 'APROBADO'),
(17, '2026-12-05 16:41:00', 280.00, 'TRANSFERENCIA', 'SPEI-88017', 'APROBADO'),
(18, '2026-12-06 09:05:00', 280.00, 'TARJETA',       'TXN-88018', 'REEMBOLSADO'),
(19, '2026-12-05 10:31:00',  55.00, 'TARJETA',       'TXN-88019', 'APROBADO'),
(20, '2026-12-06 12:16:00',  55.00, 'EFECTIVO',      'TAQ-88020', 'APROBADO'),
(21, '2026-12-07 15:01:00',  55.00, 'TARJETA',       'TXN-88021', 'APROBADO'),
(22, '2026-12-06 08:22:00', 350.00, 'TRANSFERENCIA', 'SPEI-88022', 'APROBADO'),
(23, '2026-12-07 11:46:00', 350.00, 'TARJETA',       'TXN-88023', 'APROBADO'),
-- La reservación 24 está PENDIENTE (aún sin pago registrado)
(25, '2026-12-08 10:02:00', 280.00, 'TARJETA',       'TXN-88025', 'APROBADO'),
(26, '2026-12-09 13:31:00', 280.00, 'EFECTIVO',      'TAQ-88026', 'APROBADO');

-- ----------------------------------------------------------------------------
-- 11. ACTUALIZACIÓN DE ESTADO DE VIAJES HISTÓRICOS YA CONCLUIDOS
-- ----------------------------------------------------------------------------
UPDATE viaje
SET estado_viaje = 'FINALIZADO'
WHERE id_viaje IN (1, 2, 3, 4);
