-- MySQL dump 10.13  Distrib 8.0.42, for Win64 (x86_64)
--
-- Host: localhost    Database: gestion_transporte
-- ------------------------------------------------------
-- Server version	8.0.46

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `ciudad`
--

DROP TABLE IF EXISTS `ciudad`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `ciudad` (
  `id_ciudad` int unsigned NOT NULL AUTO_INCREMENT,
  `nombre_ciudad` varchar(80) COLLATE utf8mb4_unicode_ci NOT NULL,
  `estado_entidad` varchar(80) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id_ciudad`),
  UNIQUE KEY `uk_ciudad_nombre_estado` (`nombre_ciudad`,`estado_entidad`)
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `ciudad`
--

LOCK TABLES `ciudad` WRITE;
/*!40000 ALTER TABLE `ciudad` DISABLE KEYS */;
INSERT INTO `ciudad` VALUES (6,'Cancún','Quintana Roo'),(5,'Izamal','Yucatán'),(1,'Mérida','Yucatán'),(2,'Progreso','Yucatán'),(4,'Tizimín','Yucatán'),(3,'Valladolid','Yucatán');
/*!40000 ALTER TABLE `ciudad` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `conductor`
--

DROP TABLE IF EXISTS `conductor`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `conductor` (
  `id_conductor` int unsigned NOT NULL AUTO_INCREMENT,
  `numero_licencia` varchar(30) COLLATE utf8mb4_unicode_ci NOT NULL,
  `nombre` varchar(60) COLLATE utf8mb4_unicode_ci NOT NULL,
  `apellido_paterno` varchar(60) COLLATE utf8mb4_unicode_ci NOT NULL,
  `apellido_materno` varchar(60) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `telefono` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `email` varchar(120) COLLATE utf8mb4_unicode_ci NOT NULL,
  `fecha_contratacion` date NOT NULL,
  `fecha_vencimiento_licencia` date NOT NULL,
  `estado_conductor` enum('ACTIVO','INACTIVO','SUSPENDIDO') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'ACTIVO',
  PRIMARY KEY (`id_conductor`),
  UNIQUE KEY `uk_conductor_licencia` (`numero_licencia`),
  UNIQUE KEY `uk_conductor_email` (`email`),
  CONSTRAINT `chk_conductor_fechas` CHECK ((`fecha_vencimiento_licencia` > `fecha_contratacion`))
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `conductor`
--

LOCK TABLES `conductor` WRITE;
/*!40000 ALTER TABLE `conductor` DISABLE KEYS */;
INSERT INTO `conductor` VALUES (1,'LIC-YUC-1001','Carlos','Pech','Canul','9991234501','cpech@transporteyucatan.mx','2021-03-15','2028-03-15','ACTIVO'),(2,'LIC-YUC-1002','Laura','Dzib','Poot','9991234502','ldzib@transporteyucatan.mx','2022-06-01','2028-06-01','ACTIVO'),(3,'LIC-YUC-1003','Roberto','Canché','Balam','9851234503','rcanche@transporteyucatan.mx','2020-11-10','2027-11-10','ACTIVO'),(4,'LIC-YUC-1004','Ana','Chan','May','9861234504','achan@transporteyucatan.mx','2023-01-20','2029-01-20','ACTIVO'),(5,'LIC-YUC-1005','Javier','Ku','Chuc','9991234505','jku@transporteyucatan.mx','2019-08-05','2027-08-05','INACTIVO');
/*!40000 ALTER TABLE `conductor` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `pago`
--

DROP TABLE IF EXISTS `pago`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `pago` (
  `id_pago` int unsigned NOT NULL AUTO_INCREMENT,
  `id_reservacion` int unsigned NOT NULL,
  `fecha_pago` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `monto` decimal(10,2) NOT NULL,
  `metodo_pago` enum('EFECTIVO','TARJETA','TRANSFERENCIA') COLLATE utf8mb4_unicode_ci NOT NULL,
  `referencia_pago` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `estado_pago` enum('APROBADO','REEMBOLSADO') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'APROBADO',
  PRIMARY KEY (`id_pago`),
  KEY `fk_pago_reservacion` (`id_reservacion`),
  CONSTRAINT `fk_pago_reservacion` FOREIGN KEY (`id_reservacion`) REFERENCES `reservacion` (`id_reservacion`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `chk_pago_monto` CHECK ((`monto` > 0))
) ENGINE=InnoDB AUTO_INCREMENT=26 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `pago`
--

LOCK TABLES `pago` WRITE;
/*!40000 ALTER TABLE `pago` DISABLE KEYS */;
INSERT INTO `pago` VALUES (1,1,'2026-11-10 10:16:00',280.00,'TARJETA','TXN-88001','APROBADO'),(2,2,'2026-11-11 14:22:00',280.00,'TRANSFERENCIA','SPEI-88002','APROBADO'),(3,3,'2026-11-12 09:06:00',280.00,'EFECTIVO','TAQ-88003','APROBADO'),(4,4,'2026-11-14 18:31:00',280.00,'TARJETA','TXN-88004','APROBADO'),(5,5,'2026-11-15 11:02:00',55.00,'TARJETA','TXN-88005','APROBADO'),(6,6,'2026-11-16 12:12:00',55.00,'EFECTIVO','TAQ-88006','APROBADO'),(7,7,'2026-11-17 15:46:00',55.00,'TARJETA','TXN-88007','APROBADO'),(8,8,'2026-11-19 08:42:00',350.00,'TRANSFERENCIA','SPEI-88008','APROBADO'),(9,9,'2026-11-20 16:05:00',350.00,'TARJETA','TXN-88009','APROBADO'),(10,10,'2026-11-21 19:16:00',350.00,'TARJETA','TXN-88010','APROBADO'),(11,11,'2026-11-28 09:32:00',580.00,'TARJETA','TXN-88011','APROBADO'),(12,12,'2026-11-29 13:21:00',580.00,'TRANSFERENCIA','SPEI-88012','APROBADO'),(13,13,'2026-11-30 17:52:00',580.00,'EFECTIVO','TAQ-88013','APROBADO'),(14,14,'2026-12-02 10:02:00',280.00,'TARJETA','TXN-88014','APROBADO'),(15,15,'2026-12-03 11:26:00',280.00,'TARJETA','TXN-88015','APROBADO'),(16,16,'2026-12-04 14:12:00',280.00,'EFECTIVO','TAQ-88016','APROBADO'),(17,17,'2026-12-05 16:41:00',280.00,'TRANSFERENCIA','SPEI-88017','APROBADO'),(18,18,'2026-12-06 09:05:00',280.00,'TARJETA','TXN-88018','REEMBOLSADO'),(19,19,'2026-12-05 10:31:00',55.00,'TARJETA','TXN-88019','APROBADO'),(20,20,'2026-12-06 12:16:00',55.00,'EFECTIVO','TAQ-88020','APROBADO'),(21,21,'2026-12-07 15:01:00',55.00,'TARJETA','TXN-88021','APROBADO'),(22,22,'2026-12-06 08:22:00',350.00,'TRANSFERENCIA','SPEI-88022','APROBADO'),(23,23,'2026-12-07 11:46:00',350.00,'TARJETA','TXN-88023','APROBADO'),(24,25,'2026-12-08 10:02:00',280.00,'TARJETA','TXN-88025','APROBADO'),(25,26,'2026-12-09 13:31:00',280.00,'EFECTIVO','TAQ-88026','APROBADO');
/*!40000 ALTER TABLE `pago` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `parada`
--

DROP TABLE IF EXISTS `parada`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `parada` (
  `id_parada` int unsigned NOT NULL AUTO_INCREMENT,
  `id_ciudad` int unsigned NOT NULL,
  `nombre_parada` varchar(120) COLLATE utf8mb4_unicode_ci NOT NULL,
  `tipo_parada` enum('TERMINAL','PARADOR','CASETA') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'TERMINAL',
  `direccion` varchar(200) COLLATE utf8mb4_unicode_ci NOT NULL,
  `activo` tinyint(1) NOT NULL DEFAULT '1',
  PRIMARY KEY (`id_parada`),
  UNIQUE KEY `uk_parada_ciudad_nombre` (`id_ciudad`,`nombre_parada`),
  CONSTRAINT `fk_parada_ciudad` FOREIGN KEY (`id_ciudad`) REFERENCES `ciudad` (`id_ciudad`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `chk_parada_activo` CHECK ((`activo` in (0,1)))
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `parada`
--

LOCK TABLES `parada` WRITE;
/*!40000 ALTER TABLE `parada` DISABLE KEYS */;
INSERT INTO `parada` VALUES (1,1,'Terminal CAME Mérida','TERMINAL','Calle 70 No. 555 x 69 y 71, Col. Centro, Mérida',1),(2,1,'Terminal Noreste Mérida','TERMINAL','Calle 67 No. 531 x 50 y 52, Col. Centro, Mérida',1),(3,5,'Parador Kantunil / Entronque Izamal','PARADOR','Carretera Mérida-Valladolid Km 68, Entronque Izamal',1),(4,3,'Terminal de Autobuses Valladolid','TERMINAL','Calle 39 No. 221 x 44 y 46, Col. Centro, Valladolid',1),(5,4,'Terminal de Autobuses Tizimín','TERMINAL','Calle 48 No. 412 x 51 y 53, Col. Centro, Tizimín',1),(6,6,'Terminal ADO Cancún Centro','TERMINAL','Av. Tulum Esq. Uxmal, SM 23, Cancún',1),(7,2,'Terminal AutoProgreso','TERMINAL','Calle 82 No. 142 x 29 y 31, Col. Centro, Progreso',1),(8,5,'Terminal Centro Izamal','TERMINAL','Calle 31 No. 295 x 28 y 30, Col. Centro, Izamal',1);
/*!40000 ALTER TABLE `parada` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `pasajero`
--

DROP TABLE IF EXISTS `pasajero`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `pasajero` (
  `id_pasajero` int unsigned NOT NULL AUTO_INCREMENT,
  `documento_identidad` varchar(25) COLLATE utf8mb4_unicode_ci NOT NULL,
  `nombre` varchar(60) COLLATE utf8mb4_unicode_ci NOT NULL,
  `apellido_paterno` varchar(60) COLLATE utf8mb4_unicode_ci NOT NULL,
  `apellido_materno` varchar(60) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `telefono` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `email` varchar(120) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `fecha_nacimiento` date NOT NULL,
  `fecha_registro` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id_pasajero`),
  UNIQUE KEY `uk_pasajero_documento` (`documento_identidad`),
  KEY `idx_pasajero_apellidos_nombre` (`apellido_paterno`,`apellido_materno`,`nombre`)
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `pasajero`
--

LOCK TABLES `pasajero` WRITE;
/*!40000 ALTER TABLE `pasajero` DISABLE KEYS */;
INSERT INTO `pasajero` VALUES (1,'INE-900101','Sofía','Ek','Méndez','9994112201','sofia.ek@correo.com','1995-04-12','2026-12-05 00:53:28'),(2,'INE-900102','Diego','Moo','Vega','9994112202','diego.moo@correo.com','1990-09-25','2026-12-05 00:53:28'),(3,'INE-900103','Valeria','Canul','Castro','9854112203','valeria.canul@correo.com','1998-01-19','2026-12-05 00:53:28'),(4,'INE-900104','Alejandro','Pech','Flores','9994112204','ale.pech@correo.com','1987-07-03','2026-12-05 00:53:28'),(5,'INE-900105','Fernanda','Balam','Salinas','9694112205','fer.balam@correo.com','2000-11-30','2026-12-05 00:53:28'),(6,'INE-900106','Miguel','Chuc','Navarro','9994112206','miguel.chuc@correo.com','1992-05-14','2026-12-05 00:53:28'),(7,'INE-900107','Camila','Poot','Reyes','9864112207','camila.poot@correo.com','1996-08-21','2026-12-05 00:53:28'),(8,'INE-900108','Andrés','Herrera','Canché','9994112208','andres.herrera@correo.com','1985-12-08','2026-12-05 00:53:28'),(9,'INE-900109','Lucía','Solís','Dzib','9854112209','lucia.solis@correo.com','1999-03-17','2026-12-05 00:53:28'),(10,'INE-900110','Eduardo','Cetina','Paredes','9994112210','eduardo.cetina@correo.com','1991-10-05','2026-12-05 00:53:28');
/*!40000 ALTER TABLE `pasajero` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `reservacion`
--

DROP TABLE IF EXISTS `reservacion`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `reservacion` (
  `id_reservacion` int unsigned NOT NULL AUTO_INCREMENT,
  `codigo_reservacion` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `id_viaje` int unsigned NOT NULL,
  `id_pasajero` int unsigned NOT NULL,
  `numero_asiento` smallint unsigned NOT NULL,
  `precio_aplicado` decimal(10,2) NOT NULL,
  `estado_reservacion` enum('PENDIENTE','CONFIRMADA','ABORDADA','CANCELADA') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'PENDIENTE',
  `fecha_reservacion` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id_reservacion`),
  UNIQUE KEY `uk_reservacion_codigo` (`codigo_reservacion`),
  KEY `fk_reservacion_pasajero` (`id_pasajero`),
  KEY `idx_reservacion_viaje_estado` (`id_viaje`,`estado_reservacion`,`numero_asiento`),
  CONSTRAINT `fk_reservacion_pasajero` FOREIGN KEY (`id_pasajero`) REFERENCES `pasajero` (`id_pasajero`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_reservacion_viaje` FOREIGN KEY (`id_viaje`) REFERENCES `viaje` (`id_viaje`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `chk_reservacion_asiento` CHECK ((`numero_asiento` >= 1)),
  CONSTRAINT `chk_reservacion_precio` CHECK ((`precio_aplicado` >= 0))
) ENGINE=InnoDB AUTO_INCREMENT=28 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `reservacion`
--

LOCK TABLES `reservacion` WRITE;
/*!40000 ALTER TABLE `reservacion` DISABLE KEYS */;
INSERT INTO `reservacion` VALUES (1,'RES-2026-0001',1,1,1,280.00,'ABORDADA','2026-11-10 10:15:00'),(2,'RES-2026-0002',1,2,2,280.00,'ABORDADA','2026-11-11 14:20:00'),(3,'RES-2026-0003',1,3,3,280.00,'ABORDADA','2026-11-12 09:05:00'),(4,'RES-2026-0004',1,4,4,280.00,'ABORDADA','2026-11-14 18:30:00'),(5,'RES-2026-0005',2,1,1,55.00,'ABORDADA','2026-11-15 11:00:00'),(6,'RES-2026-0006',2,5,2,55.00,'ABORDADA','2026-11-16 12:10:00'),(7,'RES-2026-0007',2,6,5,55.00,'ABORDADA','2026-11-17 15:45:00'),(8,'RES-2026-0008',3,2,10,350.00,'ABORDADA','2026-11-19 08:40:00'),(9,'RES-2026-0009',3,7,11,350.00,'ABORDADA','2026-11-20 16:00:00'),(10,'RES-2026-0010',3,8,12,350.00,'ABORDADA','2026-11-21 19:15:00'),(11,'RES-2026-0011',4,1,1,580.00,'ABORDADA','2026-11-28 09:30:00'),(12,'RES-2026-0012',4,9,2,580.00,'ABORDADA','2026-11-29 13:20:00'),(13,'RES-2026-0013',4,10,3,580.00,'ABORDADA','2026-11-30 17:50:00'),(14,'RES-2026-0014',5,1,1,280.00,'CONFIRMADA','2026-12-02 10:00:00'),(15,'RES-2026-0015',5,3,2,280.00,'CONFIRMADA','2026-12-03 11:25:00'),(16,'RES-2026-0016',5,5,3,280.00,'CONFIRMADA','2026-12-04 14:10:00'),(17,'RES-2026-0017',5,6,4,280.00,'CONFIRMADA','2026-12-05 16:40:00'),(18,'RES-2026-0018',5,7,5,280.00,'CANCELADA','2026-12-06 09:00:00'),(19,'RES-2026-0019',6,2,1,55.00,'CONFIRMADA','2026-12-05 10:30:00'),(20,'RES-2026-0020',6,4,2,55.00,'CONFIRMADA','2026-12-06 12:15:00'),(21,'RES-2026-0021',6,8,3,55.00,'CONFIRMADA','2026-12-07 15:00:00'),(22,'RES-2026-0022',7,9,7,350.00,'CONFIRMADA','2026-12-06 08:20:00'),(23,'RES-2026-0023',7,10,8,350.00,'CONFIRMADA','2026-12-07 11:45:00'),(24,'RES-2026-0024',7,4,9,350.00,'PENDIENTE','2026-12-08 18:10:00'),(25,'RES-2026-0025',8,1,1,280.00,'CONFIRMADA','2026-12-08 10:00:00'),(26,'RES-2026-0026',8,5,2,280.00,'CONFIRMADA','2026-12-09 13:30:00'),(27,'RES-2026-0027',10,6,1,55.00,'CANCELADA','2026-12-09 15:00:00');
/*!40000 ALTER TABLE `reservacion` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `ruta`
--

DROP TABLE IF EXISTS `ruta`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `ruta` (
  `id_ruta` int unsigned NOT NULL AUTO_INCREMENT,
  `codigo_ruta` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `nombre_ruta` varchar(120) COLLATE utf8mb4_unicode_ci NOT NULL,
  `distancia_total_km` decimal(7,2) NOT NULL,
  `duracion_estimada_min` smallint unsigned NOT NULL,
  `tarifa_base` decimal(10,2) NOT NULL,
  `activa` tinyint(1) NOT NULL DEFAULT '1',
  PRIMARY KEY (`id_ruta`),
  UNIQUE KEY `uk_ruta_codigo` (`codigo_ruta`),
  CONSTRAINT `chk_ruta_activa` CHECK ((`activa` in (0,1))),
  CONSTRAINT `chk_ruta_distancia` CHECK ((`distancia_total_km` > 0)),
  CONSTRAINT `chk_ruta_duracion` CHECK ((`duracion_estimada_min` > 0)),
  CONSTRAINT `chk_ruta_tarifa` CHECK ((`tarifa_base` > 0))
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `ruta`
--

LOCK TABLES `ruta` WRITE;
/*!40000 ALTER TABLE `ruta` DISABLE KEYS */;
INSERT INTO `ruta` VALUES (1,'RUT-01','Mérida CAME - Valladolid',160.00,135,280.00,1),(2,'RUT-02','Mérida Noreste - Progreso',36.00,45,55.00,1),(3,'RUT-03','Mérida CAME - Tizimín (vía Valladolid)',210.00,190,350.00,1),(4,'RUT-04','Mérida CAME - Cancún Centro',310.00,260,580.00,1);
/*!40000 ALTER TABLE `ruta` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `ruta_parada`
--

DROP TABLE IF EXISTS `ruta_parada`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `ruta_parada` (
  `id_ruta` int unsigned NOT NULL,
  `id_parada` int unsigned NOT NULL,
  `numero_secuencia` tinyint unsigned NOT NULL,
  `tiempo_desde_origen_min` smallint unsigned NOT NULL DEFAULT '0',
  `distancia_desde_origen_km` decimal(7,2) NOT NULL DEFAULT '0.00',
  PRIMARY KEY (`id_ruta`,`id_parada`),
  UNIQUE KEY `uk_ruta_secuencia` (`id_ruta`,`numero_secuencia`),
  KEY `fk_rutaparada_parada` (`id_parada`),
  CONSTRAINT `fk_rutaparada_parada` FOREIGN KEY (`id_parada`) REFERENCES `parada` (`id_parada`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_rutaparada_ruta` FOREIGN KEY (`id_ruta`) REFERENCES `ruta` (`id_ruta`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `chk_rutaparada_distancia` CHECK ((`distancia_desde_origen_km` >= 0)),
  CONSTRAINT `chk_rutaparada_secuencia` CHECK ((`numero_secuencia` >= 1))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `ruta_parada`
--

LOCK TABLES `ruta_parada` WRITE;
/*!40000 ALTER TABLE `ruta_parada` DISABLE KEYS */;
INSERT INTO `ruta_parada` VALUES (1,1,1,0,0.00),(1,3,2,55,68.00),(1,4,3,135,160.00),(2,2,1,0,0.00),(2,7,2,45,36.00),(3,1,1,0,0.00),(3,3,2,55,68.00),(3,4,3,135,160.00),(3,5,4,190,210.00),(4,1,1,0,0.00),(4,3,2,55,68.00),(4,4,3,135,160.00),(4,6,4,260,310.00);
/*!40000 ALTER TABLE `ruta_parada` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `vehiculo`
--

DROP TABLE IF EXISTS `vehiculo`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `vehiculo` (
  `id_vehiculo` int unsigned NOT NULL AUTO_INCREMENT,
  `numero_economico` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `placa` varchar(15) COLLATE utf8mb4_unicode_ci NOT NULL,
  `marca` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `modelo` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `anio` smallint unsigned NOT NULL,
  `tipo_unidad` enum('AUTOBUS','SPRINTER','VAN') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'AUTOBUS',
  `capacidad_pasajeros` smallint unsigned NOT NULL,
  `estado_vehiculo` enum('ACTIVO','MANTENIMIENTO','BAJA') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'ACTIVO',
  PRIMARY KEY (`id_vehiculo`),
  UNIQUE KEY `uk_vehiculo_economico` (`numero_economico`),
  UNIQUE KEY `uk_vehiculo_placa` (`placa`),
  CONSTRAINT `chk_vehiculo_anio` CHECK ((`anio` between 2000 and 2035)),
  CONSTRAINT `chk_vehiculo_capacidad` CHECK ((`capacidad_pasajeros` between 1 and 80))
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `vehiculo`
--

LOCK TABLES `vehiculo` WRITE;
/*!40000 ALTER TABLE `vehiculo` DISABLE KEYS */;
INSERT INTO `vehiculo` VALUES (1,'ECO-101','742-YU-1','Volvo','9800',2023,'AUTOBUS',44,'ACTIVO'),(2,'ECO-102','815-YU-2','Irizar','i8',2024,'AUTOBUS',40,'ACTIVO'),(3,'ECO-201','YZA-319A','Mercedes-Benz','Sprinter',2023,'SPRINTER',18,'ACTIVO'),(4,'ECO-202','YZB-428B','Mercedes-Benz','Sprinter',2022,'SPRINTER',16,'ACTIVO'),(5,'ECO-301','YZC-590C','Ford','Transit',2024,'VAN',12,'ACTIVO'),(6,'ECO-103','904-YU-6','Volvo','9700',2021,'AUTOBUS',42,'MANTENIMIENTO');
/*!40000 ALTER TABLE `vehiculo` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `viaje`
--

DROP TABLE IF EXISTS `viaje`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `viaje` (
  `id_viaje` int unsigned NOT NULL AUTO_INCREMENT,
  `id_ruta` int unsigned NOT NULL,
  `id_vehiculo` int unsigned NOT NULL,
  `id_conductor` int unsigned NOT NULL,
  `fecha_hora_salida` datetime NOT NULL,
  `fecha_hora_llegada_estimada` datetime NOT NULL,
  `tarifa_viaje` decimal(10,2) NOT NULL,
  `estado_viaje` enum('PROGRAMADO','EN_CURSO','FINALIZADO','CANCELADO') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'PROGRAMADO',
  `observaciones` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id_viaje`),
  KEY `fk_viaje_ruta` (`id_ruta`),
  KEY `idx_viaje_fecha_estado` (`fecha_hora_salida`,`estado_viaje`),
  KEY `idx_viaje_vehiculo_horario` (`id_vehiculo`,`estado_viaje`,`fecha_hora_salida`,`fecha_hora_llegada_estimada`),
  KEY `idx_viaje_conductor_horario` (`id_conductor`,`estado_viaje`,`fecha_hora_salida`,`fecha_hora_llegada_estimada`),
  CONSTRAINT `fk_viaje_conductor` FOREIGN KEY (`id_conductor`) REFERENCES `conductor` (`id_conductor`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_viaje_ruta` FOREIGN KEY (`id_ruta`) REFERENCES `ruta` (`id_ruta`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_viaje_vehiculo` FOREIGN KEY (`id_vehiculo`) REFERENCES `vehiculo` (`id_vehiculo`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `chk_viaje_horarios` CHECK ((`fecha_hora_llegada_estimada` > `fecha_hora_salida`)),
  CONSTRAINT `chk_viaje_tarifa` CHECK ((`tarifa_viaje` > 0))
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `viaje`
--

LOCK TABLES `viaje` WRITE;
/*!40000 ALTER TABLE `viaje` DISABLE KEYS */;
INSERT INTO `viaje` VALUES (1,1,1,1,'2026-11-15 07:00:00','2026-11-15 09:15:00',280.00,'FINALIZADO','Salida matutina CAME hacia Valladolid'),(2,2,3,2,'2026-11-18 09:00:00','2026-11-18 09:45:00',55.00,'FINALIZADO','Corrida directa hacia el malecón de Progreso'),(3,3,2,1,'2026-11-22 08:00:00','2026-11-22 11:10:00',350.00,'FINALIZADO','Servicio fin de semana vía Valladolid'),(4,4,1,3,'2026-12-01 06:00:00','2026-12-01 10:20:00',580.00,'FINALIZADO','Corrida ejecutiva Mérida - Cancún'),(5,1,4,1,'2026-12-10 08:00:00','2026-12-10 10:15:00',280.00,'PROGRAMADO','Corrida ordinaria'),(6,2,5,2,'2026-12-10 10:00:00','2026-12-10 10:45:00',55.00,'PROGRAMADO','Corrida en Van hacia Progreso'),(7,3,2,4,'2026-12-10 14:00:00','2026-12-10 17:10:00',350.00,'PROGRAMADO','Corrida vespertina a Tizimín'),(8,1,3,1,'2026-12-12 07:30:00','2026-12-12 09:45:00',280.00,'PROGRAMADO','Corrida fin de semana'),(9,4,1,3,'2026-12-15 07:00:00','2026-12-15 11:20:00',580.00,'PROGRAMADO','Viaje abierto sin reservaciones aún'),(10,2,5,4,'2026-12-16 16:00:00','2026-12-16 16:45:00',55.00,'PROGRAMADO','Viaje sin reservaciones activas');
/*!40000 ALTER TABLE `viaje` ENABLE KEYS */;
UNLOCK TABLES;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-12-05  1:02:58
