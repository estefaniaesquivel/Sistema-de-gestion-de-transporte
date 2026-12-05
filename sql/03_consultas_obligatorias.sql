-- ============================================================================
-- PROYECTO INTEGRADOR: SISTEMA DE GESTIÓN DE TRANSPORTE (EQUIPO 7)
-- ARCHIVO: 03_consultas_obligatorias.sql
-- DESCRIPCIÓN: Las 10 consultas SQL obligatorias en progresión de dificultad,
--              comentadas y compatibles con ONLY_FULL_GROUP_BY en MySQL 8.0.
-- PRERREQUISITO: Haber ejecutado 01_ddl_sistema_transporte.sql y
--                02_dml_datos_prueba.sql
-- ============================================================================

USE gestion_transporte;

-- ============================================================================
-- CONSULTA 1 (Básica - Selección y ordenamiento)
-- Objetivo: Listar vehículos por capacidad.
-- ============================================================================
SELECT
    id_vehiculo,
    numero_economico,
    placa,
    marca,
    modelo,
    anio,
    tipo_unidad,
    capacidad_pasajeros,
    estado_vehiculo
FROM vehiculo
ORDER BY capacidad_pasajeros DESC, numero_economico ASC;

-- ============================================================================
-- CONSULTA 2 (Básica/Intermedia - JOIN y orden secuencial)
-- Objetivo: Mostrar paradas de una ruta en orden.
-- Nota: Se consulta la ruta 'RUT-04' (Mérida CAME - Cancún Centro) para mostrar
--       sus 4 paradas ordenadas mediante la tabla asociativa ruta_parada.
-- ============================================================================
SELECT
    r.codigo_ruta,
    r.nombre_ruta,
    rp.numero_secuencia,
    p.nombre_parada,
    p.tipo_parada,
    c.nombre_ciudad,
    c.estado_entidad,
    rp.tiempo_desde_origen_min,
    rp.distancia_desde_origen_km
FROM ruta r
INNER JOIN ruta_parada rp ON r.id_ruta = rp.id_ruta
INNER JOIN parada p       ON rp.id_parada = p.id_parada
INNER JOIN ciudad c       ON p.id_ciudad = c.id_ciudad
WHERE r.codigo_ruta = 'RUT-04'
ORDER BY rp.numero_secuencia ASC;

-- ============================================================================
-- CONSULTA 3 (Intermedia - Filtros por rango de fecha y múltiples JOIN)
-- Objetivo: Consultar viajes por fecha.
-- Nota: Se utiliza un rango cerrado-abierto (>= y <) sobre fecha_hora_salida
--       para permitir el uso eficiente del índice idx_viaje_fecha_estado.
-- ============================================================================
SELECT
    v.id_viaje,
    r.codigo_ruta,
    r.nombre_ruta,
    v.fecha_hora_salida,
    v.fecha_hora_llegada_estimada,
    vh.numero_economico,
    vh.tipo_unidad,
    CONCAT(c.nombre, ' ', c.apellido_paterno) AS conductor,
    v.tarifa_viaje,
    v.estado_viaje
FROM viaje v
INNER JOIN ruta r       ON v.id_ruta = r.id_ruta
INNER JOIN vehiculo vh  ON v.id_vehiculo = vh.id_vehiculo
INNER JOIN conductor c  ON v.id_conductor = c.id_conductor
WHERE v.fecha_hora_salida >= '2026-12-10 00:00:00'
  AND v.fecha_hora_salida <  '2026-12-11 00:00:00'
ORDER BY v.fecha_hora_salida ASC;

-- ============================================================================
-- CONSULTA 4 (Intermedia - Historial de un pasajero)
-- Objetivo: Listar reservaciones de un pasajero.
-- Nota: Se muestra el historial completo de la pasajera con documento
--       'INE-900101' (Sofía Ek), incluyendo su pago aprobado si existe.
-- ============================================================================
SELECT
    CONCAT(p.nombre, ' ', p.apellido_paterno, ' ', IFNULL(p.apellido_materno, '')) AS pasajero,
    p.documento_identidad,
    res.codigo_reservacion,
    r.nombre_ruta,
    v.fecha_hora_salida,
    res.numero_asiento,
    res.precio_aplicado,
    res.estado_reservacion,
    COALESCE(SUM(CASE WHEN pg.estado_pago = 'APROBADO' THEN pg.monto ELSE 0 END), 0.00) AS total_pagado
FROM pasajero p
INNER JOIN reservacion res ON p.id_pasajero = res.id_pasajero
INNER JOIN viaje v         ON res.id_viaje = v.id_viaje
INNER JOIN ruta r          ON v.id_ruta = r.id_ruta
LEFT JOIN pago pg          ON res.id_reservacion = pg.id_reservacion
WHERE p.documento_identidad = 'INE-900101'
GROUP BY
    p.id_pasajero,
    p.nombre,
    p.apellido_paterno,
    p.apellido_materno,
    p.documento_identidad,
    res.id_reservacion,
    res.codigo_reservacion,
    r.nombre_ruta,
    v.fecha_hora_salida,
    res.numero_asiento,
    res.precio_aplicado,
    res.estado_reservacion
ORDER BY v.fecha_hora_salida DESC;

-- ============================================================================
-- CONSULTA 5 (Agregación - LEFT JOIN y COUNT)
-- Objetivo: Contar pasajeros por viaje.
-- Nota: Solo se contabilizan reservaciones activas (no canceladas). El LEFT JOIN
--       asegura que también aparezcan los viajes con 0 pasajeros.
-- ============================================================================
SELECT
    v.id_viaje,
    r.codigo_ruta,
    r.nombre_ruta,
    v.fecha_hora_salida,
    v.estado_viaje,
    vh.numero_economico,
    vh.capacidad_pasajeros,
    COUNT(res.id_reservacion) AS pasajeros_confirmados,
    (vh.capacidad_pasajeros - COUNT(res.id_reservacion)) AS asientos_disponibles,
    ROUND((COUNT(res.id_reservacion) / vh.capacidad_pasajeros) * 100, 2) AS porcentaje_ocupacion
FROM viaje v
INNER JOIN ruta r      ON v.id_ruta = r.id_ruta
INNER JOIN vehiculo vh ON v.id_vehiculo = vh.id_vehiculo
LEFT JOIN reservacion res
       ON v.id_viaje = res.id_viaje
      AND res.estado_reservacion IN ('PENDIENTE', 'CONFIRMADA', 'ABORDADA')
GROUP BY
    v.id_viaje,
    r.codigo_ruta,
    r.nombre_ruta,
    v.fecha_hora_salida,
    v.estado_viaje,
    vh.numero_economico,
    vh.capacidad_pasajeros
ORDER BY v.fecha_hora_salida ASC;

-- ============================================================================
-- CONSULTA 6 (Conjuntos / Ausencia de registros - LEFT JOIN ... IS NULL)
-- Objetivo: Encontrar viajes sin reservaciones (activas).
-- Nota: Incluye tanto viajes que nunca han recibido una reservación (viaje 9)
--       como aquellos cuya única reservación fue cancelada (viaje 10).
-- ============================================================================
SELECT
    v.id_viaje,
    r.codigo_ruta,
    r.nombre_ruta,
    v.fecha_hora_salida,
    vh.numero_economico,
    vh.capacidad_pasajeros,
    v.estado_viaje
FROM viaje v
INNER JOIN ruta r      ON v.id_ruta = r.id_ruta
INNER JOIN vehiculo vh ON v.id_vehiculo = vh.id_vehiculo
LEFT JOIN reservacion res
       ON v.id_viaje = res.id_viaje
      AND res.estado_reservacion <> 'CANCELADA'
WHERE res.id_reservacion IS NULL
  AND v.estado_viaje <> 'CANCELADO'
ORDER BY v.fecha_hora_salida ASC;

-- ============================================================================
-- CONSULTA 7 (Agregación y filtro temporal por conductor)
-- Objetivo: Obtener conductores con más viajes en un periodo.
-- Periodo analizado: Noviembre y Diciembre de 2026 (excluyendo cancelados).
-- ============================================================================
SELECT
    c.id_conductor,
    c.numero_licencia,
    CONCAT(c.nombre, ' ', c.apellido_paterno, ' ', IFNULL(c.apellido_materno, '')) AS conductor,
    COUNT(v.id_viaje) AS total_viajes,
    SUM(CASE WHEN v.estado_viaje = 'FINALIZADO' THEN 1 ELSE 0 END) AS viajes_finalizados,
    SUM(CASE WHEN v.estado_viaje = 'PROGRAMADO' THEN 1 ELSE 0 END) AS viajes_programados
FROM conductor c
INNER JOIN viaje v ON c.id_conductor = v.id_conductor
WHERE v.fecha_hora_salida >= '2026-11-01 00:00:00'
  AND v.fecha_hora_salida <  '2027-01-01 00:00:00'
  AND v.estado_viaje <> 'CANCELADO'
GROUP BY
    c.id_conductor,
    c.numero_licencia,
    c.nombre,
    c.apellido_paterno,
    c.apellido_materno
HAVING COUNT(v.id_viaje) >= 1
ORDER BY total_viajes DESC, conductor ASC;

-- ============================================================================
-- CONSULTA 8 (Ranking de demanda por ruta)
-- Objetivo: Identificar rutas más utilizadas.
-- Nota: Ordena las rutas por total de pasajeros activos y total de salidas.
-- ============================================================================
SELECT
    r.id_ruta,
    r.codigo_ruta,
    r.nombre_ruta,
    COUNT(DISTINCT v.id_viaje) AS total_viajes_operados,
    COUNT(res.id_reservacion) AS total_pasajeros_atendidos
FROM ruta r
LEFT JOIN viaje v
       ON r.id_ruta = v.id_ruta
      AND v.estado_viaje <> 'CANCELADO'
LEFT JOIN reservacion res
       ON v.id_viaje = res.id_viaje
      AND res.estado_reservacion IN ('PENDIENTE', 'CONFIRMADA', 'ABORDADA')
GROUP BY
    r.id_ruta,
    r.codigo_ruta,
    r.nombre_ruta
ORDER BY total_pasajeros_atendidos DESC, total_viajes_operados DESC;

-- ============================================================================
-- CONSULTA 9 (Avanzada - CTE y agregación en dos niveles)
-- Objetivo: Calcular ocupación promedio por ruta.
-- Nota: Primero se calcula el % de ocupación de cada viaje individual en un CTE
--       y después se promedia por ruta para evitar sesgos por tamaño de flota.
-- ============================================================================
WITH ocupacion_viaje AS (
    SELECT
        v.id_viaje,
        v.id_ruta,
        vh.capacidad_pasajeros,
        COUNT(res.id_reservacion) AS asientos_ocupados,
        (COUNT(res.id_reservacion) / vh.capacidad_pasajeros) * 100.0 AS pct_ocupacion
    FROM viaje v
    INNER JOIN vehiculo vh ON v.id_vehiculo = vh.id_vehiculo
    LEFT JOIN reservacion res
           ON v.id_viaje = res.id_viaje
          AND res.estado_reservacion IN ('PENDIENTE', 'CONFIRMADA', 'ABORDADA')
    WHERE v.estado_viaje <> 'CANCELADO'
    GROUP BY v.id_viaje, v.id_ruta, vh.capacidad_pasajeros
)
SELECT
    r.codigo_ruta,
    r.nombre_ruta,
    COUNT(ov.id_viaje) AS viajes_evaluados,
    SUM(ov.asientos_ocupados) AS total_pasajeros,
    SUM(ov.capacidad_pasajeros) AS capacidad_ofertada_total,
    ROUND(AVG(ov.pct_ocupacion), 2) AS ocupacion_promedio_por_viaje_pct
FROM ruta r
INNER JOIN ocupacion_viaje ov ON r.id_ruta = ov.id_ruta
GROUP BY r.id_ruta, r.codigo_ruta, r.nombre_ruta
ORDER BY ocupacion_promedio_por_viaje_pct DESC;

-- ============================================================================
-- CONSULTA 10 (Avanzada - Reporte gerencial de viajes e ingresos por periodo)
-- Objetivo: Reporte de viajes e ingresos por periodo (mes y ruta).
-- Nota: Se pre-agregan pagos aprobados por reservación para evitar duplicar
--       montos en caso de pagos parciales, y luego se consolida por mes y ruta.
-- ============================================================================
WITH pagos_por_reservacion AS (
    SELECT
        id_reservacion,
        SUM(CASE WHEN estado_pago = 'APROBADO' THEN monto ELSE 0 END) AS monto_cobrado
    FROM pago
    GROUP BY id_reservacion
),
resumen_por_viaje AS (
    SELECT
        v.id_viaje,
        v.id_ruta,
        DATE_FORMAT(v.fecha_hora_salida, '%Y-%m') AS periodo_mes,
        COUNT(res.id_reservacion) AS pasajeros_activos,
        COALESCE(SUM(res.precio_aplicado), 0.00) AS ingreso_esperado,
        COALESCE(SUM(ppr.monto_cobrado), 0.00) AS ingreso_cobrado
    FROM viaje v
    LEFT JOIN reservacion res
           ON v.id_viaje = res.id_viaje
          AND res.estado_reservacion IN ('PENDIENTE', 'CONFIRMADA', 'ABORDADA')
    LEFT JOIN pagos_por_reservacion ppr
           ON res.id_reservacion = ppr.id_reservacion
    WHERE v.estado_viaje <> 'CANCELADO'
      AND v.fecha_hora_salida >= '2026-11-01 00:00:00'
      AND v.fecha_hora_salida <  '2027-01-01 00:00:00'
    GROUP BY
        v.id_viaje,
        v.id_ruta,
        DATE_FORMAT(v.fecha_hora_salida, '%Y-%m')
)
SELECT
    rv.periodo_mes,
    r.codigo_ruta,
    r.nombre_ruta,
    COUNT(rv.id_viaje) AS total_viajes,
    SUM(rv.pasajeros_activos) AS total_pasajeros,
    SUM(rv.ingreso_esperado) AS ingresos_reservados_mxn,
    SUM(rv.ingreso_cobrado) AS ingresos_cobrados_mxn,
    (SUM(rv.ingreso_esperado) - SUM(rv.ingreso_cobrado)) AS saldo_por_cobrar_mxn
FROM resumen_por_viaje rv
INNER JOIN ruta r ON rv.id_ruta = r.id_ruta
GROUP BY
    rv.periodo_mes,
    r.id_ruta,
    r.codigo_ruta,
    r.nombre_ruta
ORDER BY rv.periodo_mes ASC, ingresos_cobrados_mxn DESC;
