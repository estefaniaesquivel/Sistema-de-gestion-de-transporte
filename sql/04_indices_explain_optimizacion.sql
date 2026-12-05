-- ============================================================================
-- PROYECTO INTEGRADOR: SISTEMA DE GESTIÓN DE TRANSPORTE (EQUIPO 7)
-- ARCHIVO: 04_indices_explain_optimizacion.sql
-- DESCRIPCIÓN: Consultas de verificación de índices y planes de ejecución
--              (EXPLAIN / EXPLAIN FORMAT=TREE) para evidenciar optimización.
-- ============================================================================

USE gestion_transporte;

-- 1. Ver todos los índices creados en las tablas principales
SHOW INDEX FROM viaje;
SHOW INDEX FROM reservacion;
SHOW INDEX FROM pasajero;

-- ============================================================================
-- CASO A: Optimización de búsqueda por rango de fechas (Consulta 3)
-- ============================================================================

-- A1. FORMA NO ÓPTIMA (No SARGable): Aplicar función DATE() sobre la columna
-- impide que MySQL utilice el índice idx_viaje_fecha_estado.
EXPLAIN
SELECT v.id_viaje, v.id_ruta, v.fecha_hora_salida, v.estado_viaje
FROM viaje v
WHERE DATE(v.fecha_hora_salida) = '2026-12-10';

-- A2. FORMA ÓPTIMA (SARGable): Usar rango cerrado-abierto permite type = range
-- utilizando el índice idx_viaje_fecha_estado.
EXPLAIN
SELECT v.id_viaje, v.id_ruta, v.fecha_hora_salida, v.estado_viaje
FROM viaje v
WHERE v.fecha_hora_salida >= '2026-12-10 00:00:00'
  AND v.fecha_hora_salida <  '2026-12-11 00:00:00';

-- ============================================================================
-- CASO B: Uso del índice cubriente en reservacion (Consulta 5)
-- ============================================================================
-- Verifica que el conteo por viaje y estado aprovecha idx_reservacion_viaje_estado
-- (Using index / Using where).
EXPLAIN
SELECT
    v.id_viaje,
    COUNT(res.id_reservacion) AS pasajeros_confirmados
FROM viaje v
LEFT JOIN reservacion res
       ON v.id_viaje = res.id_viaje
      AND res.estado_reservacion IN ('PENDIENTE', 'CONFIRMADA', 'ABORDADA')
GROUP BY v.id_viaje;

-- ============================================================================
-- CASO C: Verificación de índice para validación de traslape de vehículo
-- ============================================================================
-- Simula la consulta interna que ejecuta el trigger trg_viaje_before_insert,
-- demostrando el uso de idx_viaje_vehiculo_horario.
EXPLAIN
SELECT COUNT(*)
FROM viaje v
WHERE v.id_vehiculo = 1
  AND v.estado_viaje IN ('PROGRAMADO', 'EN_CURSO')
  AND '2026-12-15 08:00:00' < v.fecha_hora_llegada_estimada
  AND '2026-12-15 11:00:00' > v.fecha_hora_salida;

-- ============================================================================
-- CASO D: Plan detallado en árbol (MySQL 8.0) para reporte de ingresos
-- ============================================================================
EXPLAIN FORMAT=TREE
SELECT
    c.id_conductor,
    CONCAT(c.nombre, ' ', c.apellido_paterno) AS conductor,
    COUNT(v.id_viaje) AS total_viajes
FROM conductor c
INNER JOIN viaje v ON c.id_conductor = v.id_conductor
WHERE v.fecha_hora_salida >= '2026-11-01 00:00:00'
  AND v.fecha_hora_salida <  '2027-01-01 00:00:00'
  AND v.estado_viaje <> 'CANCELADO'
GROUP BY c.id_conductor, c.nombre, c.apellido_paterno;
