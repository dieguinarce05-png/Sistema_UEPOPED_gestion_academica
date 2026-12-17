CREATE DATABASE  IF NOT EXISTS `academico` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci */ /*!80016 DEFAULT ENCRYPTION='N' */;
USE `academico`;
-- MySQL dump 10.13  Distrib 8.0.46, for Win64 (x86_64)
--
-- Host: 127.0.0.1    Database: academico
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
-- Table structure for table `carrera`
--

DROP TABLE IF EXISTS `carrera`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `carrera` (
  `ID_Carrera` int NOT NULL,
  `Nombre_Carrera` varchar(120) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `Duracion_Anos` tinyint NOT NULL,
  `Estado` enum('ACTIVA','INACTIVA') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'ACTIVA',
  PRIMARY KEY (`ID_Carrera`),
  UNIQUE KEY `Nombre_Carrera` (`Nombre_Carrera`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `carrera`
--

LOCK TABLES `carrera` WRITE;
/*!40000 ALTER TABLE `carrera` DISABLE KEYS */;
INSERT INTO `carrera` VALUES (1,'Licenciatura en Análisis de Sistemas Informáticos',4,'ACTIVA'),(2,'Derecho',5,'ACTIVA'),(3,'Ingeniería en Informática',5,'ACTIVA'),(4,'Notariado y Escribanía Pública',4,'ACTIVA');
/*!40000 ALTER TABLE `carrera` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `especialidad`
--

DROP TABLE IF EXISTS `especialidad`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `especialidad` (
  `ID_Especialidad` int NOT NULL AUTO_INCREMENT,
  `Nombre_Especialidad` varchar(120) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `Estado` enum('ACTIVA','INACTIVA') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'ACTIVA',
  PRIMARY KEY (`ID_Especialidad`),
  UNIQUE KEY `uq_especialidad_nombre` (`Nombre_Especialidad`)
) ENGINE=InnoDB AUTO_INCREMENT=36 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `especialidad`
--

LOCK TABLES `especialidad` WRITE;
/*!40000 ALTER TABLE `especialidad` DISABLE KEYS */;
INSERT INTO `especialidad` VALUES (20,'Programación','ACTIVA'),(21,'Bases de Datos','ACTIVA'),(22,'Redes y Telecomunicaciones','ACTIVA'),(23,'Arquitectura de Computadoras','ACTIVA'),(24,'Sistemas Operativos','ACTIVA'),(25,'Ingeniería de Software','ACTIVA'),(26,'Seguridad Informática','ACTIVA'),(27,'Inteligencia Artificial','ACTIVA'),(28,'Desarrollo Web','ACTIVA'),(29,'Bases de Datos y Auditoría','ACTIVA'),(30,'Derecho Civil','ACTIVA'),(31,'Derecho Procesal','ACTIVA'),(32,'Redes y Seguridad','ACTIVA'),(33,'Arquitectura de Computadores','ACTIVA'),(34,'Derecho Notarial','ACTIVA'),(35,'Derecho Registral','ACTIVA');
/*!40000 ALTER TABLE `especialidad` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `estudiante`
--

DROP TABLE IF EXISTS `estudiante`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `estudiante` (
  `ID_Estudiante` int NOT NULL AUTO_INCREMENT,
  `Nombre_Completo` varchar(120) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `Documento` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `Fecha_Nacimiento` date NOT NULL,
  `Anio_Ingreso` smallint NOT NULL,
  `ID_Carrera` int DEFAULT NULL,
  `Estado` enum('ACTIVO','INACTIVO','EGRESADO') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'ACTIVO',
  PRIMARY KEY (`ID_Estudiante`),
  UNIQUE KEY `Documento` (`Documento`),
  KEY `idx_estudiante_carrera` (`ID_Carrera`),
  CONSTRAINT `fk_estudiante_carrera` FOREIGN KEY (`ID_Carrera`) REFERENCES `carrera` (`ID_Carrera`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=4103 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `estudiante`
--

LOCK TABLES `estudiante` WRITE;
/*!40000 ALTER TABLE `estudiante` DISABLE KEYS */;
INSERT INTO `estudiante` VALUES (1001,'María José Pereira Gonzalez','4567890','2002-04-15',2023,3,'ACTIVO'),(1002,'Luis Alberto Franco Benitez','4567891','2001-09-20',2023,1,'ACTIVO'),(1101,'Camila Duarte','4567990','2007-03-12',2026,1,'ACTIVO'),(2001,'Carolina Benítez','5567890','2000-05-18',2022,2,'ACTIVO'),(2002,'Jorge Daniel Rojas','5567891','2001-11-08',2022,2,'ACTIVO'),(2101,'Pedro Villalba','5567990','2007-06-19',2026,2,'ACTIVO'),(3001,'Valentina Gómez','6567890','2001-02-11',2022,3,'ACTIVO'),(3002,'Ricardo López','6567891','2000-07-25',2022,3,'ACTIVO'),(3101,'Natalia Acosta','6567990','2007-10-05',2026,3,'ACTIVO'),(4001,'Andrea Martínez','7567890','2002-01-16',2023,4,'ACTIVO'),(4002,'Sebastián Vera','7567891','2001-08-30',2023,4,'ACTIVO'),(4101,'Lucía Fernández','7567990','2007-12-14',2026,4,'ACTIVO'),(4102,'Ruben Delgado Segovia','1044880','1967-01-24',2026,3,'ACTIVO');
/*!40000 ALTER TABLE `estudiante` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `inscripcion`
--

DROP TABLE IF EXISTS `inscripcion`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `inscripcion` (
  `ID_Inscripcion` int NOT NULL AUTO_INCREMENT,
  `ID_Estudiante` int NOT NULL,
  `ID_Periodo` int NOT NULL,
  `Fecha_Inscripcion` date NOT NULL,
  `Estado` enum('PENDIENTE','CONFIRMADA','ANULADA') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'PENDIENTE',
  PRIMARY KEY (`ID_Inscripcion`),
  UNIQUE KEY `uq_inscripcion` (`ID_Estudiante`,`ID_Periodo`),
  KEY `idx_inscripcion_periodo` (`ID_Periodo`),
  CONSTRAINT `fk_inscripcion_estudiante` FOREIGN KEY (`ID_Estudiante`) REFERENCES `estudiante` (`ID_Estudiante`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_inscripcion_periodo` FOREIGN KEY (`ID_Periodo`) REFERENCES `periodo_academico` (`ID_Periodo`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=14 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `inscripcion`
--

LOCK TABLES `inscripcion` WRITE;
/*!40000 ALTER TABLE `inscripcion` DISABLE KEYS */;
INSERT INTO `inscripcion` VALUES (1,1001,202602,'2026-07-20','CONFIRMADA'),(2,1002,202602,'2026-07-20','CONFIRMADA'),(3,2001,202602,'2026-07-21','CONFIRMADA'),(4,2002,202602,'2026-07-21','CONFIRMADA'),(5,3001,202602,'2026-07-22','CONFIRMADA'),(6,3002,202602,'2026-07-22','CONFIRMADA'),(7,4001,202602,'2026-07-22','CONFIRMADA'),(8,4002,202602,'2026-07-22','CONFIRMADA'),(9,1101,202602,'2026-07-23','CONFIRMADA'),(10,2101,202602,'2026-07-23','PENDIENTE'),(11,3101,202602,'2026-07-24','CONFIRMADA'),(12,4101,202602,'2026-07-24','CONFIRMADA'),(13,4102,202602,'2026-10-28','PENDIENTE');
/*!40000 ALTER TABLE `inscripcion` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `inscripcion_detalle`
--

DROP TABLE IF EXISTS `inscripcion_detalle`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `inscripcion_detalle` (
  `ID_Inscripcion` int NOT NULL,
  `ID_Oferta` int NOT NULL,
  `Nota_Final` decimal(4,2) DEFAULT NULL,
  `Estado` enum('CURSANDO','APROBADA','REPROBADA','RETIRADA') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'CURSANDO',
  PRIMARY KEY (`ID_Inscripcion`,`ID_Oferta`),
  KEY `fk_detalle_oferta` (`ID_Oferta`),
  CONSTRAINT `fk_detalle_inscripcion` FOREIGN KEY (`ID_Inscripcion`) REFERENCES `inscripcion` (`ID_Inscripcion`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_detalle_oferta` FOREIGN KEY (`ID_Oferta`) REFERENCES `oferta_materia` (`ID_Oferta`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `inscripcion_detalle`
--

LOCK TABLES `inscripcion_detalle` WRITE;
/*!40000 ALTER TABLE `inscripcion_detalle` DISABLE KEYS */;
INSERT INTO `inscripcion_detalle` VALUES (1,10001,NULL,'CURSANDO'),(1,10002,NULL,'CURSANDO'),(2,10001,NULL,'CURSANDO'),(2,10002,NULL,'CURSANDO'),(3,20001,NULL,'CURSANDO'),(3,20002,NULL,'CURSANDO'),(4,20001,NULL,'CURSANDO'),(4,20002,NULL,'CURSANDO'),(4,20003,NULL,'CURSANDO'),(5,30001,NULL,'CURSANDO'),(5,30002,NULL,'CURSANDO'),(6,30001,NULL,'CURSANDO'),(6,30002,NULL,'CURSANDO'),(7,40001,NULL,'CURSANDO'),(7,40002,NULL,'CURSANDO'),(7,40003,NULL,'CURSANDO'),(8,40001,NULL,'CURSANDO'),(8,40002,NULL,'CURSANDO'),(9,10003,NULL,'CURSANDO'),(10,20003,NULL,'CURSANDO'),(11,30003,NULL,'CURSANDO'),(12,40003,NULL,'CURSANDO'),(13,30002,NULL,'CURSANDO'),(13,30003,NULL,'CURSANDO');
/*!40000 ALTER TABLE `inscripcion_detalle` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `materia`
--

DROP TABLE IF EXISTS `materia`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `materia` (
  `ID_Materia` int NOT NULL,
  `Nombre_Materia` varchar(120) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `Creditos` tinyint NOT NULL,
  PRIMARY KEY (`ID_Materia`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `materia`
--

LOCK TABLES `materia` WRITE;
/*!40000 ALTER TABLE `materia` DISABLE KEYS */;
INSERT INTO `materia` VALUES (101,'Introducción a la Programación',4),(102,'Base de Datos I',4),(103,'Proyecto Integrador de Sistemas',6),(104,'Auditoría de Sistemas',4),(201,'Introducción al Derecho',4),(202,'Derecho Civil I',5),(203,'Práctica Forense',6),(204,'Derecho Internacional Privado',4),(301,'Fundamentos de Ingeniería',4),(302,'Programación I',4),(303,'Proyecto de Ingeniería Informática',6),(304,'Seguridad de la Información',4),(401,'Introducción al Derecho Notarial',4),(402,'Derecho Civil - Personas',4),(403,'Práctica Notarial y Registral',6),(404,'Derecho Sucesorio y Registral',4),(30101,'Inglés',4),(30102,'Matemática I',4),(30103,'Bases de la Informática',4),(30104,'Algoritmos y Programación',4),(30105,'Competencias Comunicativas',4),(30106,'Sistemas Lógicos',4),(30201,'Álgebra Lineal',4),(30202,'Fundamentos de Fe',4),(30203,'Sistemas Operativos I',4),(30204,'Investigación de Operaciones',4),(30205,'Vectores y Geometría Analítica',4),(30206,'Arquitectura de Computadores',4),(30301,'Física I',4),(30302,'Cálculo I',4),(30303,'Matemática II',4),(30304,'Estructura de Datos I',4),(30305,'Taller de Computadoras',4),(30306,'Formación de Liderazgo',4),(30307,'Ingeniería de Software I',4),(30401,'Física II',4),(30402,'Cálculo II',4),(30403,'Optativa I',4),(30404,'Matemática Discreta',4),(30405,'Estructura de Datos II',4),(30406,'Sistemas Operativos II',4),(30407,'Desarrollo Personal del Líder',4),(30501,'Física III',4),(30502,'Cálculo III',4),(30504,'Computación Gráfica',4),(30505,'Ingeniería de Software II',4),(30506,'Probabilidad y Estadística',4),(30601,'Física IV',4),(30602,'Optativa II',4),(30603,'Redes de Datos I',4),(30604,'Electrónica General',4),(30605,'Sistemas Operativos III',4),(30606,'El Líder y su Importancia',4),(30607,'Ingeniería de Software III',4),(30702,'Base de Datos II',4),(30703,'Redes de Datos II',4),(30704,'La Gestión y el Cambio',4),(30705,'Lenguajes y Autómatas',4),(30706,'Administración en Centro de Datos',4),(30801,'Compiladores I',4),(30802,'Programación II',4),(30803,'Base de Datos III',4),(30804,'Taller de Software',4),(30805,'Inteligencia Computacional I',4),(30806,'Liderazgo Social y Comunitario',4),(30901,'Optativa III',4),(30902,'Compiladores II',4),(30903,'Ética Profesional',4),(30904,'Programación III',4),(30905,'Gerencia Informática',4),(30906,'Ingeniería del Conocimiento',4),(30907,'Seguridad en el Ámbito Informático',4),(31001,'Optativa IV',4),(31002,'Relaciones Humanas',4),(31003,'Transmisión de Datos',4),(31005,'Inteligencia Computacional II',4),(31006,'Gestión de Calidad del Software',4),(31007,'Metodología de la Investigación',4);
/*!40000 ALTER TABLE `materia` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `materia_correlativa`
--

DROP TABLE IF EXISTS `materia_correlativa`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `materia_correlativa` (
  `ID_Plan` int NOT NULL,
  `ID_Materia` int NOT NULL,
  `ID_Materia_Correlativa` int NOT NULL,
  PRIMARY KEY (`ID_Plan`,`ID_Materia`,`ID_Materia_Correlativa`),
  KEY `fk_correlativa_requisito` (`ID_Plan`,`ID_Materia_Correlativa`),
  CONSTRAINT `fk_correlativa_materia` FOREIGN KEY (`ID_Plan`, `ID_Materia`) REFERENCES `plan_materia` (`ID_Plan`, `ID_Materia`),
  CONSTRAINT `fk_correlativa_requisito` FOREIGN KEY (`ID_Plan`, `ID_Materia_Correlativa`) REFERENCES `plan_materia` (`ID_Plan`, `ID_Materia`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `materia_correlativa`
--

LOCK TABLES `materia_correlativa` WRITE;
/*!40000 ALTER TABLE `materia_correlativa` DISABLE KEYS */;
INSERT INTO `materia_correlativa` VALUES (101,103,102),(201,203,202),(301,30702,102),(301,303,302),(301,30802,302),(301,30201,30102),(301,30205,30102),(301,30201,30104),(301,30203,30104),(301,30204,30104),(301,30206,30104),(301,30203,30106),(301,30204,30106),(301,30206,30106),(301,30302,30201),(301,30306,30202),(301,30304,30203),(301,30301,30205),(301,30302,30205),(301,30303,30205),(301,30305,30206),(301,30307,30206),(301,30401,30301),(301,30402,30302),(301,30404,30303),(301,30407,30306),(301,30405,30307),(301,30406,30307),(301,30505,30307),(301,30501,30401),(301,30502,30402),(301,30506,30404),(301,102,30405),(301,30504,30406),(301,30606,30407),(301,30601,30501),(301,30604,30502),(301,30605,30504),(301,30607,30504),(301,30603,30505),(301,30705,30505),(301,30703,30603),(301,30804,30603),(301,302,30605),(301,30706,30605),(301,30704,30606),(301,30806,30704),(301,30805,30705),(301,30801,30706),(301,30803,30706),(301,30902,30801),(301,30904,30802),(301,30907,30804),(301,30906,30805),(301,31005,30805),(301,31006,30902),(301,31002,30903),(301,31003,30905),(401,403,402);
/*!40000 ALTER TABLE `materia_correlativa` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `oferta_materia`
--

DROP TABLE IF EXISTS `oferta_materia`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `oferta_materia` (
  `ID_Oferta` int NOT NULL,
  `ID_Plan` int NOT NULL,
  `ID_Materia` int NOT NULL,
  `ID_Periodo` int NOT NULL,
  `ID_Profesor` int NOT NULL,
  `Seccion` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'A',
  `Cupo` smallint NOT NULL,
  `Estado` enum('ABIERTA','CERRADA','CANCELADA') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'ABIERTA',
  PRIMARY KEY (`ID_Oferta`),
  UNIQUE KEY `uq_oferta` (`ID_Plan`,`ID_Materia`,`ID_Periodo`,`Seccion`),
  KEY `fk_oferta_profesor` (`ID_Profesor`),
  KEY `idx_oferta_periodo` (`ID_Periodo`),
  CONSTRAINT `fk_oferta_periodo` FOREIGN KEY (`ID_Periodo`) REFERENCES `periodo_academico` (`ID_Periodo`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_oferta_plan_materia` FOREIGN KEY (`ID_Plan`, `ID_Materia`) REFERENCES `plan_materia` (`ID_Plan`, `ID_Materia`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_oferta_profesor` FOREIGN KEY (`ID_Profesor`) REFERENCES `profesor` (`ID_Profesor`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `oferta_materia`
--

LOCK TABLES `oferta_materia` WRITE;
/*!40000 ALTER TABLE `oferta_materia` DISABLE KEYS */;
INSERT INTO `oferta_materia` VALUES (10001,101,103,202602,2,'A',30,'ABIERTA'),(10002,101,104,202602,1,'A',30,'ABIERTA'),(10003,101,101,202602,1,'A',35,'ABIERTA'),(20001,201,203,202602,4,'A',30,'ABIERTA'),(20002,201,204,202602,3,'A',30,'ABIERTA'),(20003,201,201,202602,3,'A',35,'ABIERTA'),(30001,301,303,202602,5,'A',30,'ABIERTA'),(30002,301,304,202602,6,'A',30,'ABIERTA'),(30003,301,301,202602,6,'A',35,'ABIERTA'),(40001,401,403,202602,7,'A',30,'ABIERTA'),(40002,401,404,202602,8,'A',30,'ABIERTA'),(40003,401,401,202602,7,'A',35,'ABIERTA');
/*!40000 ALTER TABLE `oferta_materia` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `periodo_academico`
--

DROP TABLE IF EXISTS `periodo_academico`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `periodo_academico` (
  `ID_Periodo` int NOT NULL,
  `Anio` smallint NOT NULL,
  `Numero_Semestre` tinyint NOT NULL,
  `Fecha_Inicio` date NOT NULL,
  `Fecha_Fin` date NOT NULL,
  `Estado` enum('PLANIFICADO','ABIERTO','CERRADO') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'PLANIFICADO',
  PRIMARY KEY (`ID_Periodo`),
  UNIQUE KEY `uq_periodo` (`Anio`,`Numero_Semestre`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `periodo_academico`
--

LOCK TABLES `periodo_academico` WRITE;
/*!40000 ALTER TABLE `periodo_academico` DISABLE KEYS */;
INSERT INTO `periodo_academico` VALUES (202601,2026,1,'2026-02-16','2026-06-30','CERRADO'),(202602,2026,2,'2026-08-03','2026-12-12','ABIERTO');
/*!40000 ALTER TABLE `periodo_academico` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `plan_estudio`
--

DROP TABLE IF EXISTS `plan_estudio`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `plan_estudio` (
  `ID_Plan` int NOT NULL,
  `ID_Carrera` int NOT NULL,
  `Version` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `Anio_Vigencia` smallint NOT NULL,
  `Vigente` tinyint(1) NOT NULL DEFAULT '1',
  PRIMARY KEY (`ID_Plan`),
  UNIQUE KEY `uq_plan_carrera_version` (`ID_Carrera`,`Version`),
  CONSTRAINT `fk_plan_carrera` FOREIGN KEY (`ID_Carrera`) REFERENCES `carrera` (`ID_Carrera`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `plan_estudio`
--

LOCK TABLES `plan_estudio` WRITE;
/*!40000 ALTER TABLE `plan_estudio` DISABLE KEYS */;
INSERT INTO `plan_estudio` VALUES (101,1,'2023',2023,1),(201,2,'2023',2023,1),(301,3,'2023',2023,1),(401,4,'2023',2023,1);
/*!40000 ALTER TABLE `plan_estudio` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `plan_materia`
--

DROP TABLE IF EXISTS `plan_materia`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `plan_materia` (
  `ID_Plan` int NOT NULL,
  `ID_Materia` int NOT NULL,
  `Semestre` tinyint NOT NULL,
  `Tipo` enum('OBLIGATORIA','OPTATIVA') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'OBLIGATORIA',
  PRIMARY KEY (`ID_Plan`,`ID_Materia`),
  KEY `fk_plan_materia_materia` (`ID_Materia`),
  CONSTRAINT `fk_plan_materia_materia` FOREIGN KEY (`ID_Materia`) REFERENCES `materia` (`ID_Materia`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_plan_materia_plan` FOREIGN KEY (`ID_Plan`) REFERENCES `plan_estudio` (`ID_Plan`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `plan_materia`
--

LOCK TABLES `plan_materia` WRITE;
/*!40000 ALTER TABLE `plan_materia` DISABLE KEYS */;
INSERT INTO `plan_materia` VALUES (101,101,1,'OBLIGATORIA'),(101,102,2,'OBLIGATORIA'),(101,103,8,'OBLIGATORIA'),(101,104,8,'OBLIGATORIA'),(201,201,1,'OBLIGATORIA'),(201,202,2,'OBLIGATORIA'),(201,203,10,'OBLIGATORIA'),(201,204,10,'OBLIGATORIA'),(301,102,5,'OBLIGATORIA'),(301,104,10,'OBLIGATORIA'),(301,301,1,'OBLIGATORIA'),(301,302,7,'OBLIGATORIA'),(301,303,10,'OBLIGATORIA'),(301,304,10,'OBLIGATORIA'),(301,30101,1,'OBLIGATORIA'),(301,30102,1,'OBLIGATORIA'),(301,30103,1,'OBLIGATORIA'),(301,30104,1,'OBLIGATORIA'),(301,30105,1,'OBLIGATORIA'),(301,30106,1,'OBLIGATORIA'),(301,30201,2,'OBLIGATORIA'),(301,30202,2,'OBLIGATORIA'),(301,30203,2,'OBLIGATORIA'),(301,30204,2,'OBLIGATORIA'),(301,30205,2,'OBLIGATORIA'),(301,30206,2,'OBLIGATORIA'),(301,30301,3,'OBLIGATORIA'),(301,30302,3,'OBLIGATORIA'),(301,30303,3,'OBLIGATORIA'),(301,30304,3,'OBLIGATORIA'),(301,30305,3,'OBLIGATORIA'),(301,30306,3,'OBLIGATORIA'),(301,30307,3,'OBLIGATORIA'),(301,30401,4,'OBLIGATORIA'),(301,30402,4,'OBLIGATORIA'),(301,30403,4,'OPTATIVA'),(301,30404,4,'OBLIGATORIA'),(301,30405,4,'OBLIGATORIA'),(301,30406,4,'OBLIGATORIA'),(301,30407,4,'OBLIGATORIA'),(301,30501,5,'OBLIGATORIA'),(301,30502,5,'OBLIGATORIA'),(301,30504,5,'OBLIGATORIA'),(301,30505,5,'OBLIGATORIA'),(301,30506,5,'OBLIGATORIA'),(301,30601,6,'OBLIGATORIA'),(301,30602,6,'OPTATIVA'),(301,30603,6,'OBLIGATORIA'),(301,30604,6,'OBLIGATORIA'),(301,30605,6,'OBLIGATORIA'),(301,30606,6,'OBLIGATORIA'),(301,30607,6,'OBLIGATORIA'),(301,30702,7,'OBLIGATORIA'),(301,30703,7,'OBLIGATORIA'),(301,30704,7,'OBLIGATORIA'),(301,30705,7,'OBLIGATORIA'),(301,30706,7,'OBLIGATORIA'),(301,30801,8,'OBLIGATORIA'),(301,30802,8,'OBLIGATORIA'),(301,30803,8,'OBLIGATORIA'),(301,30804,8,'OBLIGATORIA'),(301,30805,8,'OBLIGATORIA'),(301,30806,8,'OBLIGATORIA'),(301,30901,9,'OPTATIVA'),(301,30902,9,'OBLIGATORIA'),(301,30903,9,'OBLIGATORIA'),(301,30904,9,'OBLIGATORIA'),(301,30905,9,'OBLIGATORIA'),(301,30906,9,'OBLIGATORIA'),(301,30907,9,'OBLIGATORIA'),(301,31001,10,'OPTATIVA'),(301,31002,10,'OBLIGATORIA'),(301,31003,10,'OBLIGATORIA'),(301,31005,10,'OBLIGATORIA'),(301,31006,10,'OBLIGATORIA'),(301,31007,10,'OBLIGATORIA'),(401,401,1,'OBLIGATORIA'),(401,402,2,'OBLIGATORIA'),(401,403,8,'OBLIGATORIA'),(401,404,8,'OBLIGATORIA');
/*!40000 ALTER TABLE `plan_materia` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `profesor`
--

DROP TABLE IF EXISTS `profesor`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `profesor` (
  `ID_Profesor` int NOT NULL,
  `Nombre_Completo` varchar(120) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `ID_Especialidad` int DEFAULT NULL,
  `Email` varchar(120) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `Estado` enum('ACTIVO','INACTIVO') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'ACTIVO',
  PRIMARY KEY (`ID_Profesor`),
  UNIQUE KEY `Email` (`Email`),
  KEY `fk_profesor_especialidad` (`ID_Especialidad`),
  CONSTRAINT `fk_profesor_especialidad` FOREIGN KEY (`ID_Especialidad`) REFERENCES `especialidad` (`ID_Especialidad`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `profesor`
--

LOCK TABLES `profesor` WRITE;
/*!40000 ALTER TABLE `profesor` DISABLE KEYS */;
INSERT INTO `profesor` VALUES (1,'Ana Beatriz Gómez',33,'ana.gomez@uep.edu.py','ACTIVO'),(2,'Carlos Daniel Benítez',25,'carlos.benitez@uep.edu.py','ACTIVO'),(3,'Laura Martínez',30,'laura.martinez@uep.edu.py','ACTIVO'),(4,'Miguel Ángel Rojas',31,'miguel.rojas@uep.edu.py','ACTIVO'),(5,'Sofía Ramírez',32,'sofia.ramirez@uep.edu.py','ACTIVO'),(6,'Diego Ferreira',33,'diego.ferreira@uep.edu.py','ACTIVO'),(7,'Mónica Villalba',34,'monica.villalba@uep.edu.py','ACTIVO'),(8,'Hugo Acosta',35,'hugo.acosta@uep.edu.py','ACTIVO');
/*!40000 ALTER TABLE `profesor` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `usuario`
--

DROP TABLE IF EXISTS `usuario`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `usuario` (
  `ID_Usuario` int NOT NULL AUTO_INCREMENT,
  `Nombre_Usuario` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `Clave_Hash` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `Rol` enum('ADMINISTRADOR','SECRETARIA','DOCENTE','ESTUDIANTE') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `Estado` enum('ACTIVO','INACTIVO') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'ACTIVO',
  `ID_Estudiante` int DEFAULT NULL,
  `ID_Profesor` int DEFAULT NULL,
  PRIMARY KEY (`ID_Usuario`),
  UNIQUE KEY `Nombre_Usuario` (`Nombre_Usuario`),
  UNIQUE KEY `ID_Estudiante` (`ID_Estudiante`),
  UNIQUE KEY `ID_Profesor` (`ID_Profesor`),
  CONSTRAINT `fk_usuario_estudiante` FOREIGN KEY (`ID_Estudiante`) REFERENCES `estudiante` (`ID_Estudiante`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_usuario_profesor` FOREIGN KEY (`ID_Profesor`) REFERENCES `profesor` (`ID_Profesor`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `usuario`
--

LOCK TABLES `usuario` WRITE;
/*!40000 ALTER TABLE `usuario` DISABLE KEYS */;
INSERT INTO `usuario` VALUES (1,'admin','CAMBIAR_POR_HASH_SEGURO','ADMINISTRADOR','ACTIVO',NULL,NULL),(2,'mpereira','CAMBIAR_POR_HASH_SEGURO','ESTUDIANTE','ACTIVO',1001,NULL),(3,'agomez','CAMBIAR_POR_HASH_SEGURO','DOCENTE','ACTIVO',NULL,1);
/*!40000 ALTER TABLE `usuario` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Temporary view structure for view `vw_estado_materias_estudiante`
--

DROP TABLE IF EXISTS `vw_estado_materias_estudiante`;
/*!50001 DROP VIEW IF EXISTS `vw_estado_materias_estudiante`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_estado_materias_estudiante` AS SELECT 
 1 AS `ID_Estudiante`,
 1 AS `Estudiante`,
 1 AS `Nombre_Carrera`,
 1 AS `ID_Plan`,
 1 AS `Semestre`,
 1 AS `ID_Materia`,
 1 AS `Nombre_Materia`,
 1 AS `Creditos`,
 1 AS `Tipo`,
 1 AS `Ultimo_Estado_Materia`,
 1 AS `Situacion_Materia`,
 1 AS `Estado_Habilitacion`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_estudiantes`
--

DROP TABLE IF EXISTS `vw_estudiantes`;
/*!50001 DROP VIEW IF EXISTS `vw_estudiantes`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_estudiantes` AS SELECT 
 1 AS `IDEstudiante`,
 1 AS `NombreCompleto`,
 1 AS `Documento`,
 1 AS `FechaNacimiento`,
 1 AS `AnioIngreso`,
 1 AS `IDCarrera`,
 1 AS `NombreCarrera`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_estudiantes_habilitados`
--

DROP TABLE IF EXISTS `vw_estudiantes_habilitados`;
/*!50001 DROP VIEW IF EXISTS `vw_estudiantes_habilitados`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_estudiantes_habilitados` AS SELECT 
 1 AS `ID_Estudiante`,
 1 AS `Estudiante`,
 1 AS `Nombre_Carrera`,
 1 AS `ID_Plan`,
 1 AS `Semestre_Habilitable`,
 1 AS `Estado_Habilitacion`,
 1 AS `Materias_Pendientes_Semestre_Anterior`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_estudiantes_inscriptos_materia`
--

DROP TABLE IF EXISTS `vw_estudiantes_inscriptos_materia`;
/*!50001 DROP VIEW IF EXISTS `vw_estudiantes_inscriptos_materia`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_estudiantes_inscriptos_materia` AS SELECT 
 1 AS `ID_Inscripcion`,
 1 AS `ID_Estudiante`,
 1 AS `Estudiante`,
 1 AS `Nombre_Carrera`,
 1 AS `Anio`,
 1 AS `Periodo_Semestre`,
 1 AS `Nombre_Materia`,
 1 AS `Semestre_Materia`,
 1 AS `Seccion`,
 1 AS `Profesor`,
 1 AS `Estado_Inscripcion`,
 1 AS `Estado_Materia`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_estudiantes_no_habilitados_periodo`
--

DROP TABLE IF EXISTS `vw_estudiantes_no_habilitados_periodo`;
/*!50001 DROP VIEW IF EXISTS `vw_estudiantes_no_habilitados_periodo`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_estudiantes_no_habilitados_periodo` AS SELECT 
 1 AS `ID_Periodo`,
 1 AS `Anio`,
 1 AS `Periodo_Academico`,
 1 AS `ID_Estudiante`,
 1 AS `Estudiante`,
 1 AS `Nombre_Carrera`,
 1 AS `Semestre_Destino`,
 1 AS `Materia_No_Habilitada`,
 1 AS `Semestre_Pendiente`,
 1 AS `Materia_Pendiente`,
 1 AS `Estado_Materia_Pendiente`,
 1 AS `Estado_Habilitacion`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_materias_correlativas`
--

DROP TABLE IF EXISTS `vw_materias_correlativas`;
/*!50001 DROP VIEW IF EXISTS `vw_materias_correlativas`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_materias_correlativas` AS SELECT 
 1 AS `Nombre_Carrera`,
 1 AS `ID_Plan`,
 1 AS `Version_Plan`,
 1 AS `Semestre_Materia`,
 1 AS `Materia`,
 1 AS `Creditos`,
 1 AS `Tipo_Materia`,
 1 AS `Semestre_Correlativa`,
 1 AS `Materia_Correlativa`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_materias_por_semestre_carrera`
--

DROP TABLE IF EXISTS `vw_materias_por_semestre_carrera`;
/*!50001 DROP VIEW IF EXISTS `vw_materias_por_semestre_carrera`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_materias_por_semestre_carrera` AS SELECT 
 1 AS `ID_Carrera`,
 1 AS `Nombre_Carrera`,
 1 AS `Duracion_Anos`,
 1 AS `Cantidad_Semestres`,
 1 AS `ID_Plan`,
 1 AS `Version_Plan`,
 1 AS `Semestre`,
 1 AS `ID_Materia`,
 1 AS `Nombre_Materia`,
 1 AS `Creditos`,
 1 AS `Tipo`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_ofertas_academicas`
--

DROP TABLE IF EXISTS `vw_ofertas_academicas`;
/*!50001 DROP VIEW IF EXISTS `vw_ofertas_academicas`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_ofertas_academicas` AS SELECT 
 1 AS `ID_Oferta`,
 1 AS `ID_Periodo`,
 1 AS `Periodo`,
 1 AS `Estado_Periodo`,
 1 AS `ID_Carrera`,
 1 AS `Carrera`,
 1 AS `ID_Plan`,
 1 AS `Version_Plan`,
 1 AS `Semestre_Materia`,
 1 AS `ID_Materia`,
 1 AS `Materia`,
 1 AS `Creditos`,
 1 AS `Tipo_Materia`,
 1 AS `Seccion`,
 1 AS `Profesor`,
 1 AS `Especialidad_Profesor`,
 1 AS `Correlativa_Requerida`,
 1 AS `Cupo`,
 1 AS `Inscriptos`,
 1 AS `Cupos_Disponibles`,
 1 AS `Estado_Oferta`,
 1 AS `Disponibilidad`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_plan_carrera_materias`
--

DROP TABLE IF EXISTS `vw_plan_carrera_materias`;
/*!50001 DROP VIEW IF EXISTS `vw_plan_carrera_materias`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_plan_carrera_materias` AS SELECT 
 1 AS `IDCarrera`,
 1 AS `NombreCarrera`,
 1 AS `DuracionAnos`,
 1 AS `EstadoCarrera`,
 1 AS `IDPlan`,
 1 AS `VersionPlan`,
 1 AS `AnioVigencia`,
 1 AS `Vigente`,
 1 AS `Semestre`,
 1 AS `Tipo`,
 1 AS `IDMateria`,
 1 AS `NombreMateria`,
 1 AS `Creditos`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_plan_materias`
--

DROP TABLE IF EXISTS `vw_plan_materias`;
/*!50001 DROP VIEW IF EXISTS `vw_plan_materias`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_plan_materias` AS SELECT 
 1 AS `ID_Carrera`,
 1 AS `Nombre_Carrera`,
 1 AS `ID_Plan`,
 1 AS `Version_Plan`,
 1 AS `Semestre`,
 1 AS `ID_Materia`,
 1 AS `Nombre_Materia`,
 1 AS `Creditos`,
 1 AS `Tipo`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_reporte_ofertas_academicas`
--

DROP TABLE IF EXISTS `vw_reporte_ofertas_academicas`;
/*!50001 DROP VIEW IF EXISTS `vw_reporte_ofertas_academicas`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_reporte_ofertas_academicas` AS SELECT 
 1 AS `ID_Oferta`,
 1 AS `ID_Periodo`,
 1 AS `Periodo`,
 1 AS `Fecha_Inicio`,
 1 AS `Fecha_Fin`,
 1 AS `Estado_Periodo`,
 1 AS `ID_Carrera`,
 1 AS `Carrera`,
 1 AS `ID_Plan`,
 1 AS `Version_Plan`,
 1 AS `Semestre`,
 1 AS `ID_Materia`,
 1 AS `Materia`,
 1 AS `Creditos`,
 1 AS `Tipo_Materia`,
 1 AS `Seccion`,
 1 AS `Cantidad_Correlativas`,
 1 AS `Correlativas_Requeridas`,
 1 AS `Habilita_A`,
 1 AS `ID_Profesor`,
 1 AS `Profesor`,
 1 AS `Email_Profesor`,
 1 AS `Especialidad_Profesor`,
 1 AS `Estado_Profesor`,
 1 AS `Cupo`,
 1 AS `Inscriptos`,
 1 AS `Cupos_Disponibles`,
 1 AS `Porcentaje_Ocupacion`,
 1 AS `Estado_Oferta`,
 1 AS `Disponibilidad`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_reporte_ofertas_correlativas`
--

DROP TABLE IF EXISTS `vw_reporte_ofertas_correlativas`;
/*!50001 DROP VIEW IF EXISTS `vw_reporte_ofertas_correlativas`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_reporte_ofertas_correlativas` AS SELECT 
 1 AS `ID_Oferta`,
 1 AS `ID_Periodo`,
 1 AS `Periodo`,
 1 AS `ID_Carrera`,
 1 AS `Carrera`,
 1 AS `Semestre`,
 1 AS `ID_Materia`,
 1 AS `Materia`,
 1 AS `Seccion`,
 1 AS `Profesor`,
 1 AS `ID_Materia_Correlativa`,
 1 AS `Materia_Correlativa`,
 1 AS `Semestre_Correlativa`,
 1 AS `Estado_Oferta`,
 1 AS `Disponibilidad`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_verificacion_plan_oferta`
--

DROP TABLE IF EXISTS `vw_verificacion_plan_oferta`;
/*!50001 DROP VIEW IF EXISTS `vw_verificacion_plan_oferta`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_verificacion_plan_oferta` AS SELECT 
 1 AS `ID_Periodo`,
 1 AS `Periodo`,
 1 AS `Estado_Periodo`,
 1 AS `ID_Carrera`,
 1 AS `Carrera`,
 1 AS `ID_Plan`,
 1 AS `Version_Plan`,
 1 AS `Semestre`,
 1 AS `Codigo`,
 1 AS `Materia`,
 1 AS `Creditos`,
 1 AS `Tipo_Materia`,
 1 AS `Correlativas`,
 1 AS `ID_Oferta`,
 1 AS `Seccion`,
 1 AS `Profesor`,
 1 AS `Cupo`,
 1 AS `Estado_Oferta`,
 1 AS `Verificacion`*/;
SET character_set_client = @saved_cs_client;

--
-- Dumping events for database 'academico'
--

--
-- Dumping routines for database 'academico'
--
/*!50003 DROP FUNCTION IF EXISTS `fn_estado_materia` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` FUNCTION `fn_estado_materia`(
    p_id_estudiante INT,
    p_id_plan       INT,
    p_id_materia    INT
) RETURNS varchar(20) CHARSET utf8mb4 COLLATE utf8mb4_unicode_ci
    READS SQL DATA
BEGIN
    DECLARE v_estado VARCHAR(20) CHARSET utf8mb4 COLLATE utf8mb4_unicode_ci;

    IF fn_materia_aprobada(p_id_estudiante, p_id_plan, p_id_materia) = 1 THEN
        RETURN 'APROBADA';
    END IF;

    SELECT d.Estado
      INTO v_estado
      FROM inscripcion i
      JOIN inscripcion_detalle d ON d.ID_Inscripcion = i.ID_Inscripcion
      JOIN oferta_materia o      ON o.ID_Oferta      = d.ID_Oferta
     WHERE i.ID_Estudiante = p_id_estudiante
       AND o.ID_Plan       = p_id_plan
       AND o.ID_Materia    = p_id_materia
       AND i.Estado       <> 'ANULADA'
     ORDER BY i.ID_Periodo DESC, i.ID_Inscripcion DESC
     LIMIT 1;

    RETURN COALESCE(v_estado, 'SIN HISTORIAL');
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP FUNCTION IF EXISTS `fn_materia_aprobada` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` FUNCTION `fn_materia_aprobada`(
    p_id_estudiante INT,
    p_id_plan       INT,
    p_id_materia    INT
) RETURNS tinyint
    READS SQL DATA
BEGIN
    RETURN EXISTS (
        SELECT 1
          FROM inscripcion i
          JOIN inscripcion_detalle d ON d.ID_Inscripcion = i.ID_Inscripcion
          JOIN oferta_materia o      ON o.ID_Oferta      = d.ID_Oferta
         WHERE i.ID_Estudiante = p_id_estudiante
           AND o.ID_Plan       = p_id_plan
           AND o.ID_Materia    = p_id_materia
           AND d.Estado        = 'APROBADA'
    );
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_carrera_actualizar` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_carrera_actualizar`(
    IN p_id_carrera INT,
    IN p_nombre_carrera VARCHAR(120),
    IN p_duracion_anios TINYINT,
    IN p_estado VARCHAR(10)
)
BEGIN
    UPDATE Carrera
    SET
        Nombre_Carrera = p_nombre_carrera,
        Duracion_Anos = p_duracion_anios,
        Estado = p_estado
    WHERE ID_Carrera = p_id_carrera;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_carrera_anterior` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_carrera_anterior`(
    IN p_id_carrera INT
)
BEGIN
    SELECT
        id_carrera,
        nombre_carrera,
        duracion_anos,
        estado
    FROM carrera
    WHERE id_carrera < p_id_carrera
    ORDER BY id_carrera DESC
    LIMIT 1;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_carrera_buscar` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_carrera_buscar`(
    IN p_nombre VARCHAR(120)
)
BEGIN
    SELECT
        id_carrera,
        nombre_carrera,
        duracion_anos,
        estado
    FROM carrera
    WHERE nombre_carrera LIKE CONCAT('%', p_nombre, '%')
    ORDER BY nombre_carrera;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_carrera_eliminar` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_carrera_eliminar`(
    IN p_id_carrera INT
)
BEGIN
    DELETE FROM Carrera
    WHERE ID_Carrera = p_id_carrera;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_carrera_insertar` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_carrera_insertar`(
    IN p_id_carrera INT,
    IN p_nombre_carrera VARCHAR(120),
    IN p_duracion_anios TINYINT,
    IN p_estado VARCHAR(10)
)
BEGIN
    INSERT INTO Carrera (
        ID_Carrera,
        Nombre_Carrera,
        Duracion_Anos,
        Estado
    )
    VALUES (
        p_id_carrera,
        p_nombre_carrera,
        p_duracion_anios,
        p_estado
    );
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_carrera_listar` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_carrera_listar`()
BEGIN
    SELECT
        ID_Carrera AS IDCarrera,
        Nombre_Carrera AS NombreCarrera,
        Duracion_Anos AS DuracionAnos,
        Estado
    FROM Carrera
    ORDER BY ID_Carrera;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_carrera_obtener` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_carrera_obtener`(
    IN p_id_carrera INT
)
BEGIN
    SELECT
        id_carrera,
        nombre_carrera,
        duracion_anos,
        estado
    FROM carrera
    WHERE id_carrera = p_id_carrera;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_carrera_primero` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_carrera_primero`()
BEGIN
    SELECT
        id_carrera,
        nombre_carrera,
        duracion_anos,
        estado
    FROM carrera
    ORDER BY id_carrera ASC
    LIMIT 1;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_carrera_siguiente` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_carrera_siguiente`(
    IN p_id_carrera INT
)
BEGIN
    SELECT
        id_carrera,
        nombre_carrera,
        duracion_anos,
        estado
    FROM carrera
    WHERE id_carrera > p_id_carrera
    ORDER BY id_carrera ASC
    LIMIT 1;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_carrera_ultimo` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_carrera_ultimo`()
BEGIN
    SELECT
        id_carrera,
        nombre_carrera,
        duracion_anos,
        estado
    FROM carrera
    ORDER BY id_carrera DESC
    LIMIT 1;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_estudiante_actualizar` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_estudiante_actualizar`(
    IN p_id_estudiante    INT,
    IN p_nombre_completo  VARCHAR(120),
    IN p_documento        VARCHAR(20),
    IN p_fecha_nacimiento DATE,
    IN p_anio_ingreso     INT,
    IN p_id_carrera       INT,
    IN p_estado           VARCHAR(20)
)
BEGIN
    IF NOT EXISTS (SELECT 1 FROM estudiante
                    WHERE ID_Estudiante = p_id_estudiante) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El estudiante no existe.';
    END IF;

    -- ID_Carrera admite NULL (el DAO envía NULL si no se elige carrera)
    IF p_id_carrera IS NOT NULL
       AND NOT EXISTS (SELECT 1 FROM carrera
                        WHERE ID_Carrera = p_id_carrera) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'La carrera seleccionada no existe.';
    END IF;

    UPDATE estudiante
       SET Nombre_Completo  = p_nombre_completo,
           Documento        = p_documento,
           Fecha_Nacimiento = p_fecha_nacimiento,
           Anio_Ingreso     = p_anio_ingreso,
           ID_Carrera       = p_id_carrera,
           Estado           = IFNULL(NULLIF(p_estado, ''), 'ACTIVO')
     WHERE ID_Estudiante = p_id_estudiante;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_estudiante_buscar_incremental` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_estudiante_buscar_incremental`(
    IN p_termino VARCHAR(100)
        CHARACTER SET utf8mb4
        COLLATE utf8mb4_unicode_ci
)
BEGIN

    DECLARE v_filtro VARCHAR(110)
        CHARACTER SET utf8mb4
        COLLATE utf8mb4_unicode_ci;

    SET v_filtro = CONCAT(
        '%',
        TRIM(IFNULL(p_termino, '')),
        '%'
    );

    SELECT
        ID_Estudiante,
        Nombre_Completo,
        Documento,
        Fecha_Nacimiento,
        Anio_Ingreso,
        ID_Carrera,
        Estado
    FROM estudiante
    WHERE
        (
            Nombre_Completo COLLATE utf8mb4_unicode_ci
            LIKE
            v_filtro COLLATE utf8mb4_unicode_ci
        )
        OR
        (
            Documento COLLATE utf8mb4_unicode_ci
            LIKE
            v_filtro COLLATE utf8mb4_unicode_ci
        )
    ORDER BY Nombre_Completo ASC
    LIMIT 8;

END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_estudiante_eliminar` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_estudiante_eliminar`(
    IN p_id_estudiante INT
)
BEGIN
    IF NOT EXISTS (SELECT 1 FROM estudiante
                    WHERE ID_Estudiante = p_id_estudiante) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El estudiante no existe.';
    END IF;

    IF EXISTS (SELECT 1 FROM inscripcion
                WHERE ID_Estudiante = p_id_estudiante) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'No se puede eliminar: el estudiante tiene inscripciones. Puede cambiar su estado a INACTIVO.';
    END IF;

    DELETE FROM estudiante
     WHERE ID_Estudiante = p_id_estudiante;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_estudiante_listar` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_estudiante_listar`()
BEGIN
    SELECT 
        e.ID_Estudiante,
        e.Nombre_Completo,
        e.Documento,
        e.Fecha_Nacimiento,
        e.Anio_Ingreso,
        e.ID_Carrera,
        c.Nombre_Carrera
    FROM Estudiante e
    LEFT JOIN Carrera c ON e.ID_Carrera = c.ID_Carrera
    ORDER BY e.ID_Estudiante;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_estudiante_listar_por_carrera` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_estudiante_listar_por_carrera`(IN p_id_carrera INT)
BEGIN
    SELECT
        e.ID_Estudiante,
        e.Nombre_Completo,
        e.Documento,
        e.Fecha_Nacimiento,
        e.Anio_Ingreso,
        e.ID_Carrera,
        c.Nombre_Carrera AS Nombre_Carrera,
        e.Estado
    FROM estudiante e
    LEFT JOIN carrera c
           ON c.ID_Carrera = e.ID_Carrera
    WHERE p_id_carrera IS NULL
       OR e.ID_Carrera = p_id_carrera
    ORDER BY e.Nombre_Completo;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_inscripcion_listado` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_inscripcion_listado`(
    IN p_id_periodo    INT,
    IN p_id_carrera    INT,
    IN p_situacion     VARCHAR(12),
    IN p_id_estudiante INT
)
BEGIN
    DECLARE v_situacion VARCHAR(12)
        DEFAULT UPPER(COALESCE(NULLIF(TRIM(p_situacion), ''), 'TODAS'));

    IF NOT EXISTS (SELECT 1 FROM periodo_academico
                    WHERE ID_Periodo = p_id_periodo) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El período académico no existe.';
    END IF;

    IF v_situacion NOT IN ('TODAS', 'INSCRIPTAS', 'PENDIENTES') THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'La situación debe ser TODAS, INSCRIPTAS o PENDIENTES.';
    END IF;

    SELECT r.*
      FROM (
            -- ---------- Materias inscriptas ----------
            SELECT e.ID_Estudiante,
                   e.Nombre_Completo       AS Estudiante,
                   e.Documento,
                   c.Nombre_Carrera        AS Carrera,
                   pm.Semestre,
                   m.Nombre_Materia        AS Materia,
                   o.Seccion,
                   p.Nombre_Completo       AS Profesor,
                   'INSCRIPTA'             AS Situacion,
                   CONCAT(i.Estado, ' / ', d.Estado) AS Estado,
                   CONCAT('Inscripción N.º ', i.ID_Inscripcion,
                          ' del ', DATE_FORMAT(i.Fecha_Inscripcion, '%d/%m/%Y'))
                                           AS Motivo
              FROM inscripcion i
              JOIN inscripcion_detalle d ON d.ID_Inscripcion = i.ID_Inscripcion
              JOIN oferta_materia o      ON o.ID_Oferta      = d.ID_Oferta
              JOIN plan_materia pm       ON pm.ID_Plan       = o.ID_Plan
                                        AND pm.ID_Materia    = o.ID_Materia
              JOIN materia m             ON m.ID_Materia     = o.ID_Materia
              JOIN profesor p            ON p.ID_Profesor    = o.ID_Profesor
              JOIN estudiante e          ON e.ID_Estudiante  = i.ID_Estudiante
              LEFT JOIN carrera c        ON c.ID_Carrera     = e.ID_Carrera
             WHERE i.ID_Periodo = p_id_periodo
               AND i.Estado IN ('PENDIENTE', 'CONFIRMADA')
               AND d.Estado <> 'RETIRADA'
               AND (p_id_carrera    IS NULL OR e.ID_Carrera    = p_id_carrera)
               AND (p_id_estudiante IS NULL OR e.ID_Estudiante = p_id_estudiante)
               AND v_situacion IN ('TODAS', 'INSCRIPTAS')

            UNION ALL

            -- ---------- Materias pendientes, con motivo ----------
            SELECT x.ID_Estudiante, x.Estudiante, x.Documento, x.Carrera,
                   x.Semestre, x.Materia, '—' AS Seccion, '—' AS Profesor,
                   'PENDIENTE' AS Situacion,
                   'SIN INSCRIBIR' AS Estado,
                   CASE
                       WHEN x.Estado_Periodo <> 'ABIERTO'
                           THEN 'El período no está abierto.'
                       WHEN x.Abiertas = 0
                           THEN 'La oferta no está abierta.'
                       WHEN x.Correlativas_Pendientes IS NOT NULL
                           THEN CONCAT('Correlativas pendientes: ', x.Correlativas_Pendientes)
                       WHEN x.Con_Cupo = 0
                           THEN 'No hay cupos disponibles.'
                       ELSE 'Habilitada, aún no se inscribió.'
                   END AS Motivo
              FROM (
                    SELECT e.ID_Estudiante,
                           e.Nombre_Completo  AS Estudiante,
                           e.Documento,
                           c.Nombre_Carrera   AS Carrera,
                           v.Semestre_Materia AS Semestre,
                           v.Materia,
                           MAX(v.Estado_Periodo) AS Estado_Periodo,
                           SUM(v.Estado_Oferta = 'ABIERTA') AS Abiertas,
                           SUM(v.Estado_Oferta = 'ABIERTA'
                               AND v.Cupos_Disponibles > 0) AS Con_Cupo,
                           (SELECT GROUP_CONCAT(mc.Nombre_Materia
                                                ORDER BY mc.Nombre_Materia
                                                SEPARATOR ', ')
                              FROM materia_correlativa cor
                              JOIN materia mc ON mc.ID_Materia = cor.ID_Materia_Correlativa
                             WHERE cor.ID_Plan    = v.ID_Plan
                               AND cor.ID_Materia = v.ID_Materia
                               AND fn_materia_aprobada(e.ID_Estudiante,
                                       cor.ID_Plan, cor.ID_Materia_Correlativa) = 0
                           ) AS Correlativas_Pendientes
                      FROM estudiante e
                      JOIN carrera c       ON c.ID_Carrera  = e.ID_Carrera
                      JOIN plan_estudio pe ON pe.ID_Carrera = e.ID_Carrera
                                          AND pe.Vigente    = TRUE
                      JOIN vw_ofertas_academicas v
                                           ON v.ID_Plan     = pe.ID_Plan
                                          AND v.ID_Periodo  = p_id_periodo
                     WHERE e.Estado = 'ACTIVO'
                       AND (p_id_carrera    IS NULL OR e.ID_Carrera    = p_id_carrera)
                       AND (p_id_estudiante IS NULL OR e.ID_Estudiante = p_id_estudiante)
                       AND v_situacion IN ('TODAS', 'PENDIENTES')
                       -- ya aprobada: no se lista
                       AND fn_materia_aprobada(e.ID_Estudiante, v.ID_Plan, v.ID_Materia) = 0
                       -- ya inscripta en alguna sección de la materia en el período
                       AND NOT EXISTS (
                             SELECT 1
                               FROM inscripcion i2
                               JOIN inscripcion_detalle d2 ON d2.ID_Inscripcion = i2.ID_Inscripcion
                               JOIN oferta_materia o2      ON o2.ID_Oferta      = d2.ID_Oferta
                              WHERE i2.ID_Estudiante = e.ID_Estudiante
                                AND i2.ID_Periodo    = p_id_periodo
                                AND i2.Estado IN ('PENDIENTE', 'CONFIRMADA')
                                AND d2.Estado <> 'RETIRADA'
                                AND o2.ID_Plan    = v.ID_Plan
                                AND o2.ID_Materia = v.ID_Materia)
                     GROUP BY e.ID_Estudiante, e.Nombre_Completo, e.Documento,
                              c.Nombre_Carrera, v.ID_Plan, v.ID_Materia,
                              v.Semestre_Materia, v.Materia
                   ) x
           ) r
     ORDER BY r.Estudiante, r.ID_Estudiante,
              (r.Situacion = 'PENDIENTE'), r.Semestre, r.Materia;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_inscripcion_registrar_json` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_inscripcion_registrar_json`(
    IN p_solicitud LONGTEXT   -- texto JSON enviado desde Java
)
BEGIN
    DECLARE v_id_estudiante  INT;
    DECLARE v_id_periodo     INT;
    DECLARE v_id_plan        INT;
    DECLARE v_id_inscripcion INT;
    DECLARE v_estado_insc    VARCHAR(20);
    DECLARE v_id_oferta      INT;
    DECLARE v_id_materia     INT;
    DECLARE v_plan_oferta    INT;
    DECLARE v_periodo_oferta INT;
    DECLARE v_estado_oferta  VARCHAR(20);
    DECLARE v_cupo           INT;
    DECLARE v_inscriptos     INT;
    DECLARE v_materia        VARCHAR(150);
    DECLARE v_pendientes     VARCHAR(500);
    DECLARE v_fin            BOOLEAN DEFAULT FALSE;

    DECLARE cur_ofertas CURSOR FOR
        SELECT DISTINCT jt.id_oferta
          FROM JSON_TABLE(p_solicitud, '$.ofertas[*]'
                 COLUMNS (id_oferta INT PATH '$')) jt;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_fin = TRUE;

    -- Ante cualquier error: deshacer y propagar el mensaje a Java
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    -- ---------- Validaciones de la solicitud ----------
    IF p_solicitud IS NULL OR JSON_VALID(p_solicitud) = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La solicitud JSON no es válida.';
    END IF;

    SET v_id_estudiante = JSON_UNQUOTE(JSON_EXTRACT(p_solicitud, '$.id_estudiante'));
    SET v_id_periodo    = JSON_UNQUOTE(JSON_EXTRACT(p_solicitud, '$.id_periodo'));

    IF v_id_estudiante IS NULL OR v_id_periodo IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Debe indicar id_estudiante e id_periodo.';
    END IF;

    IF JSON_TYPE(JSON_EXTRACT(p_solicitud, '$.ofertas')) <> 'ARRAY'
       OR JSON_LENGTH(p_solicitud, '$.ofertas') = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Debe seleccionar al menos una materia.';
    END IF;

    IF NOT EXISTS (SELECT 1 FROM estudiante
                    WHERE ID_Estudiante = v_id_estudiante AND Estado = 'ACTIVO') THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El estudiante no existe o no está activo.';
    END IF;

    IF NOT EXISTS (SELECT 1 FROM periodo_academico
                    WHERE ID_Periodo = v_id_periodo AND Estado = 'ABIERTO') THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El período no existe o no está abierto para inscripción.';
    END IF;

    SELECT pe.ID_Plan INTO v_id_plan
      FROM estudiante e
      JOIN plan_estudio pe ON pe.ID_Carrera = e.ID_Carrera AND pe.Vigente = TRUE
     WHERE e.ID_Estudiante = v_id_estudiante
     LIMIT 1;

    IF v_id_plan IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'La carrera del estudiante no tiene un plan vigente.';
    END IF;

    START TRANSACTION;

    -- ---------- Cabecera de inscripción ----------
    SELECT ID_Inscripcion, Estado
      INTO v_id_inscripcion, v_estado_insc
      FROM inscripcion
     WHERE ID_Estudiante = v_id_estudiante
       AND ID_Periodo    = v_id_periodo
     FOR UPDATE;

    SET v_fin = FALSE;   -- el SELECT INTO sin filas activa el handler NOT FOUND

    IF v_id_inscripcion IS NULL THEN
        INSERT INTO inscripcion (ID_Estudiante, ID_Periodo, Fecha_Inscripcion, Estado)
        VALUES (v_id_estudiante, v_id_periodo, CURDATE(), 'PENDIENTE');
        SET v_id_inscripcion = LAST_INSERT_ID();
    ELSEIF v_estado_insc = 'ANULADA' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'La inscripción del período está anulada.';
    END IF;

    -- ---------- Recorrer y validar cada oferta ----------
    OPEN cur_ofertas;

    leer: LOOP
        FETCH cur_ofertas INTO v_id_oferta;
        IF v_fin THEN
            LEAVE leer;
        END IF;

        SET v_plan_oferta = NULL;

        -- Bloquear la fila de la oferta para controlar el cupo
        SELECT o.ID_Plan, o.ID_Materia, o.ID_Periodo, o.Estado, o.Cupo, m.Nombre_Materia
          INTO v_plan_oferta, v_id_materia, v_periodo_oferta, v_estado_oferta, v_cupo, v_materia
          FROM oferta_materia o
          JOIN materia m ON m.ID_Materia = o.ID_Materia
         WHERE o.ID_Oferta = v_id_oferta
         FOR UPDATE;

        SET v_fin = FALSE;

        IF v_plan_oferta IS NULL THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Una de las ofertas seleccionadas no existe.';
        END IF;

        IF v_periodo_oferta <> v_id_periodo THEN
            SET @msg = LEFT(CONCAT(v_materia, ': no pertenece al período indicado.'), 128);
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = @msg;
        END IF;

        IF v_plan_oferta <> v_id_plan THEN
            SET @msg = LEFT(CONCAT(v_materia, ': no corresponde al plan del estudiante.'), 128);
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = @msg;
        END IF;

        IF v_estado_oferta <> 'ABIERTA' THEN
            SET @msg = LEFT(CONCAT(v_materia, ': la oferta no está abierta.'), 128);
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = @msg;
        END IF;

        IF fn_materia_aprobada(v_id_estudiante, v_plan_oferta, v_id_materia) = 1 THEN
            SET @msg = LEFT(CONCAT(v_materia, ': ya fue aprobada.'), 128);
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = @msg;
        END IF;

        IF EXISTS (SELECT 1 FROM inscripcion_detalle
                    WHERE ID_Inscripcion = v_id_inscripcion
                      AND ID_Oferta      = v_id_oferta) THEN
            SET @msg = LEFT(CONCAT(v_materia, ': ya está inscripto.'), 128);
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = @msg;
        END IF;

        -- Correlativas no aprobadas
        SELECT GROUP_CONCAT(mc.Nombre_Materia SEPARATOR ', ')
          INTO v_pendientes
          FROM materia_correlativa cor
          JOIN materia mc ON mc.ID_Materia = cor.ID_Materia_Correlativa
         WHERE cor.ID_Plan    = v_plan_oferta
           AND cor.ID_Materia = v_id_materia
           AND fn_materia_aprobada(v_id_estudiante, cor.ID_Plan,
                                   cor.ID_Materia_Correlativa) = 0;

        IF v_pendientes IS NOT NULL THEN
            SET @msg = LEFT(CONCAT(v_materia, ': debe aprobar ', v_pendientes), 128);
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = @msg;
        END IF;

        -- Cupo
        SELECT COUNT(*) INTO v_inscriptos
          FROM inscripcion_detalle d
          JOIN inscripcion i ON i.ID_Inscripcion = d.ID_Inscripcion
         WHERE d.ID_Oferta = v_id_oferta
           AND i.Estado IN ('PENDIENTE', 'CONFIRMADA');

        IF v_inscriptos >= v_cupo THEN
            SET @msg = LEFT(CONCAT(v_materia, ': no hay cupos disponibles.'), 128);
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = @msg;
        END IF;

        INSERT INTO inscripcion_detalle (ID_Inscripcion, ID_Oferta, Nota_Final, Estado)
        VALUES (v_id_inscripcion, v_id_oferta, NULL, 'CURSANDO');
    END LOOP;

    CLOSE cur_ofertas;

    COMMIT;

    -- ---------- Respuesta ----------
    SELECT JSON_OBJECT(
        'ok',             TRUE,
        'mensaje',        'Inscripción registrada correctamente.',
        'id_inscripcion', v_id_inscripcion,
        'materias', (
            SELECT JSON_ARRAYAGG(JSON_OBJECT(
                       'id_oferta', o.ID_Oferta,
                       'materia',   m.Nombre_Materia,
                       'seccion',   o.Seccion,
                       'estado',    d.Estado))
              FROM inscripcion_detalle d
              JOIN oferta_materia o ON o.ID_Oferta  = d.ID_Oferta
              JOIN materia m        ON m.ID_Materia = o.ID_Materia
             WHERE d.ID_Inscripcion = v_id_inscripcion)
    ) AS json_resultado;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_insertar_estudiante` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_insertar_estudiante`(
    IN p_nombre_completo VARCHAR(120),
    IN p_documento VARCHAR(20),
    IN p_fecha_nacimiento DATE,
    IN p_anio_ingreso INT,
    IN p_id_carrera INT,
    IN p_estado VARCHAR(20)
)
BEGIN
    -- Insertar omitiendo la columna ID_Estudiante para que actúe el AUTO_INCREMENT
    INSERT INTO estudiante (
        Nombre_Completo, 
        Documento, 
        Fecha_Nacimiento, 
        Anio_Ingreso, 
        ID_Carrera, 
        Estado
    ) 
    VALUES (
        p_nombre_completo, 
        p_documento, 
        p_fecha_nacimiento, 
        p_anio_ingreso, 
        p_id_carrera, 
        IFNULL(p_estado, 'ACTIVO') -- Si viene nulo, por defecto se guarda como ACTIVO
    );
    
    -- Opcional: Retorna el ID que la base de datos acaba de generar automáticamente
    SELECT LAST_INSERT_ID() AS Nuevo_ID_Estudiante;

END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_oferta_agregar` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_oferta_agregar`(
    IN p_id_plan     INT,
    IN p_id_materia  INT,
    IN p_id_periodo  INT,
    IN p_id_profesor INT,
    IN p_seccion     VARCHAR(10),
    IN p_cupo        SMALLINT,
    IN p_estado      VARCHAR(10)
)
BEGIN
    DECLARE v_id INT;

    IF NOT EXISTS (SELECT 1 FROM plan_materia
                   WHERE ID_Plan = p_id_plan AND ID_Materia = p_id_materia) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La materia no pertenece al plan indicado';
    END IF;

    IF NOT EXISTS (SELECT 1 FROM periodo_academico WHERE ID_Periodo = p_id_periodo) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El periodo no existe';
    END IF;

    IF NOT EXISTS (SELECT 1 FROM profesor
                   WHERE ID_Profesor = p_id_profesor AND Estado = 'ACTIVO') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El profesor no existe o está inactivo';
    END IF;

    IF EXISTS (SELECT 1 FROM oferta_materia
               WHERE ID_Plan = p_id_plan AND ID_Materia = p_id_materia
                 AND ID_Periodo = p_id_periodo
                 AND Seccion = COALESCE(NULLIF(p_seccion, ''), 'A') COLLATE utf8mb4_unicode_ci) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Ya existe una oferta para esa materia, periodo y sección';
    END IF;

    SELECT COALESCE(MAX(ID_Oferta), 0) + 1 INTO v_id FROM oferta_materia;

    INSERT INTO oferta_materia
        (ID_Oferta, ID_Plan, ID_Materia, ID_Periodo, ID_Profesor, Seccion, Cupo, Estado)
    VALUES
        (v_id, p_id_plan, p_id_materia, p_id_periodo, p_id_profesor,
         COALESCE(NULLIF(p_seccion, ''), 'A'),
         COALESCE(p_cupo, 30),
         COALESCE(NULLIF(p_estado, ''), 'ABIERTA'));

    SELECT v_id AS ID_Oferta_Creada;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_oferta_inscripcion_json` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_oferta_inscripcion_json`(
    IN p_id_estudiante INT,
    IN p_id_periodo    INT
)
BEGIN
    DECLARE v_id_plan INT;

    -- Validar estudiante activo
    IF NOT EXISTS (SELECT 1 FROM estudiante
                    WHERE ID_Estudiante = p_id_estudiante
                      AND Estado = 'ACTIVO') THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El estudiante no existe o no está activo.';
    END IF;

    -- Validar período
    IF NOT EXISTS (SELECT 1 FROM periodo_academico
                    WHERE ID_Periodo = p_id_periodo) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El período académico no existe.';
    END IF;

    -- Plan vigente de la carrera del estudiante
    SELECT pe.ID_Plan
      INTO v_id_plan
      FROM estudiante e
      JOIN plan_estudio pe ON pe.ID_Carrera = e.ID_Carrera
                          AND pe.Vigente = TRUE
     WHERE e.ID_Estudiante = p_id_estudiante
     LIMIT 1;

    IF v_id_plan IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'La carrera del estudiante no tiene un plan vigente.';
    END IF;

    SELECT JSON_OBJECT(
        'estudiante', (
            SELECT JSON_OBJECT(
                       'id_estudiante', e.ID_Estudiante,
                       'nombre',        e.Nombre_Completo,
                       'id_carrera',    c.ID_Carrera,
                       'carrera',       c.Nombre_Carrera,
                       'id_plan',       v_id_plan)
              FROM estudiante e
              JOIN carrera c ON c.ID_Carrera = e.ID_Carrera
             WHERE e.ID_Estudiante = p_id_estudiante),

        'periodo', (
            SELECT JSON_OBJECT(
                       'id_periodo',  pa.ID_Periodo,
                       'descripcion', CONCAT(pa.Anio, ' - ', pa.Numero_Semestre, '° Semestre'),
                       'estado',      pa.Estado)
              FROM periodo_academico pa
             WHERE pa.ID_Periodo = p_id_periodo),

        'ofertas', COALESCE((
            SELECT JSON_ARRAYAGG(x.oferta)
              FROM (
                    SELECT JSON_OBJECT(
                               'id_oferta',         b.ID_Oferta,
                               'id_materia',        b.ID_Materia,
                               'materia',           b.Materia,
                               'semestre',          b.Semestre_Materia,
                               'creditos',          b.Creditos,
                               'tipo',              b.Tipo_Materia,
                               'seccion',           b.Seccion,
                               'profesor',          b.Profesor,
                               'cupo',              b.Cupo,
                               'inscriptos',        b.Inscriptos,
                               'cupos_disponibles', b.Cupos_Disponibles,
                               'estado_oferta',     b.Estado_Oferta,
                               'ya_inscripto',      (b.ya_inscripto = 1),
                               'ya_aprobada',       (b.ya_aprobada  = 1),
                               'correlativas',      b.correlativas,
                               'correlativas_cumplidas', (b.pendientes = 0),
                               'puede_inscribirse', (b.motivo IS NULL),
                               'motivo',            b.motivo
                           ) AS oferta,
                           b.Semestre_Materia,
                           b.Materia
                      FROM (
                            SELECT v.*,
                                   a.ya_inscripto,
                                   a.ya_aprobada,
                                   a.pendientes,
                                   a.correlativas,
                                   CASE
                                       WHEN v.Estado_Periodo <> 'ABIERTO'
                                           THEN 'El período no está abierto.'
                                       WHEN v.Estado_Oferta  <> 'ABIERTA'
                                           THEN CONCAT('La oferta está ', LOWER(v.Estado_Oferta), '.')
                                       WHEN a.ya_aprobada = 1
                                           THEN 'La materia ya fue aprobada.'
                                       WHEN a.ya_inscripto = 1
                                           THEN 'Ya está inscripto en esta materia.'
                                       WHEN v.Cupos_Disponibles <= 0
                                           THEN 'No hay cupos disponibles.'
                                       WHEN a.pendientes > 0
                                           THEN CONCAT('Correlativas pendientes: ', a.nombres_pendientes)
                                       ELSE NULL
                                   END AS motivo
                              FROM vw_ofertas_academicas v
                              JOIN LATERAL (
                                    SELECT
                                        -- ¿Ya está inscripto en esta oferta?
                                        EXISTS (
                                            SELECT 1
                                              FROM inscripcion i
                                              JOIN inscripcion_detalle d
                                                ON d.ID_Inscripcion = i.ID_Inscripcion
                                             WHERE i.ID_Estudiante = p_id_estudiante
                                               AND i.Estado IN ('PENDIENTE','CONFIRMADA')
                                               AND d.ID_Oferta = v.ID_Oferta
                                        ) AS ya_inscripto,

                                        fn_materia_aprobada(p_id_estudiante, v.ID_Plan, v.ID_Materia)
                                            AS ya_aprobada,

                                        -- Cantidad de correlativas no aprobadas
                                        (SELECT COUNT(*)
                                           FROM materia_correlativa cor
                                          WHERE cor.ID_Plan    = v.ID_Plan
                                            AND cor.ID_Materia = v.ID_Materia
                                            AND fn_materia_aprobada(p_id_estudiante,
                                                    cor.ID_Plan, cor.ID_Materia_Correlativa) = 0
                                        ) AS pendientes,

                                        -- Nombres de las correlativas no aprobadas
                                        (SELECT GROUP_CONCAT(mc.Nombre_Materia SEPARATOR ', ')
                                           FROM materia_correlativa cor
                                           JOIN materia mc ON mc.ID_Materia = cor.ID_Materia_Correlativa
                                          WHERE cor.ID_Plan    = v.ID_Plan
                                            AND cor.ID_Materia = v.ID_Materia
                                            AND fn_materia_aprobada(p_id_estudiante,
                                                    cor.ID_Plan, cor.ID_Materia_Correlativa) = 0
                                        ) AS nombres_pendientes,

                                        -- Arreglo JSON con cada correlativa evaluada
                                        COALESCE((
                                            SELECT JSON_ARRAYAGG(JSON_OBJECT(
                                                       'id_materia', mc.ID_Materia,
                                                       'materia',    mc.Nombre_Materia,
                                                       'semestre',   pmc.Semestre,
                                                       'estado',     fn_estado_materia(p_id_estudiante,
                                                                         cor.ID_Plan, cor.ID_Materia_Correlativa),
                                                       'cumplida',   (fn_materia_aprobada(p_id_estudiante,
                                                                         cor.ID_Plan, cor.ID_Materia_Correlativa) = 1)
                                                   ))
                                              FROM materia_correlativa cor
                                              JOIN materia mc       ON mc.ID_Materia = cor.ID_Materia_Correlativa
                                              JOIN plan_materia pmc ON pmc.ID_Plan    = cor.ID_Plan
                                                                   AND pmc.ID_Materia = cor.ID_Materia_Correlativa
                                             WHERE cor.ID_Plan    = v.ID_Plan
                                               AND cor.ID_Materia = v.ID_Materia
                                        ), JSON_ARRAY()) AS correlativas
                              ) a ON TRUE
                             WHERE v.ID_Periodo = p_id_periodo
                               AND v.ID_Plan    = v_id_plan
                           ) b
                     ORDER BY b.Semestre_Materia, b.Materia
                   ) x
        ), JSON_ARRAY())
    ) AS json_resultado;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_periodo_listar` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_periodo_listar`()
BEGIN
    SELECT ID_Periodo,
           CONCAT(Anio, ' - ', Numero_Semestre, '° Semestre',
                  CASE WHEN Estado = 'ABIERTO' THEN ' (abierto)' ELSE '' END) AS Descripcion
      FROM periodo_academico
     ORDER BY ID_Periodo DESC;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_periodo_listar_abiertos` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_periodo_listar_abiertos`()
BEGIN
    SELECT ID_Periodo,
           CONCAT(Anio, ' - ', Numero_Semestre, '° Semestre') AS Descripcion
      FROM periodo_academico
     WHERE Estado = 'ABIERTO'
     ORDER BY ID_Periodo DESC;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_plan_activar` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_plan_activar`(
    IN p_id_plan INT
)
BEGIN
    DECLARE v_id_carrera INT;

    SELECT ID_Carrera
    INTO v_id_carrera
    FROM Plan_Estudio
    WHERE ID_Plan = p_id_plan;

    IF v_id_carrera IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El plan de estudio indicado no existe.';
    END IF;

    UPDATE Plan_Estudio
    SET Vigente = FALSE
    WHERE ID_Carrera = v_id_carrera;

    UPDATE Plan_Estudio
    SET Vigente = TRUE
    WHERE ID_Plan = p_id_plan;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_profesor_actualizar` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_profesor_actualizar`(
    IN p_id_profesor INT,

    IN p_nombre_completo VARCHAR(120)
        CHARACTER SET utf8mb4
        COLLATE utf8mb4_unicode_ci,

    IN p_id_especialidad INT,

    IN p_email VARCHAR(120)
        CHARACTER SET utf8mb4
        COLLATE utf8mb4_unicode_ci,

    IN p_estado VARCHAR(10)
        CHARACTER SET utf8mb4
        COLLATE utf8mb4_unicode_ci
)
BEGIN
    -- Confirmar que existe el profesor
    IF NOT EXISTS (
        SELECT 1
        FROM Profesor
        WHERE ID_Profesor = p_id_profesor
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El profesor no existe.';
    END IF;

    -- Validar nombre completo
    IF p_nombre_completo IS NULL
       OR TRIM(p_nombre_completo) = '' COLLATE utf8mb4_unicode_ci THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El nombre completo es obligatorio.';
    END IF;

    -- Validar especialidad
    IF p_id_especialidad IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Debe seleccionar una especialidad.';
    END IF;

    -- Verificar la existencia de la especialidad
    IF NOT EXISTS (
        SELECT 1
        FROM Especialidad
        WHERE ID_Especialidad = p_id_especialidad
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'La especialidad seleccionada no existe.';
    END IF;

    -- Validar correo
    IF p_email IS NULL
       OR TRIM(p_email) = '' COLLATE utf8mb4_unicode_ci THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El correo electrónico es obligatorio.';
    END IF;

    IF TRIM(p_email) NOT LIKE '%_@_%._%' COLLATE utf8mb4_unicode_ci THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El formato del correo electrónico no es válido.';
    END IF;

    -- Validar estado
    IF p_estado NOT IN (
        'ACTIVO' COLLATE utf8mb4_unicode_ci,
        'INACTIVO' COLLATE utf8mb4_unicode_ci
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El estado debe ser ACTIVO o INACTIVO.';
    END IF;

    -- Validar la unicidad del correo
    IF EXISTS (
        SELECT 1
        FROM Profesor
        WHERE Email COLLATE utf8mb4_unicode_ci =
              LOWER(TRIM(p_email)) COLLATE utf8mb4_unicode_ci
          AND ID_Profesor <> p_id_profesor
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El correo electrónico ya pertenece a otro profesor.';
    END IF;

    -- Actualizar profesor
    UPDATE Profesor
    SET
        Nombre_Completo = TRIM(p_nombre_completo),
        ID_Especialidad = p_id_especialidad,
        Email = LOWER(TRIM(p_email)),
        Estado = p_estado
    WHERE ID_Profesor = p_id_profesor;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_profesor_buscar_nombre` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_profesor_buscar_nombre`(
    IN p_texto VARCHAR(120)
)
BEGIN
    SELECT
        ID_Profesor AS id_profesor,
        Nombre_Completo AS nombre_completo,
        Especialidad AS especialidad,
        Email AS email,
        Estado AS estado
    FROM Profesor
    WHERE Nombre_Completo LIKE CONCAT('%', p_texto, '%')
    ORDER BY Nombre_Completo;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_profesor_eliminar` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_profesor_eliminar`(
    IN p_id_profesor INT
)
BEGIN
    IF EXISTS (
        SELECT 1
        FROM Oferta_Materia
        WHERE ID_Profesor = p_id_profesor
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
            'No se puede eliminar el profesor porque tiene ofertas de materias asignadas.';
    END IF;

    IF EXISTS (
        SELECT 1
        FROM Usuario
        WHERE ID_Profesor = p_id_profesor
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
            'No se puede eliminar el profesor porque tiene una cuenta de usuario asociada.';
    END IF;

    DELETE FROM Profesor
    WHERE ID_Profesor = p_id_profesor;

    IF ROW_COUNT() = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El profesor no existe.';
    END IF;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_profesor_insertar` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_profesor_insertar`(
    IN p_id_profesor INT,
    IN p_nombre_completo VARCHAR(120),
    IN p_id_especialidad INT,
    IN p_email VARCHAR(120),
    IN p_estado VARCHAR(10)
)
BEGIN
    INSERT INTO Profesor (
        ID_Profesor,
        Nombre_Completo,
        ID_Especialidad,
        Email,
        Estado
    )
    VALUES (
        p_id_profesor,
        p_nombre_completo,
        p_id_especialidad,
        p_email,
        p_estado
    );
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_profesor_listar` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_profesor_listar`()
BEGIN
    SELECT
        ID_Profesor AS id_profesor,
        Nombre_Completo AS nombre_completo,
        Especialidad AS especialidad,
        Email AS email,
        Estado AS estado
    FROM Profesor
    ORDER BY Nombre_Completo;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_profesor_obtener` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_profesor_obtener`(
    IN p_id_profesor INT
)
BEGIN
    SELECT
        ID_Profesor AS id_profesor,
        Nombre_Completo AS nombre_completo,
        Especialidad AS especialidad,
        Email AS email,
        Estado AS estado
    FROM Profesor
    WHERE ID_Profesor = p_id_profesor;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_reporte_ofertas_academicas` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_reporte_ofertas_academicas`(
    IN p_id_carrera INT,
    IN p_semestre   TINYINT,
    IN p_id_periodo INT
)
BEGIN
    SELECT
        Periodo, Carrera, Semestre, ID_Materia, Materia, Creditos,
        Tipo_Materia, Seccion, Correlativas_Requeridas, Habilita_A,
        Profesor, Especialidad_Profesor, Estado_Profesor,
        Cupo, Inscriptos, Cupos_Disponibles, Porcentaje_Ocupacion,
        Estado_Oferta, Disponibilidad
    FROM vw_reporte_ofertas_academicas
    WHERE (p_id_carrera IS NULL OR p_id_carrera = 0 OR ID_Carrera = p_id_carrera)
      AND (p_semestre   IS NULL OR p_semestre   = 0 OR Semestre   = p_semestre)
      AND (p_id_periodo IS NULL OR p_id_periodo = 0 OR ID_Periodo = p_id_periodo)
    ORDER BY ID_Periodo, Carrera, Semestre, Materia, Seccion;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_usuario_buscar_nombre` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_usuario_buscar_nombre`(
    IN p_texto VARCHAR(50)
)
BEGIN
    SELECT
        u.ID_Usuario AS id_usuario,
        u.Nombre_Usuario AS nombre_usuario,
        u.Rol AS rol,
        u.Estado AS estado,
        u.ID_Estudiante AS id_estudiante,
        u.ID_Profesor AS id_profesor
    FROM Usuario u
    WHERE u.Nombre_Usuario LIKE CONCAT('%', p_texto, '%')
    ORDER BY u.Nombre_Usuario;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_usuario_eliminar` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_usuario_eliminar`(
    IN p_id_usuario INT
)
BEGIN
    DELETE FROM Usuario
    WHERE ID_Usuario = p_id_usuario;

    IF ROW_COUNT() = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El usuario no existe.';
    END IF;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_usuario_listar` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_usuario_listar`()
BEGIN
    SELECT
        u.ID_Usuario AS id_usuario,
        u.Nombre_Usuario AS nombre_usuario,
        u.Rol AS rol,
        u.Estado AS estado,
        u.ID_Estudiante AS id_estudiante,
        e.Nombre_Completo AS estudiante,
        u.ID_Profesor AS id_profesor,
        p.Nombre_Completo AS profesor
    FROM Usuario u
    LEFT JOIN Estudiante e
        ON e.ID_Estudiante = u.ID_Estudiante
    LEFT JOIN Profesor p
        ON p.ID_Profesor = u.ID_Profesor
    ORDER BY u.Nombre_Usuario;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_usuario_obtener` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_usuario_obtener`(
    IN p_id_usuario INT
)
BEGIN
    SELECT
        u.ID_Usuario AS id_usuario,
        u.Nombre_Usuario AS nombre_usuario,
        u.Clave_Hash AS clave_hash,
        u.Rol AS rol,
        u.Estado AS estado,
        u.ID_Estudiante AS id_estudiante,
        u.ID_Profesor AS id_profesor
    FROM Usuario u
    WHERE u.ID_Usuario = p_id_usuario;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_verificar_plan_oferta` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_verificar_plan_oferta`(
    IN p_id_carrera INT,
    IN p_semestre   TINYINT,
    IN p_id_periodo INT,
    IN p_estado     VARCHAR(10)
)
BEGIN
    -- Detalle
    SELECT Periodo, Carrera, Semestre, Codigo, Materia, Creditos, Tipo_Materia,
           Correlativas, Seccion, Profesor, Cupo, Estado_Oferta, Verificacion
    FROM vw_verificacion_plan_oferta
    WHERE ID_Periodo = p_id_periodo
      AND (p_id_carrera IS NULL OR p_id_carrera = 0 OR ID_Carrera = p_id_carrera)
      AND (p_semestre   IS NULL OR p_semestre   = 0 OR Semestre   = p_semestre)
      AND (p_estado IS NULL OR p_estado = ''
           OR (p_estado = 'FALTA'    AND ID_Oferta IS NULL)
           OR (p_estado = 'OFERTADA' AND ID_Oferta IS NOT NULL))
    ORDER BY Carrera, Semestre, Codigo, Seccion;

    -- Resumen por carrera y semestre
    SELECT Carrera, Semestre,
           COUNT(DISTINCT Codigo)                                   AS Materias_Plan,
           COUNT(DISTINCT CASE WHEN ID_Oferta IS NOT NULL THEN Codigo END) AS Ofertadas,
           COUNT(DISTINCT CASE WHEN ID_Oferta IS NULL     THEN Codigo END) AS Faltan_Cargar
    FROM vw_verificacion_plan_oferta
    WHERE ID_Periodo = p_id_periodo
      AND (p_id_carrera IS NULL OR p_id_carrera = 0 OR ID_Carrera = p_id_carrera)
      AND (p_semestre   IS NULL OR p_semestre   = 0 OR Semestre   = p_semestre)
    GROUP BY Carrera, Semestre
    ORDER BY Carrera, Semestre;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Final view structure for view `vw_estado_materias_estudiante`
--

/*!50001 DROP VIEW IF EXISTS `vw_estado_materias_estudiante`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_estado_materias_estudiante` AS select `e`.`ID_Estudiante` AS `ID_Estudiante`,`e`.`Nombre_Completo` AS `Estudiante`,`c`.`Nombre_Carrera` AS `Nombre_Carrera`,`pe`.`ID_Plan` AS `ID_Plan`,`pm`.`Semestre` AS `Semestre`,`m`.`ID_Materia` AS `ID_Materia`,`m`.`Nombre_Materia` AS `Nombre_Materia`,`m`.`Creditos` AS `Creditos`,`pm`.`Tipo` AS `Tipo`,coalesce((select `d`.`Estado` from ((`inscripcion` `i` join `inscripcion_detalle` `d` on((`d`.`ID_Inscripcion` = `i`.`ID_Inscripcion`))) join `oferta_materia` `o` on((`o`.`ID_Oferta` = `d`.`ID_Oferta`))) where ((`i`.`ID_Estudiante` = `e`.`ID_Estudiante`) and (`o`.`ID_Plan` = `pm`.`ID_Plan`) and (`o`.`ID_Materia` = `pm`.`ID_Materia`)) order by `i`.`ID_Periodo` desc,`i`.`ID_Inscripcion` desc limit 1),'SIN HISTORIAL') AS `Ultimo_Estado_Materia`,(case when exists(select 1 from ((`inscripcion` `i` join `inscripcion_detalle` `d` on((`d`.`ID_Inscripcion` = `i`.`ID_Inscripcion`))) join `oferta_materia` `o` on((`o`.`ID_Oferta` = `d`.`ID_Oferta`))) where ((`i`.`ID_Estudiante` = `e`.`ID_Estudiante`) and (`o`.`ID_Plan` = `pm`.`ID_Plan`) and (`o`.`ID_Materia` = `pm`.`ID_Materia`) and (`d`.`Estado` = 'APROBADA'))) then 'APROBADA' else 'NO APROBADA' end) AS `Situacion_Materia`,(case when exists(select 1 from ((`inscripcion` `i` join `inscripcion_detalle` `d` on((`d`.`ID_Inscripcion` = `i`.`ID_Inscripcion`))) join `oferta_materia` `o` on((`o`.`ID_Oferta` = `d`.`ID_Oferta`))) where ((`i`.`ID_Estudiante` = `e`.`ID_Estudiante`) and (`o`.`ID_Plan` = `pm`.`ID_Plan`) and (`o`.`ID_Materia` = `pm`.`ID_Materia`) and (`d`.`Estado` = 'APROBADA'))) then 'YA APROBADA' when (not exists(select 1 from `plan_materia` `pm_anterior` where ((`pm_anterior`.`ID_Plan` = `pm`.`ID_Plan`) and (`pm_anterior`.`Semestre` = (`pm`.`Semestre` - 1)) and (`pm_anterior`.`Tipo` = 'OBLIGATORIA') and exists(select 1 from ((`inscripcion` `i` join `inscripcion_detalle` `d` on((`d`.`ID_Inscripcion` = `i`.`ID_Inscripcion`))) join `oferta_materia` `o` on((`o`.`ID_Oferta` = `d`.`ID_Oferta`))) where ((`i`.`ID_Estudiante` = `e`.`ID_Estudiante`) and (`o`.`ID_Plan` = `pm_anterior`.`ID_Plan`) and (`o`.`ID_Materia` = `pm_anterior`.`ID_Materia`) and (`d`.`Estado` = 'APROBADA'))) is false))) then 'HABILITADA' else 'NO HABILITADA' end) AS `Estado_Habilitacion` from ((((`estudiante` `e` join `carrera` `c` on((`c`.`ID_Carrera` = `e`.`ID_Carrera`))) join `plan_estudio` `pe` on(((`pe`.`ID_Carrera` = `e`.`ID_Carrera`) and (`pe`.`Vigente` = true)))) join `plan_materia` `pm` on((`pm`.`ID_Plan` = `pe`.`ID_Plan`))) join `materia` `m` on((`m`.`ID_Materia` = `pm`.`ID_Materia`))) where (`e`.`Estado` = 'ACTIVO') */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_estudiantes`
--

/*!50001 DROP VIEW IF EXISTS `vw_estudiantes`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_estudiantes` AS select `e`.`ID_Estudiante` AS `IDEstudiante`,`e`.`Nombre_Completo` AS `NombreCompleto`,`e`.`Documento` AS `Documento`,cast(`e`.`Fecha_Nacimiento` as char charset utf8mb4) AS `FechaNacimiento`,`e`.`Anio_Ingreso` AS `AnioIngreso`,`e`.`ID_Carrera` AS `IDCarrera`,`c`.`Nombre_Carrera` AS `NombreCarrera` from (`estudiante` `e` left join `carrera` `c` on((`e`.`ID_Carrera` = `c`.`ID_Carrera`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_estudiantes_habilitados`
--

/*!50001 DROP VIEW IF EXISTS `vw_estudiantes_habilitados`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_estudiantes_habilitados` AS select `e`.`ID_Estudiante` AS `ID_Estudiante`,`e`.`Nombre_Completo` AS `Estudiante`,`c`.`Nombre_Carrera` AS `Nombre_Carrera`,`pe`.`ID_Plan` AS `ID_Plan`,`s`.`Semestre` AS `Semestre_Habilitable`,(case when (not exists(select 1 from `plan_materia` `pm_anterior` where ((`pm_anterior`.`ID_Plan` = `pe`.`ID_Plan`) and (`pm_anterior`.`Semestre` = (`s`.`Semestre` - 1)) and (`pm_anterior`.`Tipo` = 'OBLIGATORIA') and exists(select 1 from ((`inscripcion` `i` join `inscripcion_detalle` `d` on((`d`.`ID_Inscripcion` = `i`.`ID_Inscripcion`))) join `oferta_materia` `o` on((`o`.`ID_Oferta` = `d`.`ID_Oferta`))) where ((`i`.`ID_Estudiante` = `e`.`ID_Estudiante`) and (`o`.`ID_Plan` = `pm_anterior`.`ID_Plan`) and (`o`.`ID_Materia` = `pm_anterior`.`ID_Materia`) and (`d`.`Estado` = 'APROBADA'))) is false))) then 'HABILITADO' else 'NO HABILITADO' end) AS `Estado_Habilitacion`,(select count(0) from `plan_materia` `pm_anterior` where ((`pm_anterior`.`ID_Plan` = `pe`.`ID_Plan`) and (`pm_anterior`.`Semestre` = (`s`.`Semestre` - 1)) and (`pm_anterior`.`Tipo` = 'OBLIGATORIA') and exists(select 1 from ((`inscripcion` `i` join `inscripcion_detalle` `d` on((`d`.`ID_Inscripcion` = `i`.`ID_Inscripcion`))) join `oferta_materia` `o` on((`o`.`ID_Oferta` = `d`.`ID_Oferta`))) where ((`i`.`ID_Estudiante` = `e`.`ID_Estudiante`) and (`o`.`ID_Plan` = `pm_anterior`.`ID_Plan`) and (`o`.`ID_Materia` = `pm_anterior`.`ID_Materia`) and (`d`.`Estado` = 'APROBADA'))) is false)) AS `Materias_Pendientes_Semestre_Anterior` from (((`estudiante` `e` join `carrera` `c` on((`c`.`ID_Carrera` = `e`.`ID_Carrera`))) join `plan_estudio` `pe` on(((`pe`.`ID_Carrera` = `e`.`ID_Carrera`) and (`pe`.`Vigente` = true)))) join (select distinct `plan_materia`.`ID_Plan` AS `ID_Plan`,`plan_materia`.`Semestre` AS `Semestre` from `plan_materia`) `s` on((`s`.`ID_Plan` = `pe`.`ID_Plan`))) where (`e`.`Estado` = 'ACTIVO') */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_estudiantes_inscriptos_materia`
--

/*!50001 DROP VIEW IF EXISTS `vw_estudiantes_inscriptos_materia`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_estudiantes_inscriptos_materia` AS select `i`.`ID_Inscripcion` AS `ID_Inscripcion`,`e`.`ID_Estudiante` AS `ID_Estudiante`,`e`.`Nombre_Completo` AS `Estudiante`,`c`.`Nombre_Carrera` AS `Nombre_Carrera`,`pa`.`Anio` AS `Anio`,`pa`.`Numero_Semestre` AS `Periodo_Semestre`,`m`.`Nombre_Materia` AS `Nombre_Materia`,`pm`.`Semestre` AS `Semestre_Materia`,`o`.`Seccion` AS `Seccion`,`p`.`Nombre_Completo` AS `Profesor`,`i`.`Estado` AS `Estado_Inscripcion`,`d`.`Estado` AS `Estado_Materia` from ((((((((`inscripcion` `i` join `estudiante` `e` on((`e`.`ID_Estudiante` = `i`.`ID_Estudiante`))) join `carrera` `c` on((`c`.`ID_Carrera` = `e`.`ID_Carrera`))) join `periodo_academico` `pa` on((`pa`.`ID_Periodo` = `i`.`ID_Periodo`))) join `inscripcion_detalle` `d` on((`d`.`ID_Inscripcion` = `i`.`ID_Inscripcion`))) join `oferta_materia` `o` on((`o`.`ID_Oferta` = `d`.`ID_Oferta`))) join `materia` `m` on((`m`.`ID_Materia` = `o`.`ID_Materia`))) join `plan_materia` `pm` on(((`pm`.`ID_Plan` = `o`.`ID_Plan`) and (`pm`.`ID_Materia` = `o`.`ID_Materia`)))) join `profesor` `p` on((`p`.`ID_Profesor` = `o`.`ID_Profesor`))) where (`i`.`Estado` = 'CONFIRMADA') */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_estudiantes_no_habilitados_periodo`
--

/*!50001 DROP VIEW IF EXISTS `vw_estudiantes_no_habilitados_periodo`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_estudiantes_no_habilitados_periodo` AS select distinct `pa`.`ID_Periodo` AS `ID_Periodo`,`pa`.`Anio` AS `Anio`,`pa`.`Numero_Semestre` AS `Periodo_Academico`,`e`.`ID_Estudiante` AS `ID_Estudiante`,`e`.`Nombre_Completo` AS `Estudiante`,`c`.`Nombre_Carrera` AS `Nombre_Carrera`,`pm_destino`.`Semestre` AS `Semestre_Destino`,`m_destino`.`Nombre_Materia` AS `Materia_No_Habilitada`,`pm_pendiente`.`Semestre` AS `Semestre_Pendiente`,`m_pendiente`.`Nombre_Materia` AS `Materia_Pendiente`,coalesce((select `d`.`Estado` from ((`inscripcion` `i_historial` join `inscripcion_detalle` `d` on((`d`.`ID_Inscripcion` = `i_historial`.`ID_Inscripcion`))) join `oferta_materia` `o_historial` on((`o_historial`.`ID_Oferta` = `d`.`ID_Oferta`))) where ((`i_historial`.`ID_Estudiante` = `e`.`ID_Estudiante`) and (`o_historial`.`ID_Plan` = `pm_pendiente`.`ID_Plan`) and (`o_historial`.`ID_Materia` = `pm_pendiente`.`ID_Materia`)) order by `i_historial`.`ID_Periodo` desc,`i_historial`.`ID_Inscripcion` desc limit 1),'SIN HISTORIAL') AS `Estado_Materia_Pendiente`,'NO HABILITADO' AS `Estado_Habilitacion` from (((((((((`inscripcion` `i` join `estudiante` `e` on((`e`.`ID_Estudiante` = `i`.`ID_Estudiante`))) join `carrera` `c` on((`c`.`ID_Carrera` = `e`.`ID_Carrera`))) join `periodo_academico` `pa` on((`pa`.`ID_Periodo` = `i`.`ID_Periodo`))) join `plan_estudio` `pe` on(((`pe`.`ID_Carrera` = `e`.`ID_Carrera`) and (`pe`.`Vigente` = true)))) join `oferta_materia` `o_destino` on(((`o_destino`.`ID_Periodo` = `pa`.`ID_Periodo`) and (`o_destino`.`ID_Plan` = `pe`.`ID_Plan`) and (`o_destino`.`Estado` = 'ABIERTA')))) join `plan_materia` `pm_destino` on(((`pm_destino`.`ID_Plan` = `o_destino`.`ID_Plan`) and (`pm_destino`.`ID_Materia` = `o_destino`.`ID_Materia`)))) join `materia` `m_destino` on((`m_destino`.`ID_Materia` = `pm_destino`.`ID_Materia`))) join `plan_materia` `pm_pendiente` on(((`pm_pendiente`.`ID_Plan` = `pm_destino`.`ID_Plan`) and (`pm_pendiente`.`Semestre` = (`pm_destino`.`Semestre` - 1)) and (`pm_pendiente`.`Tipo` = 'OBLIGATORIA')))) join `materia` `m_pendiente` on((`m_pendiente`.`ID_Materia` = `pm_pendiente`.`ID_Materia`))) where ((`i`.`Estado` in ('PENDIENTE','CONFIRMADA')) and exists(select 1 from ((`inscripcion` `i_aprobacion` join `inscripcion_detalle` `d_aprobacion` on((`d_aprobacion`.`ID_Inscripcion` = `i_aprobacion`.`ID_Inscripcion`))) join `oferta_materia` `o_aprobacion` on((`o_aprobacion`.`ID_Oferta` = `d_aprobacion`.`ID_Oferta`))) where ((`i_aprobacion`.`ID_Estudiante` = `e`.`ID_Estudiante`) and (`o_aprobacion`.`ID_Plan` = `pm_pendiente`.`ID_Plan`) and (`o_aprobacion`.`ID_Materia` = `pm_pendiente`.`ID_Materia`) and (`d_aprobacion`.`Estado` = 'APROBADA'))) is false) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_materias_correlativas`
--

/*!50001 DROP VIEW IF EXISTS `vw_materias_correlativas`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_materias_correlativas` AS select `c`.`Nombre_Carrera` AS `Nombre_Carrera`,`pe`.`ID_Plan` AS `ID_Plan`,`pe`.`Version` AS `Version_Plan`,`pm`.`Semestre` AS `Semestre_Materia`,`m`.`Nombre_Materia` AS `Materia`,`m`.`Creditos` AS `Creditos`,`pm`.`Tipo` AS `Tipo_Materia`,`pmc`.`Semestre` AS `Semestre_Correlativa`,`mc`.`Nombre_Materia` AS `Materia_Correlativa` from ((((((`plan_estudio` `pe` join `carrera` `c` on((`c`.`ID_Carrera` = `pe`.`ID_Carrera`))) join `plan_materia` `pm` on((`pm`.`ID_Plan` = `pe`.`ID_Plan`))) join `materia` `m` on((`m`.`ID_Materia` = `pm`.`ID_Materia`))) left join `materia_correlativa` `cor` on(((`cor`.`ID_Plan` = `pm`.`ID_Plan`) and (`cor`.`ID_Materia` = `pm`.`ID_Materia`)))) left join `plan_materia` `pmc` on(((`pmc`.`ID_Plan` = `cor`.`ID_Plan`) and (`pmc`.`ID_Materia` = `cor`.`ID_Materia_Correlativa`)))) left join `materia` `mc` on((`mc`.`ID_Materia` = `cor`.`ID_Materia_Correlativa`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_materias_por_semestre_carrera`
--

/*!50001 DROP VIEW IF EXISTS `vw_materias_por_semestre_carrera`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_materias_por_semestre_carrera` AS select `c`.`ID_Carrera` AS `ID_Carrera`,`c`.`Nombre_Carrera` AS `Nombre_Carrera`,`c`.`Duracion_Anos` AS `Duracion_Anos`,(`c`.`Duracion_Anos` * 2) AS `Cantidad_Semestres`,`pe`.`ID_Plan` AS `ID_Plan`,`pe`.`Version` AS `Version_Plan`,`pm`.`Semestre` AS `Semestre`,`m`.`ID_Materia` AS `ID_Materia`,`m`.`Nombre_Materia` AS `Nombre_Materia`,`m`.`Creditos` AS `Creditos`,`pm`.`Tipo` AS `Tipo` from (((`carrera` `c` join `plan_estudio` `pe` on((`pe`.`ID_Carrera` = `c`.`ID_Carrera`))) join `plan_materia` `pm` on((`pm`.`ID_Plan` = `pe`.`ID_Plan`))) join `materia` `m` on((`m`.`ID_Materia` = `pm`.`ID_Materia`))) where ((`c`.`Estado` = 'ACTIVA') and (`pe`.`Vigente` = true)) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_ofertas_academicas`
--

/*!50001 DROP VIEW IF EXISTS `vw_ofertas_academicas`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_ofertas_academicas` AS select `o`.`ID_Oferta` AS `ID_Oferta`,`pa`.`ID_Periodo` AS `ID_Periodo`,concat(`pa`.`Anio`,' - ',`pa`.`Numero_Semestre`,'° Semestre') AS `Periodo`,`pa`.`Estado` AS `Estado_Periodo`,`c`.`ID_Carrera` AS `ID_Carrera`,`c`.`Nombre_Carrera` AS `Carrera`,`pe`.`ID_Plan` AS `ID_Plan`,`pe`.`Version` AS `Version_Plan`,`pm`.`Semestre` AS `Semestre_Materia`,`m`.`ID_Materia` AS `ID_Materia`,`m`.`Nombre_Materia` AS `Materia`,`m`.`Creditos` AS `Creditos`,`pm`.`Tipo` AS `Tipo_Materia`,`o`.`Seccion` AS `Seccion`,`p`.`Nombre_Completo` AS `Profesor`,`esp`.`Nombre_Especialidad` AS `Especialidad_Profesor`,coalesce((select group_concat(`mc`.`Nombre_Materia` order by `mc`.`Nombre_Materia` ASC separator ', ') from (`materia_correlativa` `cor` join `materia` `mc` on((`mc`.`ID_Materia` = `cor`.`ID_Materia_Correlativa`))) where ((`cor`.`ID_Plan` = `o`.`ID_Plan`) and (`cor`.`ID_Materia` = `o`.`ID_Materia`))),'Sin correlativa') AS `Correlativa_Requerida`,`o`.`Cupo` AS `Cupo`,coalesce(`t`.`Inscriptos`,0) AS `Inscriptos`,(`o`.`Cupo` - coalesce(`t`.`Inscriptos`,0)) AS `Cupos_Disponibles`,`o`.`Estado` AS `Estado_Oferta`,(case when (`o`.`Estado` <> 'ABIERTA') then `o`.`Estado` when ((`o`.`Cupo` - coalesce(`t`.`Inscriptos`,0)) <= 0) then 'SIN CUPO' else 'DISPONIBLE' end) AS `Disponibilidad` from ((((((((`oferta_materia` `o` join `periodo_academico` `pa` on((`pa`.`ID_Periodo` = `o`.`ID_Periodo`))) join `plan_materia` `pm` on(((`pm`.`ID_Plan` = `o`.`ID_Plan`) and (`pm`.`ID_Materia` = `o`.`ID_Materia`)))) join `plan_estudio` `pe` on((`pe`.`ID_Plan` = `o`.`ID_Plan`))) join `carrera` `c` on((`c`.`ID_Carrera` = `pe`.`ID_Carrera`))) join `materia` `m` on((`m`.`ID_Materia` = `o`.`ID_Materia`))) join `profesor` `p` on((`p`.`ID_Profesor` = `o`.`ID_Profesor`))) left join `especialidad` `esp` on((`esp`.`ID_Especialidad` = `p`.`ID_Especialidad`))) left join (select `d`.`ID_Oferta` AS `ID_Oferta`,count(0) AS `Inscriptos` from (`inscripcion_detalle` `d` join `inscripcion` `i` on((`i`.`ID_Inscripcion` = `d`.`ID_Inscripcion`))) where (`i`.`Estado` in ('PENDIENTE','CONFIRMADA')) group by `d`.`ID_Oferta`) `t` on((`t`.`ID_Oferta` = `o`.`ID_Oferta`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_plan_carrera_materias`
--

/*!50001 DROP VIEW IF EXISTS `vw_plan_carrera_materias`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_plan_carrera_materias` AS select `c`.`ID_Carrera` AS `IDCarrera`,`c`.`Nombre_Carrera` AS `NombreCarrera`,`c`.`Duracion_Anos` AS `DuracionAnos`,`c`.`Estado` AS `EstadoCarrera`,`p`.`ID_Plan` AS `IDPlan`,`p`.`Version` AS `VersionPlan`,`p`.`Anio_Vigencia` AS `AnioVigencia`,`p`.`Vigente` AS `Vigente`,`pm`.`Semestre` AS `Semestre`,`pm`.`Tipo` AS `Tipo`,`m`.`ID_Materia` AS `IDMateria`,`m`.`Nombre_Materia` AS `NombreMateria`,`m`.`Creditos` AS `Creditos` from (((`carrera` `c` join `plan_estudio` `p` on((`p`.`ID_Carrera` = `c`.`ID_Carrera`))) join `plan_materia` `pm` on((`pm`.`ID_Plan` = `p`.`ID_Plan`))) join `materia` `m` on((`m`.`ID_Materia` = `pm`.`ID_Materia`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_plan_materias`
--

/*!50001 DROP VIEW IF EXISTS `vw_plan_materias`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_plan_materias` AS select `c`.`ID_Carrera` AS `ID_Carrera`,`c`.`Nombre_Carrera` AS `Nombre_Carrera`,`pe`.`ID_Plan` AS `ID_Plan`,`pe`.`Version` AS `Version_Plan`,`pm`.`Semestre` AS `Semestre`,`m`.`ID_Materia` AS `ID_Materia`,`m`.`Nombre_Materia` AS `Nombre_Materia`,`m`.`Creditos` AS `Creditos`,`pm`.`Tipo` AS `Tipo` from (((`carrera` `c` join `plan_estudio` `pe` on((`pe`.`ID_Carrera` = `c`.`ID_Carrera`))) join `plan_materia` `pm` on((`pm`.`ID_Plan` = `pe`.`ID_Plan`))) join `materia` `m` on((`m`.`ID_Materia` = `pm`.`ID_Materia`))) where ((`c`.`Estado` = 'ACTIVA') and (`pe`.`Vigente` = true)) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_reporte_ofertas_academicas`
--

/*!50001 DROP VIEW IF EXISTS `vw_reporte_ofertas_academicas`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_reporte_ofertas_academicas` AS select `o`.`ID_Oferta` AS `ID_Oferta`,`pa`.`ID_Periodo` AS `ID_Periodo`,concat(`pa`.`Anio`,' - ',`pa`.`Numero_Semestre`,'° Semestre') AS `Periodo`,`pa`.`Fecha_Inicio` AS `Fecha_Inicio`,`pa`.`Fecha_Fin` AS `Fecha_Fin`,`pa`.`Estado` AS `Estado_Periodo`,`c`.`ID_Carrera` AS `ID_Carrera`,`c`.`Nombre_Carrera` AS `Carrera`,`pe`.`ID_Plan` AS `ID_Plan`,`pe`.`Version` AS `Version_Plan`,`pm`.`Semestre` AS `Semestre`,`m`.`ID_Materia` AS `ID_Materia`,`m`.`Nombre_Materia` AS `Materia`,`m`.`Creditos` AS `Creditos`,`pm`.`Tipo` AS `Tipo_Materia`,`o`.`Seccion` AS `Seccion`,coalesce((select count(0) from `materia_correlativa` `cor` where ((`cor`.`ID_Plan` = `o`.`ID_Plan`) and (`cor`.`ID_Materia` = `o`.`ID_Materia`))),0) AS `Cantidad_Correlativas`,coalesce((select group_concat(concat(`mc`.`ID_Materia`,' - ',`mc`.`Nombre_Materia`,' (',`pmc`.`Semestre`,'° Sem.)') order by `pmc`.`Semestre` ASC,`mc`.`Nombre_Materia` ASC separator ' | ') from ((`materia_correlativa` `cor` join `materia` `mc` on((`mc`.`ID_Materia` = `cor`.`ID_Materia_Correlativa`))) join `plan_materia` `pmc` on(((`pmc`.`ID_Plan` = `cor`.`ID_Plan`) and (`pmc`.`ID_Materia` = `cor`.`ID_Materia_Correlativa`)))) where ((`cor`.`ID_Plan` = `o`.`ID_Plan`) and (`cor`.`ID_Materia` = `o`.`ID_Materia`))),'Sin correlativa') AS `Correlativas_Requeridas`,coalesce((select group_concat(`mh`.`Nombre_Materia` order by `mh`.`Nombre_Materia` ASC separator ' | ') from (`materia_correlativa` `cor` join `materia` `mh` on((`mh`.`ID_Materia` = `cor`.`ID_Materia`))) where ((`cor`.`ID_Plan` = `o`.`ID_Plan`) and (`cor`.`ID_Materia_Correlativa` = `o`.`ID_Materia`))),'-') AS `Habilita_A`,`p`.`ID_Profesor` AS `ID_Profesor`,`p`.`Nombre_Completo` AS `Profesor`,`p`.`Email` AS `Email_Profesor`,coalesce(`esp`.`Nombre_Especialidad`,'Sin especialidad') AS `Especialidad_Profesor`,`p`.`Estado` AS `Estado_Profesor`,`o`.`Cupo` AS `Cupo`,coalesce(`t`.`Inscriptos`,0) AS `Inscriptos`,greatest((`o`.`Cupo` - coalesce(`t`.`Inscriptos`,0)),0) AS `Cupos_Disponibles`,round(((coalesce(`t`.`Inscriptos`,0) * 100) / nullif(`o`.`Cupo`,0)),1) AS `Porcentaje_Ocupacion`,`o`.`Estado` AS `Estado_Oferta`,(case when (`o`.`Estado` = 'CANCELADA') then 'CANCELADA' when (`o`.`Estado` = 'CERRADA') then 'CERRADA' when (`pa`.`Estado` = 'CERRADO') then 'PERIODO CERRADO' when (`pa`.`Estado` = 'PLANIFICADO') then 'PRÓXIMAMENTE' when (`p`.`Estado` = 'INACTIVO') then 'SIN DOCENTE ACTIVO' when ((`o`.`Cupo` - coalesce(`t`.`Inscriptos`,0)) <= 0) then 'SIN CUPO' when ((`o`.`Cupo` - coalesce(`t`.`Inscriptos`,0)) <= (`o`.`Cupo` * 0.10)) then 'ÚLTIMOS CUPOS' else 'DISPONIBLE' end) AS `Disponibilidad` from ((((((((`oferta_materia` `o` join `periodo_academico` `pa` on((`pa`.`ID_Periodo` = `o`.`ID_Periodo`))) join `plan_materia` `pm` on(((`pm`.`ID_Plan` = `o`.`ID_Plan`) and (`pm`.`ID_Materia` = `o`.`ID_Materia`)))) join `plan_estudio` `pe` on((`pe`.`ID_Plan` = `o`.`ID_Plan`))) join `carrera` `c` on((`c`.`ID_Carrera` = `pe`.`ID_Carrera`))) join `materia` `m` on((`m`.`ID_Materia` = `o`.`ID_Materia`))) join `profesor` `p` on((`p`.`ID_Profesor` = `o`.`ID_Profesor`))) left join `especialidad` `esp` on((`esp`.`ID_Especialidad` = `p`.`ID_Especialidad`))) left join (select `d`.`ID_Oferta` AS `ID_Oferta`,count(0) AS `Inscriptos` from (`inscripcion_detalle` `d` join `inscripcion` `i` on((`i`.`ID_Inscripcion` = `d`.`ID_Inscripcion`))) where ((`i`.`Estado` in ('PENDIENTE','CONFIRMADA')) and (`d`.`Estado` <> 'RETIRADA')) group by `d`.`ID_Oferta`) `t` on((`t`.`ID_Oferta` = `o`.`ID_Oferta`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_reporte_ofertas_correlativas`
--

/*!50001 DROP VIEW IF EXISTS `vw_reporte_ofertas_correlativas`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_reporte_ofertas_correlativas` AS select `r`.`ID_Oferta` AS `ID_Oferta`,`r`.`ID_Periodo` AS `ID_Periodo`,`r`.`Periodo` AS `Periodo`,`r`.`ID_Carrera` AS `ID_Carrera`,`r`.`Carrera` AS `Carrera`,`r`.`Semestre` AS `Semestre`,`r`.`ID_Materia` AS `ID_Materia`,`r`.`Materia` AS `Materia`,`r`.`Seccion` AS `Seccion`,`r`.`Profesor` AS `Profesor`,`cor`.`ID_Materia_Correlativa` AS `ID_Materia_Correlativa`,coalesce(`mc`.`Nombre_Materia`,'Sin correlativa') AS `Materia_Correlativa`,`pmc`.`Semestre` AS `Semestre_Correlativa`,`r`.`Estado_Oferta` AS `Estado_Oferta`,`r`.`Disponibilidad` AS `Disponibilidad` from (((`vw_reporte_ofertas_academicas` `r` left join `materia_correlativa` `cor` on(((`cor`.`ID_Plan` = `r`.`ID_Plan`) and (`cor`.`ID_Materia` = `r`.`ID_Materia`)))) left join `materia` `mc` on((`mc`.`ID_Materia` = `cor`.`ID_Materia_Correlativa`))) left join `plan_materia` `pmc` on(((`pmc`.`ID_Plan` = `cor`.`ID_Plan`) and (`pmc`.`ID_Materia` = `cor`.`ID_Materia_Correlativa`)))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_verificacion_plan_oferta`
--

/*!50001 DROP VIEW IF EXISTS `vw_verificacion_plan_oferta`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_verificacion_plan_oferta` AS select `pa`.`ID_Periodo` AS `ID_Periodo`,concat(`pa`.`Anio`,' - ',`pa`.`Numero_Semestre`,'° Semestre') AS `Periodo`,`pa`.`Estado` AS `Estado_Periodo`,`c`.`ID_Carrera` AS `ID_Carrera`,`c`.`Nombre_Carrera` AS `Carrera`,`pe`.`ID_Plan` AS `ID_Plan`,`pe`.`Version` AS `Version_Plan`,`pm`.`Semestre` AS `Semestre`,`m`.`ID_Materia` AS `Codigo`,`m`.`Nombre_Materia` AS `Materia`,`m`.`Creditos` AS `Creditos`,`pm`.`Tipo` AS `Tipo_Materia`,coalesce((select group_concat(`mc`.`Nombre_Materia` order by `mc`.`Nombre_Materia` ASC separator ' | ') from (`materia_correlativa` `cor` join `materia` `mc` on((`mc`.`ID_Materia` = `cor`.`ID_Materia_Correlativa`))) where ((`cor`.`ID_Plan` = `pm`.`ID_Plan`) and (`cor`.`ID_Materia` = `pm`.`ID_Materia`))),'Ninguna') AS `Correlativas`,`o`.`ID_Oferta` AS `ID_Oferta`,`o`.`Seccion` AS `Seccion`,`p`.`Nombre_Completo` AS `Profesor`,`o`.`Cupo` AS `Cupo`,coalesce(`o`.`Estado`,'SIN OFERTA') AS `Estado_Oferta`,(case when (`o`.`ID_Oferta` is null) then 'FALTA CARGAR' when (`o`.`Estado` = 'ABIERTA') then 'OFERTADA' else concat('OFERTADA (',`o`.`Estado`,')') end) AS `Verificacion` from ((((((`plan_estudio` `pe` join `carrera` `c` on((`c`.`ID_Carrera` = `pe`.`ID_Carrera`))) join `plan_materia` `pm` on((`pm`.`ID_Plan` = `pe`.`ID_Plan`))) join `materia` `m` on((`m`.`ID_Materia` = `pm`.`ID_Materia`))) join `periodo_academico` `pa`) left join `oferta_materia` `o` on(((`o`.`ID_Plan` = `pm`.`ID_Plan`) and (`o`.`ID_Materia` = `pm`.`ID_Materia`) and (`o`.`ID_Periodo` = `pa`.`ID_Periodo`)))) left join `profesor` `p` on((`p`.`ID_Profesor` = `o`.`ID_Profesor`))) where (`pe`.`Vigente` = 1) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-10-28 19:07:41
