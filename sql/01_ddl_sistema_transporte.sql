-- ============================================================================
-- PROYECTO INTEGRADOR: SISTEMA DE GESTIÓN DE TRANSPORTE (EQUIPO 7)
-- ARCHIVO: 01_ddl_sistema_transporte.sql
-- DESCRIPCIÓN: Script DDL completo para crear la base de datos, tablas,
--              claves primarias, claves foráneas, restricciones de dominio,
--              índices adicionales de optimización y triggers de negocio.
-- MOTOR OBJETIVO: MySQL 8.0+
-- ============================================================================

DROP DATABASE IF EXISTS gestion_transporte;
CREATE DATABASE gestion_transporte
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE gestion_transporte;

-- ----------------------------------------------------------------------------
-- 1. TABLA: ciudad
-- Propósito: Catálogo geográfico normalizado (3FN) para evitar dependencias
--            transitivas entre ciudad y estado dentro de la tabla parada.
-- ----------------------------------------------------------------------------
CREATE TABLE ciudad (
    id_ciudad      INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    nombre_ciudad  VARCHAR(80) NOT NULL,
    estado_entidad VARCHAR(80) NOT NULL,
    CONSTRAINT uk_ciudad_nombre_estado UNIQUE (nombre_ciudad, estado_entidad)
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 2. TABLA: parada
-- Propósito: Terminales, paradores o puntos de ascenso/descenso autorizados.
-- Relación: ciudad (1) : (N) parada
-- ----------------------------------------------------------------------------
CREATE TABLE parada (
    id_parada      INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    id_ciudad      INT UNSIGNED NOT NULL,
    nombre_parada  VARCHAR(120) NOT NULL,
    tipo_parada    ENUM('TERMINAL', 'PARADOR', 'CASETA') NOT NULL DEFAULT 'TERMINAL',
    direccion      VARCHAR(200) NOT NULL,
    activo         TINYINT(1) NOT NULL DEFAULT 1,
    CONSTRAINT fk_parada_ciudad
        FOREIGN KEY (id_ciudad) REFERENCES ciudad(id_ciudad)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT uk_parada_ciudad_nombre UNIQUE (id_ciudad, nombre_parada),
    CONSTRAINT chk_parada_activo CHECK (activo IN (0, 1))
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 3. TABLA: ruta
-- Propósito: Catálogo de rutas comerciales ofrecidas por la empresa.
-- ----------------------------------------------------------------------------
CREATE TABLE ruta (
    id_ruta                INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    codigo_ruta            VARCHAR(20) NOT NULL,
    nombre_ruta            VARCHAR(120) NOT NULL,
    distancia_total_km     DECIMAL(7,2) NOT NULL,
    duracion_estimada_min  SMALLINT UNSIGNED NOT NULL,
    tarifa_base            DECIMAL(10,2) NOT NULL,
    activa                 TINYINT(1) NOT NULL DEFAULT 1,
    CONSTRAINT uk_ruta_codigo UNIQUE (codigo_ruta),
    CONSTRAINT chk_ruta_distancia CHECK (distancia_total_km > 0),
    CONSTRAINT chk_ruta_duracion CHECK (duracion_estimada_min > 0),
    CONSTRAINT chk_ruta_tarifa CHECK (tarifa_base > 0),
    CONSTRAINT chk_ruta_activa CHECK (activa IN (0, 1))
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 4. TABLA ASOCIATIVA: ruta_parada
-- Propósito: Resuelve la relación N:M entre ruta y parada, conservando el
--            orden secuencial de cada parada dentro de la ruta.
-- Relaciones: ruta (1) : (N) ruta_parada | parada (1) : (N) ruta_parada
-- ----------------------------------------------------------------------------
CREATE TABLE ruta_parada (
    id_ruta                    INT UNSIGNED NOT NULL,
    id_parada                  INT UNSIGNED NOT NULL,
    numero_secuencia           TINYINT UNSIGNED NOT NULL,
    tiempo_desde_origen_min    SMALLINT UNSIGNED NOT NULL DEFAULT 0,
    distancia_desde_origen_km  DECIMAL(7,2) NOT NULL DEFAULT 0.00,
    PRIMARY KEY (id_ruta, id_parada),
    CONSTRAINT uk_ruta_secuencia UNIQUE (id_ruta, numero_secuencia),
    CONSTRAINT fk_rutaparada_ruta
        FOREIGN KEY (id_ruta) REFERENCES ruta(id_ruta)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    CONSTRAINT fk_rutaparada_parada
        FOREIGN KEY (id_parada) REFERENCES parada(id_parada)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT chk_rutaparada_secuencia CHECK (numero_secuencia >= 1),
    CONSTRAINT chk_rutaparada_distancia CHECK (distancia_desde_origen_km >= 0)
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 5. TABLA: vehiculo
-- Propósito: Flota de unidades disponibles para operar viajes.
-- ----------------------------------------------------------------------------
CREATE TABLE vehiculo (
    id_vehiculo          INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    numero_economico     VARCHAR(20) NOT NULL,
    placa                VARCHAR(15) NOT NULL,
    marca                VARCHAR(50) NOT NULL,
    modelo               VARCHAR(50) NOT NULL,
    anio                 SMALLINT UNSIGNED NOT NULL,
    tipo_unidad          ENUM('AUTOBUS', 'SPRINTER', 'VAN') NOT NULL DEFAULT 'AUTOBUS',
    capacidad_pasajeros  SMALLINT UNSIGNED NOT NULL,
    estado_vehiculo      ENUM('ACTIVO', 'MANTENIMIENTO', 'BAJA') NOT NULL DEFAULT 'ACTIVO',
    CONSTRAINT uk_vehiculo_economico UNIQUE (numero_economico),
    CONSTRAINT uk_vehiculo_placa UNIQUE (placa),
    CONSTRAINT chk_vehiculo_anio CHECK (anio BETWEEN 2000 AND 2035),
    CONSTRAINT chk_vehiculo_capacidad CHECK (capacidad_pasajeros BETWEEN 1 AND 80)
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 6. TABLA: conductor
-- Propósito: Operadores autorizados con licencia vigente para conducir viajes.
-- ----------------------------------------------------------------------------
CREATE TABLE conductor (
    id_conductor                INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    numero_licencia             VARCHAR(30) NOT NULL,
    nombre                      VARCHAR(60) NOT NULL,
    apellido_paterno            VARCHAR(60) NOT NULL,
    apellido_materno            VARCHAR(60) NULL,
    telefono                    VARCHAR(20) NOT NULL,
    email                       VARCHAR(120) NOT NULL,
    fecha_contratacion          DATE NOT NULL,
    fecha_vencimiento_licencia  DATE NOT NULL,
    estado_conductor            ENUM('ACTIVO', 'INACTIVO', 'SUSPENDIDO') NOT NULL DEFAULT 'ACTIVO',
    CONSTRAINT uk_conductor_licencia UNIQUE (numero_licencia),
    CONSTRAINT uk_conductor_email UNIQUE (email),
    CONSTRAINT chk_conductor_fechas CHECK (fecha_vencimiento_licencia > fecha_contratacion)
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 7. TABLA: viaje
-- Propósito: Salidas programadas e historial operativo asignando ruta,
--            vehículo y conductor en un intervalo de tiempo específico.
-- Relaciones: ruta 1:N viaje | vehiculo 1:N viaje | conductor 1:N viaje
-- ----------------------------------------------------------------------------
CREATE TABLE viaje (
    id_viaje                    INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    id_ruta                     INT UNSIGNED NOT NULL,
    id_vehiculo                 INT UNSIGNED NOT NULL,
    id_conductor                INT UNSIGNED NOT NULL,
    fecha_hora_salida           DATETIME NOT NULL,
    fecha_hora_llegada_estimada DATETIME NOT NULL,
    tarifa_viaje                DECIMAL(10,2) NOT NULL,
    estado_viaje                ENUM('PROGRAMADO', 'EN_CURSO', 'FINALIZADO', 'CANCELADO') NOT NULL DEFAULT 'PROGRAMADO',
    observaciones               VARCHAR(255) NULL,
    CONSTRAINT fk_viaje_ruta
        FOREIGN KEY (id_ruta) REFERENCES ruta(id_ruta)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT fk_viaje_vehiculo
        FOREIGN KEY (id_vehiculo) REFERENCES vehiculo(id_vehiculo)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT fk_viaje_conductor
        FOREIGN KEY (id_conductor) REFERENCES conductor(id_conductor)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT chk_viaje_horarios CHECK (fecha_hora_llegada_estimada > fecha_hora_salida),
    CONSTRAINT chk_viaje_tarifa CHECK (tarifa_viaje > 0)
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 8. TABLA: pasajero
-- Propósito: Clientes registrados que pueden realizar reservaciones.
-- ----------------------------------------------------------------------------
CREATE TABLE pasajero (
    id_pasajero          INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    documento_identidad  VARCHAR(25) NOT NULL,
    nombre               VARCHAR(60) NOT NULL,
    apellido_paterno     VARCHAR(60) NOT NULL,
    apellido_materno     VARCHAR(60) NULL,
    telefono             VARCHAR(20) NOT NULL,
    email                VARCHAR(120) NULL,
    fecha_nacimiento     DATE NOT NULL,
    fecha_registro       DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uk_pasajero_documento UNIQUE (documento_identidad)
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 9. TABLA ASOCIATIVA: reservacion
-- Propósito: Resuelve la relación N:M entre pasajero y viaje, asignando
--            asiento, estado y conservando el precio histórico aplicado.
-- Relaciones: viaje 1:N reservacion | pasajero 1:N reservacion
-- ----------------------------------------------------------------------------
CREATE TABLE reservacion (
    id_reservacion      INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    codigo_reservacion  VARCHAR(20) NOT NULL,
    id_viaje            INT UNSIGNED NOT NULL,
    id_pasajero         INT UNSIGNED NOT NULL,
    numero_asiento      SMALLINT UNSIGNED NOT NULL,
    precio_aplicado     DECIMAL(10,2) NOT NULL,
    estado_reservacion  ENUM('PENDIENTE', 'CONFIRMADA', 'ABORDADA', 'CANCELADA') NOT NULL DEFAULT 'PENDIENTE',
    fecha_reservacion   DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uk_reservacion_codigo UNIQUE (codigo_reservacion),
    CONSTRAINT fk_reservacion_viaje
        FOREIGN KEY (id_viaje) REFERENCES viaje(id_viaje)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT fk_reservacion_pasajero
        FOREIGN KEY (id_pasajero) REFERENCES pasajero(id_pasajero)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT chk_reservacion_asiento CHECK (numero_asiento >= 1),
    CONSTRAINT chk_reservacion_precio CHECK (precio_aplicado >= 0)
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 10. TABLA: pago
-- Propósito: Registra los pagos asociados a cada reservación para control
--            financiero y reportes de ingresos por periodo.
-- Relación: reservacion (1) : (N) pago
-- ----------------------------------------------------------------------------
CREATE TABLE pago (
    id_pago          INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    id_reservacion   INT UNSIGNED NOT NULL,
    fecha_pago       DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    monto            DECIMAL(10,2) NOT NULL,
    metodo_pago      ENUM('EFECTIVO', 'TARJETA', 'TRANSFERENCIA') NOT NULL,
    referencia_pago  VARCHAR(50) NULL,
    estado_pago      ENUM('APROBADO', 'REEMBOLSADO') NOT NULL DEFAULT 'APROBADO',
    CONSTRAINT fk_pago_reservacion
        FOREIGN KEY (id_reservacion) REFERENCES reservacion(id_reservacion)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT chk_pago_monto CHECK (monto > 0)
) ENGINE=InnoDB;

-- ============================================================================
-- ÍNDICES ADICIONALES DE OPTIMIZACIÓN (Mínimo 3 requeridos, 5 implementados)
-- ============================================================================

-- Índice 1: Acelera consultas de viajes por rango de fechas y estado (Consultas 3, 7, 10)
CREATE INDEX idx_viaje_fecha_estado
    ON viaje (fecha_hora_salida, estado_viaje);

-- Índice 2: Optimiza validación de traslape de horarios por vehículo
CREATE INDEX idx_viaje_vehiculo_horario
    ON viaje (id_vehiculo, estado_viaje, fecha_hora_salida, fecha_hora_llegada_estimada);

-- Índice 3: Optimiza validación de traslape de horarios por conductor y Consulta 7
CREATE INDEX idx_viaje_conductor_horario
    ON viaje (id_conductor, estado_viaje, fecha_hora_salida, fecha_hora_llegada_estimada);

-- Índice 4: Índice cubriente para conteo de ocupación, cupo y asientos activos (Consultas 5, 6, 9)
CREATE INDEX idx_reservacion_viaje_estado
    ON reservacion (id_viaje, estado_reservacion, numero_asiento);

-- Índice 5: Optimiza búsqueda y ordenamiento de pasajeros por apellidos
CREATE INDEX idx_pasajero_apellidos_nombre
    ON pasajero (apellido_paterno, apellido_materno, nombre);

-- ============================================================================
-- TRIGGERS DE REGLAS DE NEGOCIO
-- 1. No traslape de vehículo ni conductor en viajes programados / en curso.
-- 2. Validación de disponibilidad de vehículo y conductor activos.
-- 3. Validación de capacidad máxima de pasajeros y asiento único activo.
-- ============================================================================

DELIMITER //

CREATE TRIGGER trg_viaje_before_insert
BEFORE INSERT ON viaje
FOR EACH ROW
BEGIN
    DECLARE v_estado_vehiculo VARCHAR(20);
    DECLARE v_estado_conductor VARCHAR(20);
    DECLARE v_traslape_vehiculo INT DEFAULT 0;
    DECLARE v_traslape_conductor INT DEFAULT 0;

    IF NEW.estado_viaje IN ('PROGRAMADO', 'EN_CURSO') THEN
        SELECT estado_vehiculo INTO v_estado_vehiculo
        FROM vehiculo
        WHERE id_vehiculo = NEW.id_vehiculo;

        IF v_estado_vehiculo <> 'ACTIVO' THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Error de negocio: El vehiculo asignado no se encuentra ACTIVO.';
        END IF;

        SELECT estado_conductor INTO v_estado_conductor
        FROM conductor
        WHERE id_conductor = NEW.id_conductor;

        IF v_estado_conductor <> 'ACTIVO' THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Error de negocio: El conductor asignado no se encuentra ACTIVO.';
        END IF;

        SELECT COUNT(*) INTO v_traslape_vehiculo
        FROM viaje v
        WHERE v.id_vehiculo = NEW.id_vehiculo
          AND v.estado_viaje IN ('PROGRAMADO', 'EN_CURSO')
          AND NEW.fecha_hora_salida < v.fecha_hora_llegada_estimada
          AND NEW.fecha_hora_llegada_estimada > v.fecha_hora_salida;

        IF v_traslape_vehiculo > 0 THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Error de negocio: El vehiculo ya tiene un viaje programado que se traslapa en ese horario.';
        END IF;

        SELECT COUNT(*) INTO v_traslape_conductor
        FROM viaje v
        WHERE v.id_conductor = NEW.id_conductor
          AND v.estado_viaje IN ('PROGRAMADO', 'EN_CURSO')
          AND NEW.fecha_hora_salida < v.fecha_hora_llegada_estimada
          AND NEW.fecha_hora_llegada_estimada > v.fecha_hora_salida;

        IF v_traslape_conductor > 0 THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Error de negocio: El conductor ya tiene un viaje programado que se traslapa en ese horario.';
        END IF;
    END IF;
END //

CREATE TRIGGER trg_viaje_before_update
BEFORE UPDATE ON viaje
FOR EACH ROW
BEGIN
    DECLARE v_estado_vehiculo VARCHAR(20);
    DECLARE v_estado_conductor VARCHAR(20);
    DECLARE v_traslape_vehiculo INT DEFAULT 0;
    DECLARE v_traslape_conductor INT DEFAULT 0;

    IF NEW.estado_viaje IN ('PROGRAMADO', 'EN_CURSO') THEN
        SELECT estado_vehiculo INTO v_estado_vehiculo
        FROM vehiculo
        WHERE id_vehiculo = NEW.id_vehiculo;

        IF v_estado_vehiculo <> 'ACTIVO' THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Error de negocio: El vehiculo asignado no se encuentra ACTIVO.';
        END IF;

        SELECT estado_conductor INTO v_estado_conductor
        FROM conductor
        WHERE id_conductor = NEW.id_conductor;

        IF v_estado_conductor <> 'ACTIVO' THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Error de negocio: El conductor asignado no se encuentra ACTIVO.';
        END IF;

        SELECT COUNT(*) INTO v_traslape_vehiculo
        FROM viaje v
        WHERE v.id_vehiculo = NEW.id_vehiculo
          AND v.id_viaje <> NEW.id_viaje
          AND v.estado_viaje IN ('PROGRAMADO', 'EN_CURSO')
          AND NEW.fecha_hora_salida < v.fecha_hora_llegada_estimada
          AND NEW.fecha_hora_llegada_estimada > v.fecha_hora_salida;

        IF v_traslape_vehiculo > 0 THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Error de negocio: El vehiculo ya tiene un viaje programado que se traslapa en ese horario.';
        END IF;

        SELECT COUNT(*) INTO v_traslape_conductor
        FROM viaje v
        WHERE v.id_conductor = NEW.id_conductor
          AND v.id_viaje <> NEW.id_viaje
          AND v.estado_viaje IN ('PROGRAMADO', 'EN_CURSO')
          AND NEW.fecha_hora_salida < v.fecha_hora_llegada_estimada
          AND NEW.fecha_hora_llegada_estimada > v.fecha_hora_salida;

        IF v_traslape_conductor > 0 THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Error de negocio: El conductor ya tiene un viaje programado que se traslapa en ese horario.';
        END IF;
    END IF;
END //

CREATE TRIGGER trg_reservacion_before_insert
BEFORE INSERT ON reservacion
FOR EACH ROW
BEGIN
    DECLARE v_capacidad SMALLINT UNSIGNED;
    DECLARE v_estado_viaje VARCHAR(20);
    DECLARE v_ocupados INT DEFAULT 0;
    DECLARE v_asiento_ocupado INT DEFAULT 0;

    IF NEW.estado_reservacion <> 'CANCELADA' THEN
        SELECT vh.capacidad_pasajeros, vj.estado_viaje
          INTO v_capacidad, v_estado_viaje
        FROM viaje vj
        INNER JOIN vehiculo vh ON vj.id_vehiculo = vh.id_vehiculo
        WHERE vj.id_viaje = NEW.id_viaje;

        IF v_estado_viaje IN ('FINALIZADO', 'CANCELADO') THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Error de negocio: No se pueden crear reservaciones en un viaje finalizado o cancelado.';
        END IF;

        SELECT COUNT(*) INTO v_ocupados
        FROM reservacion r
        WHERE r.id_viaje = NEW.id_viaje
          AND r.estado_reservacion <> 'CANCELADA';

        IF v_ocupados >= v_capacidad THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Error de negocio: El viaje ha alcanzado su capacidad maxima de pasajeros.';
        END IF;

        IF NEW.numero_asiento > v_capacidad THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Error de negocio: El numero de asiento excede la capacidad del vehiculo.';
        END IF;

        SELECT COUNT(*) INTO v_asiento_ocupado
        FROM reservacion r
        WHERE r.id_viaje = NEW.id_viaje
          AND r.numero_asiento = NEW.numero_asiento
          AND r.estado_reservacion <> 'CANCELADA';

        IF v_asiento_ocupado > 0 THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Error de negocio: El asiento seleccionado ya se encuentra reservado en este viaje.';
        END IF;
    END IF;
END //

CREATE TRIGGER trg_reservacion_before_update
BEFORE UPDATE ON reservacion
FOR EACH ROW
BEGIN
    DECLARE v_capacidad SMALLINT UNSIGNED;
    DECLARE v_estado_viaje VARCHAR(20);
    DECLARE v_ocupados INT DEFAULT 0;
    DECLARE v_asiento_ocupado INT DEFAULT 0;

    IF NEW.estado_reservacion <> 'CANCELADA'
       AND (OLD.estado_reservacion = 'CANCELADA'
            OR NEW.numero_asiento <> OLD.numero_asiento
            OR NEW.id_viaje <> OLD.id_viaje) THEN

        SELECT vh.capacidad_pasajeros, vj.estado_viaje
          INTO v_capacidad, v_estado_viaje
        FROM viaje vj
        INNER JOIN vehiculo vh ON vj.id_vehiculo = vh.id_vehiculo
        WHERE vj.id_viaje = NEW.id_viaje;

        IF v_estado_viaje IN ('FINALIZADO', 'CANCELADO') THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Error de negocio: No se pueden reactivar o mover reservaciones hacia un viaje finalizado o cancelado.';
        END IF;

        SELECT COUNT(*) INTO v_ocupados
        FROM reservacion r
        WHERE r.id_viaje = NEW.id_viaje
          AND r.id_reservacion <> NEW.id_reservacion
          AND r.estado_reservacion <> 'CANCELADA';

        IF v_ocupados >= v_capacidad THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Error de negocio: El viaje ha alcanzado su capacidad maxima de pasajeros.';
        END IF;

        IF NEW.numero_asiento > v_capacidad THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Error de negocio: El numero de asiento excede la capacidad del vehiculo.';
        END IF;

        SELECT COUNT(*) INTO v_asiento_ocupado
        FROM reservacion r
        WHERE r.id_viaje = NEW.id_viaje
          AND r.id_reservacion <> NEW.id_reservacion
          AND r.numero_asiento = NEW.numero_asiento
          AND r.estado_reservacion <> 'CANCELADA';

        IF v_asiento_ocupado > 0 THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Error de negocio: El asiento seleccionado ya se encuentra reservado en este viaje.';
        END IF;
    END IF;
END //

DELIMITER ;
