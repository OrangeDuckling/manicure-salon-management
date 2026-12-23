CREATE DATABASE  IF NOT EXISTS `manicuresalondb` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci */ /*!80016 DEFAULT ENCRYPTION='N' */;
USE `manicuresalondb`;
-- MySQL dump 10.13  Distrib 8.0.46, for Win64 (x86_64)
--
-- Host: localhost    Database: manicuresalondb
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
-- Table structure for table `appointment`
--

DROP TABLE IF EXISTS `appointment`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `appointment` (
  `appointmentID` int NOT NULL AUTO_INCREMENT,
  `appointmentDate` date NOT NULL,
  `appointmentTime` time NOT NULL,
  `status` varchar(20) NOT NULL DEFAULT 'Scheduled',
  `employeeID` int NOT NULL,
  `clientID` int NOT NULL,
  `parkingID` int DEFAULT NULL,
  PRIMARY KEY (`appointmentID`),
  KEY `fk_appointment_technician` (`employeeID`),
  KEY `fk_appointment_client` (`clientID`),
  KEY `fk_appointment_parking` (`parkingID`),
  CONSTRAINT `fk_appointment_client` FOREIGN KEY (`clientID`) REFERENCES `client` (`clientID`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_appointment_parking` FOREIGN KEY (`parkingID`) REFERENCES `parking_space` (`parkingID`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_appointment_technician` FOREIGN KEY (`employeeID`) REFERENCES `nail_technician` (`employeeID`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `chk_appointment_status` CHECK ((`status` in (_utf8mb4'Scheduled',_utf8mb4'Completed',_utf8mb4'Cancelled',_utf8mb4'No-Show')))
) ENGINE=InnoDB AUTO_INCREMENT=20 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `appointment`
--

LOCK TABLES `appointment` WRITE;
/*!40000 ALTER TABLE `appointment` DISABLE KEYS */;
INSERT INTO `appointment` VALUES (1,'2026-12-05','10:00:00','Scheduled',1,1,1),(4,'2026-12-07','09:30:00','Scheduled',1,2,1),(5,'2026-12-07','10:00:00','Scheduled',5,3,2),(6,'2026-12-07','14:00:00','Scheduled',6,4,3),(7,'2026-12-08','09:30:00','Scheduled',1,5,1),(8,'2026-12-08','10:30:00','Scheduled',6,6,2),(9,'2026-12-08','14:00:00','Scheduled',7,7,3),(10,'2026-12-09','10:00:00','Scheduled',5,8,1),(11,'2026-12-09','10:00:00','Scheduled',6,9,2),(12,'2026-12-09','13:30:00','Scheduled',7,1,3),(13,'2026-12-10','10:30:00','Scheduled',1,2,1),(14,'2026-12-10','12:00:00','Scheduled',5,3,2),(15,'2026-12-10','15:00:00','Scheduled',7,4,3),(16,'2026-12-11','10:00:00','Scheduled',1,5,1),(17,'2026-12-11','10:00:00','Scheduled',6,6,2),(18,'2026-12-11','13:00:00','Scheduled',5,7,3),(19,'2026-12-11','14:30:00','Scheduled',7,8,4);
/*!40000 ALTER TABLE `appointment` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50003 TRIGGER `trg_appointment_no_double_booking_insert` BEFORE INSERT ON `appointment` FOR EACH ROW BEGIN
    IF NEW.status <> 'Cancelled'
       AND EXISTS (
           SELECT 1
           FROM appointment A
           WHERE A.employeeID = NEW.employeeID
             AND A.appointmentDate = NEW.appointmentDate
             AND A.appointmentTime = NEW.appointmentTime
             AND A.status <> 'Cancelled'
       )
    THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
            'Technician already has an appointment at this time';
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50003 TRIGGER `trg_parking_no_conflict_insert` BEFORE INSERT ON `appointment` FOR EACH ROW BEGIN
    IF NEW.parkingID IS NOT NULL
       AND NEW.status <> 'Cancelled'
       AND EXISTS (
           SELECT 1
           FROM appointment A
           WHERE A.parkingID = NEW.parkingID
             AND A.appointmentDate = NEW.appointmentDate
             AND A.appointmentTime = NEW.appointmentTime
             AND A.status <> 'Cancelled'
       )
    THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
            'Parking space already reserved at this time';
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50003 TRIGGER `trg_appointment_no_double_booking_update` BEFORE UPDATE ON `appointment` FOR EACH ROW BEGIN
    IF NEW.status <> 'Cancelled'
       AND EXISTS (
           SELECT 1
           FROM appointment A
           WHERE A.appointmentID <> OLD.appointmentID
             AND A.employeeID = NEW.employeeID
             AND A.appointmentDate = NEW.appointmentDate
             AND A.appointmentTime = NEW.appointmentTime
             AND A.status <> 'Cancelled'
       )
    THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
            'Technician already has an appointment at this time';
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50003 TRIGGER `trg_parking_no_conflict_update` BEFORE UPDATE ON `appointment` FOR EACH ROW BEGIN
    IF NEW.parkingID IS NOT NULL
       AND NEW.status <> 'Cancelled'
       AND EXISTS (
           SELECT 1
           FROM appointment A
           WHERE A.appointmentID <> OLD.appointmentID
             AND A.parkingID = NEW.parkingID
             AND A.appointmentDate = NEW.appointmentDate
             AND A.appointmentTime = NEW.appointmentTime
             AND A.status <> 'Cancelled'
       )
    THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
            'Parking space already reserved at this time';
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `client`
--

DROP TABLE IF EXISTS `client`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `client` (
  `clientID` int NOT NULL AUTO_INCREMENT,
  `firstName` varchar(50) NOT NULL,
  `lastName` varchar(50) NOT NULL,
  `phoneNumber` varchar(20) DEFAULT NULL,
  PRIMARY KEY (`clientID`)
) ENGINE=InnoDB AUTO_INCREMENT=10 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `client`
--

LOCK TABLES `client` WRITE;
/*!40000 ALTER TABLE `client` DISABLE KEYS */;
INSERT INTO `client` VALUES (1,'Demo','Client1','00000001'),(2,'Demo','Client2','00000002'),(3,'Demo','Client3','00000003'),(4,'Demo','Client4','00000004'),(5,'Demo','Client5','00000005'),(6,'Demo','Client6','00000006'),(7,'Demo','Client7','00000007'),(8,'Demo','Client8','00000008'),(9,'Demo','Client9','00000009');
/*!40000 ALTER TABLE `client` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `complaint`
--

DROP TABLE IF EXISTS `complaint`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `complaint` (
  `complaintID` int NOT NULL AUTO_INCREMENT,
  `complaintDate` date NOT NULL,
  `description` text NOT NULL,
  `status` varchar(20) NOT NULL DEFAULT 'Pending',
  `resolutionDate` date DEFAULT NULL,
  `resolutionNotes` text,
  `managerTermID` int DEFAULT NULL,
  `assignedAt` datetime DEFAULT NULL,
  `appointmentID` int NOT NULL,
  PRIMARY KEY (`complaintID`),
  KEY `fk_complaint_manager_term` (`managerTermID`),
  KEY `fk_complaint_appointment` (`appointmentID`),
  CONSTRAINT `fk_complaint_appointment` FOREIGN KEY (`appointmentID`) REFERENCES `appointment` (`appointmentID`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_complaint_manager_term` FOREIGN KEY (`managerTermID`) REFERENCES `manager_term` (`managerTermID`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `chk_complaint_status` CHECK ((`status` in (_utf8mb4'Pending',_utf8mb4'In Progress',_utf8mb4'Resolved'))),
  CONSTRAINT `chk_resolution_date` CHECK (((`resolutionDate` is null) or (`resolutionDate` >= `complaintDate`)))
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `complaint`
--

LOCK TABLES `complaint` WRITE;
/*!40000 ALTER TABLE `complaint` DISABLE KEYS */;
INSERT INTO `complaint` VALUES (1,'2026-12-05','Customer reported that the gel polish chipped.','In Progress',NULL,NULL,1,'2026-12-05 12:00:00',1),(2,'2026-12-05','Client requested a correction to the booked services.','Resolved','2026-12-05','Service selection was reviewed and confirmed.',1,'2026-12-05 10:30:00',4),(3,'2026-12-05','Client reported confusion about the parking reservation.','In Progress',NULL,NULL,1,'2026-12-05 11:00:00',7),(4,'2026-12-05','Client did not receive the appointment confirmation.','Pending',NULL,NULL,NULL,NULL,10),(5,'2026-12-05','Client requested clarification about service pricing.','In Progress',NULL,NULL,1,'2026-12-05 11:15:00',16);
/*!40000 ALTER TABLE `complaint` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `contains`
--

DROP TABLE IF EXISTS `contains`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `contains` (
  `purchaseOrderID` int NOT NULL,
  `productID` int NOT NULL,
  `quantityOrdered` int NOT NULL,
  `unitPurchasePrice` decimal(10,2) NOT NULL,
  PRIMARY KEY (`purchaseOrderID`,`productID`),
  KEY `fk_contains_product` (`productID`),
  CONSTRAINT `fk_contains_order` FOREIGN KEY (`purchaseOrderID`) REFERENCES `purchase_order` (`purchaseOrderID`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_contains_product` FOREIGN KEY (`productID`) REFERENCES `product` (`productID`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `chk_order_quantity` CHECK ((`quantityOrdered` > 0)),
  CONSTRAINT `chk_purchase_price` CHECK ((`unitPurchasePrice` >= 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `contains`
--

LOCK TABLES `contains` WRITE;
/*!40000 ALTER TABLE `contains` DISABLE KEYS */;
INSERT INTO `contains` VALUES (1,1,20,4.00),(1,2,10,9.50),(1,3,15,3.00),(2,4,30,1.50),(2,5,20,4.00),(3,1,25,6.00),(3,2,15,8.00);
/*!40000 ALTER TABLE `contains` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50003 TRIGGER `trg_contains_protect_insert` BEFORE INSERT ON `contains` FOR EACH ROW BEGIN
    IF EXISTS (
        SELECT 1
        FROM purchase_order
        WHERE purchaseOrderID = NEW.purchaseOrderID
          AND status = 'Delivered'
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
            'Cannot add products to a delivered order';
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50003 TRIGGER `trg_contains_protect_update` BEFORE UPDATE ON `contains` FOR EACH ROW BEGIN
    IF EXISTS (
        SELECT 1
        FROM purchase_order
        WHERE purchaseOrderID IN (
            OLD.purchaseOrderID,
            NEW.purchaseOrderID
        )
          AND status = 'Delivered'
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
            'Cannot modify a delivered order';
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50003 TRIGGER `trg_contains_protect_delete` BEFORE DELETE ON `contains` FOR EACH ROW BEGIN
    IF EXISTS (
        SELECT 1
        FROM purchase_order
        WHERE purchaseOrderID = OLD.purchaseOrderID
          AND status = 'Delivered'
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
            'Cannot remove products from a delivered order';
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `employee`
--

DROP TABLE IF EXISTS `employee`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `employee` (
  `employeeID` int NOT NULL AUTO_INCREMENT,
  `firstName` varchar(50) NOT NULL,
  `lastName` varchar(50) NOT NULL,
  `phoneNumber` varchar(20) DEFAULT NULL,
  `email` varchar(100) DEFAULT NULL,
  `hireDate` date NOT NULL,
  `jobTitle` varchar(50) DEFAULT NULL,
  `salary` decimal(10,2) DEFAULT NULL,
  `teamID` int DEFAULT NULL,
  PRIMARY KEY (`employeeID`),
  KEY `fk_employee_team` (`teamID`),
  CONSTRAINT `fk_employee_team` FOREIGN KEY (`teamID`) REFERENCES `social_media_team` (`teamID`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `chk_employee_salary` CHECK ((`salary` >= 0))
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `employee`
--

LOCK TABLES `employee` WRITE;
/*!40000 ALTER TABLE `employee` DISABLE KEYS */;
INSERT INTO `employee` VALUES (1,'Demo','Employee1','00000010','demo1@example.invalid','2025-01-10','Nail Technician',850.00,NULL),(2,'Demo','Employee2',NULL,NULL,'2024-01-15','Salon Manager',1200.00,NULL),(3,'Demo','Employee3',NULL,NULL,'2024-06-01','Logistics Manager',1000.00,NULL),(5,'Demo','Employee5','00000011','demo2@example.invalid','2025-03-10','Nail Technician',850.00,NULL),(6,'Demo','Employee6','00000012','demo3@example.invalid','2025-06-15','Nail Technician',900.00,1),(7,'Demo','Employee7','00000013','demo4@example.invalid','2026-01-12','Nail Technician',800.00,NULL);
/*!40000 ALTER TABLE `employee` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `includes`
--

DROP TABLE IF EXISTS `includes`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `includes` (
  `appointmentID` int NOT NULL,
  `serviceID` int NOT NULL,
  PRIMARY KEY (`appointmentID`,`serviceID`),
  KEY `fk_includes_service` (`serviceID`),
  CONSTRAINT `fk_includes_appointment` FOREIGN KEY (`appointmentID`) REFERENCES `appointment` (`appointmentID`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_includes_service` FOREIGN KEY (`serviceID`) REFERENCES `service` (`serviceID`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `includes`
--

LOCK TABLES `includes` WRITE;
/*!40000 ALTER TABLE `includes` DISABLE KEYS */;
INSERT INTO `includes` VALUES (1,1),(4,1),(8,1),(10,1),(15,1),(16,1),(6,2),(9,2),(12,2),(14,2),(18,2),(1,3),(5,3),(7,3),(11,3),(13,3),(17,3),(19,3),(4,4),(6,4),(7,4),(10,4),(12,4),(15,4),(16,4),(18,4);
/*!40000 ALTER TABLE `includes` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `logistics_manager`
--

DROP TABLE IF EXISTS `logistics_manager`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `logistics_manager` (
  `employeeID` int NOT NULL,
  PRIMARY KEY (`employeeID`),
  CONSTRAINT `fk_logistics_manager_employee` FOREIGN KEY (`employeeID`) REFERENCES `employee` (`employeeID`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `logistics_manager`
--

LOCK TABLES `logistics_manager` WRITE;
/*!40000 ALTER TABLE `logistics_manager` DISABLE KEYS */;
INSERT INTO `logistics_manager` VALUES (3);
/*!40000 ALTER TABLE `logistics_manager` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `logistics_term`
--

DROP TABLE IF EXISTS `logistics_term`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `logistics_term` (
  `logisticsTermID` int NOT NULL AUTO_INCREMENT,
  `startDate` date NOT NULL,
  `endDate` date DEFAULT NULL,
  `employeeID` int NOT NULL,
  PRIMARY KEY (`logisticsTermID`),
  KEY `fk_logistics_term_employee` (`employeeID`),
  CONSTRAINT `fk_logistics_term_employee` FOREIGN KEY (`employeeID`) REFERENCES `logistics_manager` (`employeeID`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `chk_logistics_dates` CHECK (((`endDate` is null) or (`endDate` > `startDate`)))
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `logistics_term`
--

LOCK TABLES `logistics_term` WRITE;
/*!40000 ALTER TABLE `logistics_term` DISABLE KEYS */;
INSERT INTO `logistics_term` VALUES (1,'2026-01-01',NULL,3);
/*!40000 ALTER TABLE `logistics_term` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50003 TRIGGER `trg_logistics_no_overlap_insert` BEFORE INSERT ON `logistics_term` FOR EACH ROW BEGIN
    IF EXISTS (
        SELECT 1
        FROM logistics_term L
        WHERE NEW.startDate <
              COALESCE(L.endDate, '9999-12-31')
          AND L.startDate <
              COALESCE(NEW.endDate, '9999-12-31')
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
            'Another logistics manager is active during this period';
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50003 TRIGGER `trg_logistics_no_overlap_update` BEFORE UPDATE ON `logistics_term` FOR EACH ROW BEGIN
    IF EXISTS (
        SELECT 1
        FROM logistics_term L
        WHERE L.logisticsTermID <> OLD.logisticsTermID
          AND NEW.startDate <
              COALESCE(L.endDate, '9999-12-31')
          AND L.startDate <
              COALESCE(NEW.endDate, '9999-12-31')
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
            'Updated logistics term overlaps another term';
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `manager_term`
--

DROP TABLE IF EXISTS `manager_term`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `manager_term` (
  `managerTermID` int NOT NULL AUTO_INCREMENT,
  `startDate` date NOT NULL,
  `endDate` date DEFAULT NULL,
  `employeeID` int NOT NULL,
  PRIMARY KEY (`managerTermID`),
  KEY `fk_manager_term_employee` (`employeeID`),
  CONSTRAINT `fk_manager_term_employee` FOREIGN KEY (`employeeID`) REFERENCES `salon_manager` (`employeeID`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `chk_manager_dates` CHECK (((`endDate` is null) or (`endDate` > `startDate`)))
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `manager_term`
--

LOCK TABLES `manager_term` WRITE;
/*!40000 ALTER TABLE `manager_term` DISABLE KEYS */;
INSERT INTO `manager_term` VALUES (1,'2026-01-01',NULL,2);
/*!40000 ALTER TABLE `manager_term` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50003 TRIGGER `trg_manager_no_overlap_insert` BEFORE INSERT ON `manager_term` FOR EACH ROW BEGIN
    IF EXISTS (
        SELECT 1
        FROM manager_term M
        WHERE NEW.startDate <
              COALESCE(M.endDate, '9999-12-31')
          AND M.startDate <
              COALESCE(NEW.endDate, '9999-12-31')
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
            'Another salon manager is active during this period';
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50003 TRIGGER `trg_manager_no_overlap_update` BEFORE UPDATE ON `manager_term` FOR EACH ROW BEGIN
    IF EXISTS (
        SELECT 1
        FROM manager_term M
        WHERE M.managerTermID <> OLD.managerTermID
          AND NEW.startDate <
              COALESCE(M.endDate, '9999-12-31')
          AND M.startDate <
              COALESCE(NEW.endDate, '9999-12-31')
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
            'Updated manager term overlaps another term';
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50003 TRIGGER `trg_manager_term_protect_supervision` BEFORE UPDATE ON `manager_term` FOR EACH ROW BEGIN
    IF EXISTS (
        SELECT 1
        FROM supervises S
        WHERE S.managerTermID = OLD.managerTermID
          AND (
              S.supervisionStart < NEW.startDate
              OR
              (
                  NEW.endDate IS NOT NULL
                  AND (
                      S.supervisionEnd IS NULL
                      OR S.supervisionEnd > NEW.endDate
                  )
              )
          )
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
            'Manager term change would invalidate supervision';
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `nail_technician`
--

DROP TABLE IF EXISTS `nail_technician`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `nail_technician` (
  `employeeID` int NOT NULL,
  PRIMARY KEY (`employeeID`),
  CONSTRAINT `fk_technician_employee` FOREIGN KEY (`employeeID`) REFERENCES `employee` (`employeeID`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `nail_technician`
--

LOCK TABLES `nail_technician` WRITE;
/*!40000 ALTER TABLE `nail_technician` DISABLE KEYS */;
INSERT INTO `nail_technician` VALUES (1),(5),(6),(7);
/*!40000 ALTER TABLE `nail_technician` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `parking_space`
--

DROP TABLE IF EXISTS `parking_space`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `parking_space` (
  `parkingID` int NOT NULL AUTO_INCREMENT,
  `spaceNumber` int NOT NULL,
  `location` varchar(100) DEFAULT NULL,
  `isActive` tinyint(1) NOT NULL DEFAULT '1',
  PRIMARY KEY (`parkingID`),
  UNIQUE KEY `spaceNumber` (`spaceNumber`),
  CONSTRAINT `chk_parking_number` CHECK ((`spaceNumber` > 0))
) ENGINE=InnoDB AUTO_INCREMENT=12 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `parking_space`
--

LOCK TABLES `parking_space` WRITE;
/*!40000 ALTER TABLE `parking_space` DISABLE KEYS */;
INSERT INTO `parking_space` VALUES (1,1,'Front Parking',1),(2,2,'Front Parking',1),(3,3,'Front Parking',1),(4,4,'Side Parking',1),(5,5,'Side Parking',1);
/*!40000 ALTER TABLE `parking_space` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `product`
--

DROP TABLE IF EXISTS `product`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `product` (
  `productID` int NOT NULL AUTO_INCREMENT,
  `productName` varchar(100) NOT NULL,
  `quantityInStock` int NOT NULL DEFAULT '0',
  `unitPrice` decimal(10,2) NOT NULL,
  PRIMARY KEY (`productID`),
  CONSTRAINT `chk_product_price` CHECK ((`unitPrice` >= 0)),
  CONSTRAINT `chk_product_stock` CHECK ((`quantityInStock` >= 0))
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `product`
--

LOCK TABLES `product` WRITE;
/*!40000 ALTER TABLE `product` DISABLE KEYS */;
INSERT INTO `product` VALUES (1,'Red Nail Polish',50,5.00),(2,'Gel Base Coat',25,12.50),(3,'Acetone 500ml',35,4.00),(4,'Nail File',50,2.00),(5,'Cuticle Oil',25,7.50);
/*!40000 ALTER TABLE `product` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `purchase_order`
--

DROP TABLE IF EXISTS `purchase_order`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `purchase_order` (
  `purchaseOrderID` int NOT NULL AUTO_INCREMENT,
  `orderDate` date NOT NULL,
  `expectedDeliveryDate` date DEFAULT NULL,
  `status` varchar(20) NOT NULL DEFAULT 'Pending',
  `logisticsTermID` int NOT NULL,
  `supplierID` int NOT NULL,
  PRIMARY KEY (`purchaseOrderID`),
  KEY `fk_order_logistics_term` (`logisticsTermID`),
  KEY `fk_order_supplier` (`supplierID`),
  CONSTRAINT `fk_order_logistics_term` FOREIGN KEY (`logisticsTermID`) REFERENCES `logistics_term` (`logisticsTermID`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_order_supplier` FOREIGN KEY (`supplierID`) REFERENCES `supplier` (`supplierID`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `chk_delivery_date` CHECK (((`expectedDeliveryDate` is null) or (`expectedDeliveryDate` >= `orderDate`))),
  CONSTRAINT `chk_purchase_order_status` CHECK ((`status` in (_utf8mb4'Pending',_utf8mb4'Shipped',_utf8mb4'Delivered',_utf8mb4'Cancelled')))
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `purchase_order`
--

LOCK TABLES `purchase_order` WRITE;
/*!40000 ALTER TABLE `purchase_order` DISABLE KEYS */;
INSERT INTO `purchase_order` VALUES (1,'2026-12-05','2026-12-10','Delivered',1,1),(2,'2026-12-05','2026-12-12','Pending',1,2),(3,'2026-12-04','2026-12-09','Shipped',1,3);
/*!40000 ALTER TABLE `purchase_order` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50003 TRIGGER `trg_order_no_delivered_insert` BEFORE INSERT ON `purchase_order` FOR EACH ROW BEGIN
    IF NEW.status = 'Delivered' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
            'Cannot create an already delivered order';
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50003 TRIGGER `trg_order_validate_delivery` BEFORE UPDATE ON `purchase_order` FOR EACH ROW BEGIN
    IF OLD.status = 'Delivered'
       AND NEW.status <> 'Delivered'
    THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
            'Delivered orders cannot change status';
    END IF;

    IF OLD.status <> 'Delivered'
       AND NEW.status = 'Delivered'
       AND NOT EXISTS (
           SELECT 1
           FROM contains C
           WHERE C.purchaseOrderID = OLD.purchaseOrderID
       )
    THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
            'Cannot deliver an empty purchase order';
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50003 TRIGGER `trg_order_receive_stock` AFTER UPDATE ON `purchase_order` FOR EACH ROW BEGIN
    IF OLD.status <> 'Delivered'
       AND NEW.status = 'Delivered'
    THEN
        UPDATE product P
        JOIN contains C
          ON P.productID = C.productID
        SET P.quantityInStock =
            P.quantityInStock + C.quantityOrdered
        WHERE C.purchaseOrderID =
              NEW.purchaseOrderID;
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50003 TRIGGER `trg_order_no_delivered_delete` BEFORE DELETE ON `purchase_order` FOR EACH ROW BEGIN
    IF OLD.status = 'Delivered' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
            'Cannot delete a delivered order';
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `salon_manager`
--

DROP TABLE IF EXISTS `salon_manager`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `salon_manager` (
  `employeeID` int NOT NULL,
  PRIMARY KEY (`employeeID`),
  CONSTRAINT `fk_manager_employee` FOREIGN KEY (`employeeID`) REFERENCES `employee` (`employeeID`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `salon_manager`
--

LOCK TABLES `salon_manager` WRITE;
/*!40000 ALTER TABLE `salon_manager` DISABLE KEYS */;
INSERT INTO `salon_manager` VALUES (2);
/*!40000 ALTER TABLE `salon_manager` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `service`
--

DROP TABLE IF EXISTS `service`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `service` (
  `serviceID` int NOT NULL AUTO_INCREMENT,
  `serviceName` varchar(100) NOT NULL,
  `price` decimal(10,2) NOT NULL,
  `duration` int NOT NULL,
  PRIMARY KEY (`serviceID`),
  CONSTRAINT `chk_service_duration` CHECK ((`duration` > 0)),
  CONSTRAINT `chk_service_price` CHECK ((`price` >= 0))
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `service`
--

LOCK TABLES `service` WRITE;
/*!40000 ALTER TABLE `service` DISABLE KEYS */;
INSERT INTO `service` VALUES (1,'Classic Manicure',15.00,30),(2,'Classic Pedicure',20.00,45),(3,'Gel Manicure',25.00,60),(4,'Nail Art',10.00,20);
/*!40000 ALTER TABLE `service` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `shift`
--

DROP TABLE IF EXISTS `shift`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `shift` (
  `shiftID` int NOT NULL AUTO_INCREMENT,
  `shiftDate` date NOT NULL,
  `startTime` time NOT NULL,
  `endTime` time NOT NULL,
  `scheduledAt` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `managerTermID` int NOT NULL,
  PRIMARY KEY (`shiftID`),
  KEY `fk_shift_manager_term` (`managerTermID`),
  CONSTRAINT `fk_shift_manager_term` FOREIGN KEY (`managerTermID`) REFERENCES `manager_term` (`managerTermID`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `chk_shift_time` CHECK ((`endTime` > `startTime`))
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `shift`
--

LOCK TABLES `shift` WRITE;
/*!40000 ALTER TABLE `shift` DISABLE KEYS */;
INSERT INTO `shift` VALUES (1,'2026-12-05','09:00:00','17:00:00','2026-12-02 09:35:16',1),(2,'2026-12-07','09:00:00','17:00:00','2026-12-05 13:01:58',1),(3,'2026-12-08','09:00:00','17:00:00','2026-12-05 13:01:58',1),(4,'2026-12-09','09:00:00','17:00:00','2026-12-05 13:01:58',1),(5,'2026-12-10','10:00:00','18:00:00','2026-12-05 13:01:58',1),(6,'2026-12-11','10:00:00','18:00:00','2026-12-05 13:01:58',1);
/*!40000 ALTER TABLE `shift` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `social_media_team`
--

DROP TABLE IF EXISTS `social_media_team`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `social_media_team` (
  `teamID` int NOT NULL AUTO_INCREMENT,
  `teamName` varchar(100) NOT NULL,
  `monthlyBudget` decimal(10,2) DEFAULT '0.00',
  `contactEmail` varchar(100) DEFAULT NULL,
  PRIMARY KEY (`teamID`),
  CONSTRAINT `chk_team_budget` CHECK ((`monthlyBudget` >= 0))
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `social_media_team`
--

LOCK TABLES `social_media_team` WRITE;
/*!40000 ALTER TABLE `social_media_team` DISABLE KEYS */;
INSERT INTO `social_media_team` VALUES (1,'Social Media',500.00,'demo5@example.invalid');
/*!40000 ALTER TABLE `social_media_team` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `supervises`
--

DROP TABLE IF EXISTS `supervises`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `supervises` (
  `managerTermID` int NOT NULL,
  `employeeID` int NOT NULL,
  `supervisionStart` date NOT NULL,
  `supervisionEnd` date DEFAULT NULL,
  PRIMARY KEY (`managerTermID`,`employeeID`),
  KEY `fk_supervises_employee` (`employeeID`),
  CONSTRAINT `fk_supervises_employee` FOREIGN KEY (`employeeID`) REFERENCES `employee` (`employeeID`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_supervises_manager_term` FOREIGN KEY (`managerTermID`) REFERENCES `manager_term` (`managerTermID`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `chk_supervision_dates` CHECK (((`supervisionEnd` is null) or (`supervisionEnd` > `supervisionStart`)))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `supervises`
--

LOCK TABLES `supervises` WRITE;
/*!40000 ALTER TABLE `supervises` DISABLE KEYS */;
INSERT INTO `supervises` VALUES (1,1,'2026-01-01',NULL),(1,3,'2026-01-01',NULL),(1,5,'2026-01-01',NULL),(1,6,'2026-01-01',NULL),(1,7,'2026-01-12',NULL);
/*!40000 ALTER TABLE `supervises` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50003 TRIGGER `trg_supervises_no_self_insert` BEFORE INSERT ON `supervises` FOR EACH ROW BEGIN
    IF EXISTS (
        SELECT 1
        FROM manager_term M
        WHERE M.managerTermID = NEW.managerTermID
          AND M.employeeID = NEW.employeeID
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
            'A manager cannot supervise themselves';
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50003 TRIGGER `trg_supervises_dates_insert` BEFORE INSERT ON `supervises` FOR EACH ROW BEGIN
    IF EXISTS (
        SELECT 1
        FROM manager_term M
        WHERE M.managerTermID = NEW.managerTermID
          AND (
              NEW.supervisionStart < M.startDate
              OR
              (
                  M.endDate IS NOT NULL
                  AND (
                      NEW.supervisionEnd IS NULL
                      OR NEW.supervisionEnd > M.endDate
                  )
              )
          )
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
            'Supervision must be within manager term';
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50003 TRIGGER `trg_supervises_no_self_update` BEFORE UPDATE ON `supervises` FOR EACH ROW BEGIN
    IF EXISTS (
        SELECT 1
        FROM manager_term M
        WHERE M.managerTermID = NEW.managerTermID
          AND M.employeeID = NEW.employeeID
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
            'A manager cannot supervise themselves';
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50003 TRIGGER `trg_supervises_dates_update` BEFORE UPDATE ON `supervises` FOR EACH ROW BEGIN
    IF EXISTS (
        SELECT 1
        FROM manager_term M
        WHERE M.managerTermID = NEW.managerTermID
          AND (
              NEW.supervisionStart < M.startDate
              OR
              (
                  M.endDate IS NOT NULL
                  AND (
                      NEW.supervisionEnd IS NULL
                      OR NEW.supervisionEnd > M.endDate
                  )
              )
          )
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
            'Supervision must be within manager term';
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `supplier`
--

DROP TABLE IF EXISTS `supplier`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `supplier` (
  `supplierID` int NOT NULL AUTO_INCREMENT,
  `companyName` varchar(100) NOT NULL,
  `phoneNumber` varchar(20) DEFAULT NULL,
  `email` varchar(100) DEFAULT NULL,
  `address` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`supplierID`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `supplier`
--

LOCK TABLES `supplier` WRITE;
/*!40000 ALTER TABLE `supplier` DISABLE KEYS */;
INSERT INTO `supplier` VALUES (1,'NailPro Supplies','00000014','demo6@example.invalid','Beirut, Lebanon'),(2,'Beauty Essentials','00000015','demo7@example.invalid','Jounieh, Lebanon'),(3,'GelTech Products','00000016','demo8@example.invalid','Tripoli, Lebanon');
/*!40000 ALTER TABLE `supplier` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `works_shift`
--

DROP TABLE IF EXISTS `works_shift`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `works_shift` (
  `employeeID` int NOT NULL,
  `shiftID` int NOT NULL,
  PRIMARY KEY (`employeeID`,`shiftID`),
  KEY `fk_workshift_shift` (`shiftID`),
  CONSTRAINT `fk_workshift_employee` FOREIGN KEY (`employeeID`) REFERENCES `employee` (`employeeID`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_workshift_shift` FOREIGN KEY (`shiftID`) REFERENCES `shift` (`shiftID`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `works_shift`
--

LOCK TABLES `works_shift` WRITE;
/*!40000 ALTER TABLE `works_shift` DISABLE KEYS */;
INSERT INTO `works_shift` VALUES (1,1),(2,1),(1,2),(2,2),(5,2),(6,2),(1,3),(2,3),(6,3),(7,3),(2,4),(3,4),(5,4),(6,4),(7,4),(1,5),(2,5),(5,5),(7,5),(1,6),(2,6),(3,6),(5,6),(6,6),(7,6);
/*!40000 ALTER TABLE `works_shift` ENABLE KEYS */;
UNLOCK TABLES;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-12-05 13:17:28
