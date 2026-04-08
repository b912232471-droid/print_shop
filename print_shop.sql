-- MySQL dump 10.13  Distrib 5.7.44, for Linux (x86_64)
--
-- Host: localhost    Database: print_shop
-- ------------------------------------------------------
-- Server version	5.7.44-log

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `admin`
--

CREATE DATABASE IF NOT EXISTS print_shop DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
USE print_shop;

DROP TABLE IF EXISTS `admin`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `admin` (
  `id` int(11) NOT NULL AUTO_INCREMENT COMMENT '管理员ID',
  `username` varchar(32) NOT NULL COMMENT '用户名',
  `password` varchar(128) NOT NULL COMMENT '密码（加密存储）',
  `real_name` varchar(32) DEFAULT NULL COMMENT '真实姓名',
  `phone` varchar(20) DEFAULT NULL COMMENT '手机号',
  `email` varchar(64) DEFAULT NULL COMMENT '邮箱',
  `role` varchar(20) NOT NULL DEFAULT 'admin' COMMENT '角色：superadmin/admin/operator',
  `status` tinyint(1) NOT NULL DEFAULT '1' COMMENT '状态：1启用 0禁用',
  `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `last_login_time` datetime DEFAULT NULL COMMENT '最后登录时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_username` (`username`),
  KEY `idx_role` (`role`)
) ENGINE=InnoDB AUTO_INCREMENT=10 DEFAULT CHARSET=utf8mb4 COMMENT='管理员表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `admin`
--

LOCK TABLES `admin` WRITE;
/*!40000 ALTER TABLE `admin` DISABLE KEYS */;
INSERT INTO `admin` VALUES (1,'admin','123456','系统管理员','19997921982',NULL,'admin',1,'2025-10-30 18:34:16','2025-12-20 20:32:26'),(8,'李四','123456','','','','operator',1,'2025-12-20 17:16:27','2025-12-20 17:16:35'),(9,'张三','123456','','','','admin',1,'2025-12-20 17:18:39',NULL);
/*!40000 ALTER TABLE `admin` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `file_info`
--

DROP TABLE IF EXISTS `file_info`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `file_info` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `order_id` int(11) NOT NULL,
  `file_name` varchar(128) NOT NULL,
  `file_url` varchar(256) NOT NULL,
  `upload_time` datetime DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=41 DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `file_info`
--

LOCK TABLES `file_info` WRITE;
/*!40000 ALTER TABLE `file_info` DISABLE KEYS */;
INSERT INTO `file_info` VALUES (1,1,'XSxBcTIfTJQB84ad26e7bdfda6f925d7e3a2aab5ddbc.png','/files/48c45f5c-f70d-468c-95bb-98a97bfd4da3.png','2025-10-13 02:40:59'),(2,1,'tmp_e948d0fca4df414332ac28324e7a09fd836f89b13442d655.pdf','/files/467d806f-e4a2-4b45-8dde-1491e8d3adde.pdf','2025-10-14 00:11:04'),(3,1,'oqxnXwiUbmtA3a271252bcb2ac02c34f797bb4fc4659.png','/files/66f8d62d-3447-40a6-be02-833a2f59ea07.png','2025-10-14 00:17:19'),(4,1,'UiyYd7UQJvzM09bbda47a2b028cf6549abd12ed7ce88.png','/files/efd475d4-409f-40f6-8692-eb37c89a8dac.png','2025-10-14 00:21:35'),(5,16,'rdNmB9NWn7Gu42995eb1736477c14b0487225933a9c3.png','/files/2977815a-eb75-46c4-bbb1-eb2c166d3ccd.png','2025-10-14 00:55:15'),(6,21,'6Y6hVNJd06Bq18f93f7fcd61a576174be56369baaff2.doc','/files/4fb40497-b761-4e19-a4c3-a3ae9ce7618d.doc','2025-10-14 01:02:50'),(7,22,'tmp_b65b6e1e8716c598122bf04db1cd8137086ac928fb5e7292.pdf','/files/ead1dc9f-7f54-4800-b8e2-b7ed8ec5a2b2.pdf','2025-10-14 01:04:43'),(8,36,'854lMtUE1FfY2866bd9a25ab1d71660155ea95ec339d.png','/files/43f7310b-4550-4cd1-aa4f-e1c1edc94a5e.png','2025-10-14 04:05:05'),(9,42,'tmp_dbd490f121d526c5862fd8f179be097b51debaa73045a095.zip','/files/d54610d2-2699-4c5c-b9d5-9433e1dea605.zip','2025-10-14 10:10:06'),(10,60,'tmp_43b82c7022e2eaa172e14e4e67807ec0bfc302830733b8c1.docx','/files/2d5af8cf-f707-4211-821d-ebc206d0a745.docx','2025-10-14 11:00:17'),(11,61,'tmp_6676b27137a08493295063787184f780f06c0b6b076aa810.docx','/files/8fbb850a-32a6-40f6-9467-a5b0080e6308.docx','2025-10-14 11:00:33'),(12,72,'tmp_8450f7813636796ed97e7b55b7484db566e303e55d0b331c.pdf','/files/96cd7ce7-4e28-4149-9799-81c0a1d1e439.pdf','2025-10-14 11:10:52'),(13,74,'tmp_d0511d3d54edc5fe920fe3b4fba9ea91.docx','/files/e987d342-7543-4ce2-840e-ec871835a976.docx','2025-10-14 11:25:53'),(14,76,'tmp_9ad5181163dfb192934fe89b2cdf23f2949fea0ae83d13ce8f3310d8f45602eb.docx','/files/fe284287-9e32-4a5a-bbac-8919017e8b8d.docx','2025-10-14 19:10:15'),(15,78,'tmp_0d3301cf240aace89a0d4e75cf1c1c8cc8aa66b7978abe7ff2f3af6b3e2117be.docx','/files/144423d7-8644-491a-8682-87e2a381f504.docx','2025-10-20 10:15:00'),(16,79,'tmp_0eab8b902e3282c40e6e9906630e9f18ab896265d680a20de357868e9b12a1df.docx','/files/351d4c0e-9c97-4b95-8343-439ee09270c4.docx','2025-10-20 10:19:11'),(17,80,'tmp_c3c9f1b692cba9287a199154ba8ae0cf89698a8969a68d42e635bb26b60a2bf8.docx','/files/7fc8e4a9-ff62-4910-b333-a3c807827ef4.docx','2025-10-20 10:21:40'),(18,81,'nYRDYqdIbBUb1c7cc102122f8f9aecac9ee3fd274ccc.html','/files/a52eaedb-fdf4-4f01-a759-1e511271988d.html','2025-10-21 02:32:37'),(19,82,'tmp_d4ad676a03dc9b9511244d19b36c3a5b0109266394fa413d6df07b3c5e1e5391.docx','/files/3f4f4021-8c6a-4b56-b427-f555e55fa35f.docx','2025-10-23 16:11:59'),(20,83,'tmp_84d447e6775d79360b4e7f23d49326860109ad90964e1949.docx','/files/5599b5f6-8837-4db5-91ff-fa9806eea04f.docx','2025-10-23 17:36:27'),(21,84,'tmp_80c1c154a6c0e9210ef0c76d748d49fe.docx','/files/07d2272f-591d-4096-a52f-55acaec8a77f.docx','2025-10-23 17:38:05'),(22,85,'XMceXc08BZV2cae2427019670f9283c82edfe7302320.png','/files/dacf2c2a-696f-4067-bfe4-dc9656d487ed.png','2025-10-23 22:56:33'),(23,86,'GXOE8X7KpULq0f04a1d81985ada0db254f09b5b50b59.png','/files/dc53cf6f-5b4f-4175-a29b-53795e345f89.png','2025-10-23 22:56:59'),(24,87,'NYysvLiLHmJW8a91cc8fca98884d60c78e205d7f7123.png','/files/b22a62ae-d163-40dc-bd69-9adbb35c3251.png','2025-10-23 23:40:04'),(25,88,'tmp_fc3d11246c4541d7dabaa564a97c554fe75bc60280738022.txt','/files/6881c7bb-f81b-4f79-b931-9ea3da848e4e.txt','2025-11-02 16:39:18'),(26,89,'tmp_3e66856804379b8481ddfe18b5dc71828153558f0b023d8b576f995491b8e143.docx','/files/a57a83d0-f17f-471c-841e-225169bbb397.docx','2025-11-13 15:51:21'),(27,90,'tmp_7c55f3b56f8253ad6bd92674ba5f0f8e845919d7392e8ec1.pptx','/files/9192f69d-99f9-43a9-b5ae-a0bbfe6d507d.pptx','2025-11-13 16:17:40'),(28,91,'tmp_e324db6f4d953a7a3c14f5877d7b5c03b9d927e02440254b.docx','/files/f2ef2bf2-496f-4927-a903-2096fa79dd00.docx','2025-11-13 16:21:35'),(29,92,'tmp_9770c7818cf3627f20643181f6eba17f70fd67bbd0568e79308ae7beb3706b8b.docx','/files/42f6670d-7660-4456-8e02-e77431dbcbc1.docx','2025-12-20 17:20:59'),(30,93,'tmp_670029113858150517d6ee61838ea54ca64cd292ac88b6da.txt','/files/订单93_tmp_670029113858150517d6ee61838ea54ca64cd292ac88b6da_20251220172916.txt','2025-12-20 17:29:16'),(31,94,'tmp_d6561c75d9ce85bde4c4a491271bad66ba2b73855ac6761db46d04d85f6597b1.docx','/files/订单94_tmp_d6561c75d9ce85bde4c4a491271bad66ba2b73855ac6761db46d04d85f6597b1_20251220173410.docx','2025-12-20 17:34:10'),(32,95,'徐诚志_20231070148.docx','/files/订单95_徐诚志_20231070148_20251220173829.docx','2025-12-20 17:38:29'),(33,96,'如何在页面上引入腾讯地图.docx','/files/order_96_20251220175330_e23af80b.docx','2025-12-20 17:53:30'),(34,97,'567.txt','/files/order_97_20251220195903_f1ef87ea.txt','2025-12-20 19:59:03'),(35,98,'567.txt','/files/order_98_20251220200507_a252d4d7.txt','2025-12-20 20:05:07'),(36,99,'实验报告.docx','/files/order_99_20251220203159_ff37e1d9.docx','2025-12-20 20:31:59'),(37,100,'实验报告.docx','/files/order_100_20251220211623_382c781b.docx','2025-12-20 21:16:23'),(38,101,'软件测试实验一.docx','/files/order_101_20251220212806_e6dd69ab.docx','2025-12-20 21:28:06'),(39,102,'实验报告.docx','/files/order_102_20251220213221_7f988bf5.docx','2025-12-20 21:32:21'),(40,103,'软件测试实验一.docx','/files/order_103_20251220213501_be131c89.docx','2025-12-20 21:35:01');
/*!40000 ALTER TABLE `file_info` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `order_info`
--

DROP TABLE IF EXISTS `order_info`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `order_info` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `service_id` int(11) NOT NULL,
  `store_id` int(11) DEFAULT NULL COMMENT '店铺ID',
  `file_id` int(11) DEFAULT NULL,
  `appoint_time` datetime NOT NULL,
  `queue_number` varchar(20) DEFAULT NULL COMMENT '排队号码',
  `total_price` decimal(10,2) NOT NULL,
  `order_status` tinyint(4) NOT NULL DEFAULT '0',
  `create_time` datetime DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
  `fetch_code` varchar(20) DEFAULT NULL COMMENT '取件码',
  PRIMARY KEY (`id`),
  KEY `idx_store_id` (`store_id`)
) ENGINE=InnoDB AUTO_INCREMENT=104 DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `order_info`
--

LOCK TABLES `order_info` WRITE;
/*!40000 ALTER TABLE `order_info` DISABLE KEYS */;
INSERT INTO `order_info` VALUES (23,37,1,5,NULL,'2025-10-15 10:00:00','Q000101',2.00,0,'2025-10-14 09:00:00','2025-10-23 22:50:27',NULL),(24,37,2,5,NULL,'2025-10-15 14:00:00','Q000102',15.00,0,'2025-10-14 09:30:00','2025-10-23 22:50:27',NULL),(25,37,3,5,NULL,'2025-10-14 15:00:00','Q000103',1.50,1,'2025-10-14 10:00:00','2025-10-23 22:50:27',NULL),(26,37,4,5,NULL,'2025-10-14 16:00:00','Q000104',9.00,1,'2025-10-14 10:30:00','2025-10-23 22:50:27',NULL),(27,37,1,5,NULL,'2025-10-14 11:00:00','Q000105',0.60,2,'2025-10-14 08:00:00','2025-10-23 22:50:27','ABC123'),(28,37,5,5,NULL,'2025-10-14 12:00:00','Q000106',4.00,2,'2025-10-14 08:30:00','2025-10-23 22:50:27','DEF456'),(29,37,6,5,NULL,'2025-10-14 13:00:00','Q000107',6.00,2,'2025-10-14 09:00:00','2025-10-23 22:50:27','GHI789'),(30,37,2,5,NULL,'2025-10-13 10:00:00','Q000108',3.00,3,'2025-10-13 08:00:00','2025-10-23 22:50:27','JKL012'),(31,37,7,5,NULL,'2025-10-13 11:00:00','Q000109',10.00,3,'2025-10-13 08:30:00','2025-10-23 22:50:27','MNO345'),(33,37,3,5,NULL,'2025-10-12 10:00:00','Q000111',1.00,3,'2025-10-12 08:00:00','2025-10-23 22:50:27','STU901'),(34,37,8,5,NULL,'2025-10-12 15:00:00','Q000112',5.00,3,'2025-10-12 09:00:00','2025-10-23 22:50:27','VWX234'),(35,37,1,5,NULL,'2025-10-11 10:00:00','Q000113',0.20,4,'2025-10-11 08:00:00','2025-10-23 22:50:27',NULL),(36,37,10,5,NULL,'2025-10-14 12:07:00','Q905800',6.00,0,'2025-10-14 04:05:05','2025-10-23 22:50:27','6SNFAP'),(37,38,2,5,NULL,'2025-10-16 10:00:00','Q000301',7.50,0,'2025-10-14 04:44:32','2025-10-23 22:50:27',NULL),(38,38,5,5,NULL,'2025-10-16 14:00:00','Q000302',6.00,0,'2025-10-14 04:44:32','2025-10-23 22:50:27',NULL),(39,38,1,5,NULL,'2025-10-15 11:00:00','Q000303',0.60,1,'2025-10-14 02:44:32','2025-10-23 22:50:27',NULL),(40,38,3,5,NULL,'2025-10-15 09:00:00','Q000304',1.50,2,'2025-10-13 23:44:32','2025-10-23 22:50:27','LSI123'),(41,38,7,5,NULL,'2025-10-14 10:00:00','Q000305',10.00,3,'2025-10-13 04:44:32','2025-10-23 22:50:27','LSI456'),(42,39,10,5,NULL,'2025-10-14 00:00:00','Q802453',2.00,0,'2025-10-14 10:10:02','2025-10-23 22:50:27','1YYAR4'),(43,40,12,5,NULL,'2025-10-14 00:02:00','Q783055',0.15,0,'2025-10-14 10:59:43','2025-10-23 22:50:27','0KX6KU'),(44,40,12,5,NULL,'2025-10-14 00:02:00','Q785578',0.15,0,'2025-10-14 10:59:45','2025-10-23 22:50:27','TEWEHR'),(45,40,12,5,NULL,'2025-10-14 00:02:00','Q786986',0.15,0,'2025-10-14 10:59:47','2025-10-23 22:50:27','SZI7DB'),(46,40,12,5,NULL,'2025-10-14 00:02:00','Q787107',0.15,0,'2025-10-14 10:59:47','2025-10-23 22:50:27','A59XV3'),(47,40,12,5,NULL,'2025-10-14 00:02:00','Q787829',0.15,0,'2025-10-14 10:59:47','2025-10-23 22:50:27','C2SYWQ'),(48,40,12,5,NULL,'2025-10-14 00:02:00','Q788442',0.15,0,'2025-10-14 10:59:48','2025-10-23 22:50:27','FHXHXV'),(49,40,12,5,NULL,'2025-10-14 00:02:00','Q789059',0.15,0,'2025-10-14 10:59:49','2025-10-23 22:50:27','I2WAMH'),(50,40,12,5,NULL,'2025-10-14 00:02:00','Q789638',0.15,0,'2025-10-14 10:59:49','2025-10-23 22:50:27','0713B9'),(51,40,12,5,NULL,'2025-10-14 00:02:00','Q790197',0.15,0,'2025-10-14 10:59:50','2025-10-23 22:50:27','JBING1'),(52,40,12,5,NULL,'2025-10-14 00:02:00','Q790737',0.15,0,'2025-10-14 10:59:50','2025-10-23 22:50:27','6TC4I3'),(53,40,12,5,NULL,'2025-10-14 00:02:00','Q796836',0.15,0,'2025-10-14 10:59:56','2025-10-23 22:50:27','Y7W1N8'),(54,40,12,5,NULL,'2025-10-14 00:02:00','Q797673',0.15,0,'2025-10-14 10:59:57','2025-10-23 22:50:27','CG203P'),(55,40,12,5,NULL,'2025-10-14 11:10:00','Q800980',0.15,0,'2025-10-14 11:00:01','2025-10-23 22:50:27','DSTFUF'),(56,40,12,5,NULL,'2025-10-14 11:10:00','Q802646',0.15,0,'2025-10-14 11:00:02','2025-10-23 22:50:27','HYDMBD'),(57,40,12,5,NULL,'2025-10-14 11:10:00','Q803361',0.15,0,'2025-10-14 11:00:03','2025-10-23 22:50:27','COA7VL'),(58,40,12,5,NULL,'2025-10-22 11:10:00','Q806112',0.15,0,'2025-10-14 11:00:06','2025-10-23 22:50:27','62NJKR'),(59,40,12,5,NULL,'2025-10-22 11:10:00','Q806988',0.15,0,'2025-10-14 11:00:07','2025-10-23 22:50:27','8819XL'),(60,37,2,5,NULL,'2025-10-14 03:03:00','Q815519',0.20,0,'2025-10-14 11:00:16','2025-10-23 22:50:27','7H1DLY'),(61,37,3,5,NULL,'2025-10-14 10:00:00','Q832282',1.50,2,'2025-10-14 11:00:33','2025-10-23 22:50:27','770VJB'),(62,40,4,5,NULL,'2025-10-16 00:03:00','Q855297',0.50,0,'2025-10-14 11:00:55','2025-10-23 22:50:27','XAAU3U'),(63,40,4,5,NULL,'2025-10-16 00:03:00','Q858358',0.50,0,'2025-10-14 11:00:58','2025-10-23 22:50:27','Z8A0RR'),(64,40,4,5,NULL,'2025-10-16 00:03:00','Q860836',0.50,0,'2025-10-14 11:01:00','2025-10-23 22:50:27','9FV6RS'),(65,40,2,5,NULL,'2025-10-14 00:03:00','Q903838',0.20,0,'2025-10-14 11:01:46','2025-10-23 22:50:27','DBIFB3'),(66,40,2,5,NULL,'2025-10-14 11:00:00','Q266339',0.20,0,'2025-10-14 11:07:46','2025-10-23 22:50:27','S62OTH'),(67,40,2,5,NULL,'2025-10-14 11:00:00','Q269113',0.20,0,'2025-10-14 11:07:49','2025-10-23 22:50:27','JI0MLL'),(68,40,2,5,NULL,'2025-10-14 11:00:00','Q269845',0.20,0,'2025-10-14 11:07:49','2025-10-23 22:50:27','KMY3SB'),(69,40,2,5,NULL,'2025-10-14 11:00:00','Q270497',0.20,4,'2025-10-14 11:07:50','2025-10-23 22:50:27',''),(70,40,2,5,NULL,'2025-10-14 11:00:00','Q271104',0.20,4,'2025-10-14 11:07:51','2025-10-23 22:50:27',''),(71,40,2,5,NULL,'2025-10-16 11:00:00','Q409656',0.20,2,'2025-10-14 11:10:09','2025-10-23 22:50:27','CQ7XEG'),(72,37,2,5,NULL,'2025-10-14 02:00:00','Q447149',0.20,4,'2025-10-14 11:10:48','2025-10-23 22:50:27','N1AJM4'),(73,40,2,5,NULL,'2025-12-14 10:10:00','Q347973',0.20,0,'2025-10-14 11:25:48','2025-10-23 22:50:27','Q61DFN'),(74,41,2,5,NULL,'2025-10-14 11:25:00','Q351303',0.40,3,'2025-10-14 11:25:51','2025-10-23 22:50:27','HI5O7L'),(75,40,2,5,NULL,'2025-12-14 10:10:00','Q351945',0.20,0,'2025-10-14 11:25:52','2025-10-23 22:50:27','8R0500'),(76,42,2,5,NULL,'2025-10-14 00:00:00','Q214720',0.20,2,'2025-10-14 19:10:15','2025-10-23 22:50:27','Y858D7'),(77,40,2,5,NULL,'2025-10-14 09:09:00','Q624092',0.20,0,'2025-10-14 20:07:04','2025-10-23 22:50:27','6ZZCJJ'),(79,40,2,5,NULL,'2025-10-20 00:09:00','Q20251020002',0.20,1,'2025-10-20 10:19:10','2025-10-23 22:50:27','463663'),(82,45,11,5,NULL,'2025-11-23 23:00:00','Q20251023001',40.00,4,'2025-10-23 16:11:58','2025-10-23 22:50:27','321652'),(83,47,2,5,NULL,'2025-10-23 00:00:00','Q20251023002',2.40,4,'2025-10-23 17:36:27','2025-10-23 22:50:27',''),(84,48,2,5,NULL,'2025-10-23 17:37:00','Q20251023003',0.20,3,'2025-10-23 17:38:04','2025-10-23 22:50:27','392116'),(85,37,8,5,NULL,'2025-10-23 00:00:00','Q20251023004',10.00,0,'2025-10-23 22:56:33','2025-10-23 23:36:01','173644'),(86,37,6,5,NULL,'2025-10-23 00:00:00','Q20251023005',2.00,0,'2025-10-23 22:56:59','2025-10-23 23:36:01','975121'),(87,37,2,13,NULL,'2025-10-23 00:00:00','Q20251023006',0.20,0,'2025-10-23 23:40:04',NULL,'462390'),(88,37,2,NULL,NULL,'2025-11-02 00:00:00','Q20251102001',0.20,0,'2025-11-02 16:39:17',NULL,'874253'),(89,50,3,NULL,NULL,'2025-11-13 00:00:00','Q20251113001',1.50,0,'2025-11-13 15:51:20',NULL,'911648'),(90,52,2,NULL,NULL,'2025-11-13 00:00:00','Q20251113002',0.20,0,'2025-11-13 16:17:40',NULL,'389180'),(91,54,4,NULL,NULL,'2025-11-15 11:04:00','Q20251113003',0.50,0,'2025-11-13 16:21:35',NULL,'624492'),(96,37,2,13,NULL,'2025-12-20 00:00:00','Q20251220004',0.20,0,'2025-12-20 17:53:29',NULL,'212564'),(97,37,3,13,NULL,'2025-12-20 00:00:00','Q20251220002',1.50,0,'2025-12-20 19:59:03',NULL,'613367'),(100,37,2,13,NULL,'2025-12-21 12:00:00','Q20251220003',0.60,0,'2025-12-20 21:16:22',NULL,'279349'),(102,37,2,13,NULL,'2025-12-20 00:10:00','Q20251220004',0.20,1,'2025-12-20 21:32:19',NULL,'332613'),(103,37,8,13,NULL,'2025-12-21 12:00:00','Q20251220005',30.00,3,'2025-12-20 21:35:01',NULL,'175434');
/*!40000 ALTER TABLE `order_info` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `service_item`
--

DROP TABLE IF EXISTS `service_item`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `service_item` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(32) NOT NULL,
  `category` varchar(32) DEFAULT NULL COMMENT '服务分类（文档/照片/证件照/复印）',
  `price` decimal(10,2) NOT NULL,
  `description` varchar(200) DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=20 DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `service_item`
--

LOCK TABLES `service_item` WRITE;
/*!40000 ALTER TABLE `service_item` DISABLE KEYS */;
INSERT INTO `service_item` VALUES (2,'A4黑白打印','文档',0.20,'标准A4纸张黑白打印，清晰耐用'),(3,'A4彩色打印','文档',1.50,'A4彩色打印，色彩鲜艳'),(4,'A3黑白打印','文档',0.50,'A3大幅面黑白打印'),(5,'A3彩色打印','文档',3.00,'A3大幅面彩色打印'),(6,'照片打印6寸','照片',2.00,'6寸照片打印，高清画质'),(7,'照片打印7寸','照片',3.00,'7寸照片打印，适合相框'),(8,'证件照打印','证件照',10.00,'一寸/二寸证件照，含排版'),(9,'文件装订','文档',5.00,'文件装订服务，含封面'),(10,'过塑服务','复印',2.00,'A4文件过塑保护'),(11,'扫描服务','文档',1.00,'文件扫描成电子版'),(12,'复印服务','复印',0.15,'A4黑白复印'),(13,'打印+装订套餐','文档',15.00,'50页内打印+装订优惠套餐');
/*!40000 ALTER TABLE `service_item` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `store`
--

DROP TABLE IF EXISTS `store`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `store` (
  `id` int(11) NOT NULL AUTO_INCREMENT COMMENT '店铺主键ID',
  `name` varchar(100) NOT NULL COMMENT '店铺名称',
  `short_name` varchar(50) NOT NULL COMMENT '店铺简称（用于地图标注）',
  `device_code` varchar(20) DEFAULT NULL COMMENT '设备号',
  `address` varchar(200) NOT NULL COMMENT '详细地址',
  `image_url` varchar(256) DEFAULT NULL COMMENT '店铺图片URL',
  `latitude` decimal(10,7) NOT NULL COMMENT '纬度',
  `longitude` decimal(10,7) NOT NULL COMMENT '经度',
  `phone` varchar(20) DEFAULT NULL COMMENT '联系电话',
  `hours` varchar(50) DEFAULT '09:00-21:00' COMMENT '营业时间',
  `services` varchar(200) DEFAULT NULL COMMENT '提供的服务（逗号分隔）',
  `status` tinyint(1) NOT NULL DEFAULT '1' COMMENT '店铺状态：1营业中 0已关闭',
  `sort_order` int(11) DEFAULT '0' COMMENT '排序权重，数值越大越靠前',
  `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`),
  KEY `idx_status` (`status`),
  KEY `idx_sort_order` (`sort_order`)
) ENGINE=InnoDB AUTO_INCREMENT=16 DEFAULT CHARSET=utf8mb4 COMMENT='店铺网点信息表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `store`
--

LOCK TABLES `store` WRITE;
/*!40000 ALTER TABLE `store` DISABLE KEYS */;
INSERT INTO `store` VALUES (5,'广西大学东门打印中心','广西大学东门店','513001','广西南宁市西乡塘区大学东路100号广西大学东门商业街','/api/files/stores/store_1760987882784.webp',22.8511570,108.2979920,'400-778-1811','07:00-23:00','文档,照片,证件照,复印,24小时自助',1,100,'2025-10-21 02:07:38','2025-10-21 03:23:52'),(6,'广西大学西门24小时打印店','广西大学西门店','513002','广西南宁市西乡塘区大学西路广西大学西门','/api/files/stores/store_1760987896695.jpg',22.8421820,108.2843630,'400-778-1811','24小时营业','文档,照片,证件照,复印,24小时自助',1,98,'2025-10-21 02:07:38','2025-10-21 03:33:48'),(7,'广西民族大学打印服务中心','民族大学店','513003','广西南宁市西乡塘区大学东路188号广西民族大学正门','/api/files/stores/store_1760987924208.png',22.8434710,108.2356980,'400-778-1811','07:30-22:30','文档,照片,证件照,复印',1,95,'2025-10-21 02:07:38','2025-10-21 03:33:48'),(8,'南宁师范大学打印店','南宁师大店','513004','广西南宁市青秀区合兴路3号南宁师范大学','/api/files/stores/store_1760987946689.png',22.8410190,108.3200200,'400-778-1811','08:00-22:00','文档,照片,证件照,复印',1,90,'2025-10-21 02:07:38','2025-10-21 03:33:48'),(9,'广西医科大学打印中心','医科大学店','513005','广西南宁市青秀区双拥路22号广西医科大学','/api/files/stores/store_1760987989949.jpg',22.7972500,108.3504600,'400-778-1811','08:00-21:00','文档,照片,证件照,复印',1,88,'2025-10-21 02:07:38','2025-10-21 03:33:48'),(10,'广西中医药大学打印服务站','中医药大学店','513006','广西南宁市青秀区五合大道13号广西中医药大学','/api/files/stores/store_1760987983641.png',22.8037670,108.5062710,'400-778-1811','08:00-20:00','文档,照片,证件照,复印',1,85,'2025-10-21 02:07:38','2025-10-21 03:33:48'),(11,'广西财经学院打印店','财经学院店','513007','广西南宁市西乡塘区明秀西路100号广西财经学院','/api/files/stores/store_1760988004740.jpg',22.8271150,108.1816740,'400-778-1811','08:00-22:00','文档,照片,证件照,复印',1,83,'2025-10-21 02:07:38','2025-10-21 03:33:48'),(12,'广西艺术学院打印工作室','艺术学院店','513008','广西南宁市青秀区教育路7号广西艺术学院','/api/files/stores/store_1760988013459.webp',22.8552810,108.2192310,'400-778-1811','09:00-21:00','文档,照片,证件照,复印',1,80,'2025-10-21 02:07:38','2025-10-21 03:33:48'),(13,'南宁学院打印服务中心','南宁学院店','513012','广西南宁市邕宁区龙亭路8号南宁学院','/api/files/stores/store_1760988044256.jpg',22.7500673,108.4524353,'400-778-1811','08:00-21:00','文档,照片,证件照,复印',1,999,'2025-10-21 03:14:51','2025-10-23 16:14:38');
/*!40000 ALTER TABLE `store` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `user`
--

DROP TABLE IF EXISTS `user`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `user` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `openid` varchar(64) NOT NULL,
  `username` varchar(32) DEFAULT NULL,
  `phone` varchar(20) DEFAULT NULL,
  `avatar_url` varchar(512) DEFAULT NULL COMMENT '用户头像URL',
  `register_time` datetime DEFAULT CURRENT_TIMESTAMP,
  `last_login_time` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_openid` (`openid`)
) ENGINE=InnoDB AUTO_INCREMENT=56 DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `user`
--

LOCK TABLES `user` WRITE;
/*!40000 ALTER TABLE `user` DISABLE KEYS */;
INSERT INTO `user` VALUES (37,'ozR0-1y_uCUzO02wx2UdoFwKTqj0','凹','19997921982','https://xiaozhi233.icu/api/files/avatars/avatar_1766237805635.jpeg','2025-10-13 20:01:13','2025-12-20 13:36:45'),(38,'test_user_lisi_001','李四','13800138000',NULL,'2025-10-14 10:00:00','2025-10-14 10:00:00'),(39,'ozR0-14keswPtQzpzA84Wlemh1Rs','微信用户',NULL,NULL,'2025-10-14 02:09:25','2025-10-14 02:09:25'),(40,'ozR0-1xtKY6i3RTjqIuCUXK3mnQE','66',NULL,NULL,'2025-10-14 02:59:15','2025-10-14 03:07:19'),(41,'ozR0-152-4VVYTAO4X3z9XfVlVAQ','微信用户',NULL,'https://xiaozhi233.icu/api/files/avatars/avatar_1762274693884.jpg','2025-10-14 03:24:19','2025-11-04 16:44:53'),(42,'ozR0-12Gmya_1MVY-pUwm3x-9Am8','微信用户',NULL,'/api/files/avatars/avatar_1760440166125.jpeg','2025-10-14 11:08:25','2025-10-14 11:09:25'),(43,'ozR0-1_CswBfDx35NBdGY9pYGpmo','微信用户',NULL,NULL,'2025-10-15 02:58:32','2025-10-15 02:58:32'),(44,'sim_1760837369086_p51a5vqyy','微信用户',NULL,NULL,'2025-10-19 01:29:29','2025-10-19 01:29:29'),(45,'ozR0-166y2ddzgMf4Y2xW2LkSJpo','微信用户',NULL,'https://xiaozhi233.icu/api/files/avatars/avatar_1761207133488.jpeg','2025-10-23 08:10:50','2025-10-23 08:12:12'),(46,'ozR0-12PMD-f3KT9qKQvDT2InFEA','微信用户',NULL,NULL,'2025-10-23 09:34:30','2025-10-23 09:34:30'),(47,'ozR0-1-4wyRFBkVRHUH_6AwXGqGE','微信用户',NULL,NULL,'2025-10-23 09:35:31','2025-10-23 09:35:31'),(48,'ozR0-18h_8Os_143qJfLj_vluymk','微信用户',NULL,'https://xiaozhi233.icu/api/files/avatars/avatar_1761212227459.jpg','2025-10-23 09:35:36','2025-10-23 09:37:07'),(49,'ozR0-1-3vuHVbgh-3uO04ZImiVLw','微信用户',NULL,NULL,'2025-10-23 10:00:15','2025-10-23 10:00:15'),(50,'ozR0-19fDP1RD8TV1bxswPpJV0B0','微信用户',NULL,NULL,'2025-11-13 07:50:54','2025-11-13 07:50:54'),(51,'ozR0-147JjyKA_cHYrjCnUvPoBoA','微信用户',NULL,NULL,'2025-11-13 07:52:55','2025-11-13 07:52:55'),(52,'ozR0-1yDbQiA09_euFB8fVHVfbR8','微信用户','13212612572',NULL,'2025-11-13 08:16:44','2025-11-13 08:17:10'),(53,'ozR0-1xglRmKMJHZioob9iI4xCzY','微信用户',NULL,NULL,'2025-11-13 08:17:18','2025-11-13 08:17:18'),(54,'ozR0-1wI9wSSSCfpsgEP_F6sag7c','微信用户',NULL,NULL,'2025-11-13 08:20:39','2025-11-13 08:20:39'),(55,'ozR0-175Krje7rG10vo1SruynF9k','微信用户',NULL,NULL,'2025-11-13 08:22:28','2025-11-13 08:22:28');
/*!40000 ALTER TABLE `user` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Dumping events for database 'print_shop'
--

--
-- Dumping routines for database 'print_shop'
--
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2025-12-20 22:26:40
