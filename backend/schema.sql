/*M!999999\- enable the sandbox mode */ 
-- MariaDB dump 10.19-11.8.6-MariaDB, for debian-linux-gnu (aarch64)
--
-- Host: localhost    Database: crm_lab
-- ------------------------------------------------------
-- Server version	11.8.6-MariaDB-ubu2404

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*M!100616 SET @OLD_NOTE_VERBOSITY=@@NOTE_VERBOSITY, NOTE_VERBOSITY=0 */;

--
-- Table structure for table `admin`
--

DROP TABLE IF EXISTS `admin`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `admin` (
  `admin_id` int(11) NOT NULL AUTO_INCREMENT,
  `shop_id` varchar(11) DEFAULT NULL,
  `member_id` varchar(11) DEFAULT NULL,
  `admin_level` varchar(11) DEFAULT NULL,
  `admin_name` varchar(300) DEFAULT NULL COMMENT 'ใส่ชื่อแอดมินเพื่อจำ',
  `admin_datecreatelink` date NOT NULL,
  `announce_new` varchar(1) DEFAULT NULL,
  `admin_pdpa` datetime DEFAULT NULL,
  `admin_rebrand` datetime DEFAULT NULL,
  `admin_authencodenever` varchar(1) DEFAULT NULL,
  `admin_acceptnews` varchar(30) DEFAULT NULL,
  `admin_pdpa660506` varchar(30) DEFAULT NULL,
  `admin_showexpirepopup` date DEFAULT NULL,
  `joined_telegram` tinyint(1) DEFAULT 0,
  `last_notified` datetime DEFAULT NULL,
  PRIMARY KEY (`admin_id`)
) ENGINE=InnoDB AUTO_INCREMENT=11842 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `adminlevel`
--

DROP TABLE IF EXISTS `adminlevel`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `adminlevel` (
  `adminlevel_id` int(11) NOT NULL AUTO_INCREMENT,
  `adminlevel_name` varchar(100) NOT NULL,
  PRIMARY KEY (`adminlevel_id`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `block`
--

DROP TABLE IF EXISTS `block`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `block` (
  `block_uid` varchar(100) NOT NULL,
  `block_name` varchar(500) NOT NULL,
  PRIMARY KEY (`block_uid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `config`
--

DROP TABLE IF EXISTS `config`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `config` (
  `config_id` int(11) NOT NULL AUTO_INCREMENT,
  `config_name` varchar(100) DEFAULT NULL,
  `config_value` text DEFAULT NULL,
  PRIMARY KEY (`config_id`)
) ENGINE=InnoDB AUTO_INCREMENT=1040 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `convert_admin`
--

DROP TABLE IF EXISTS `convert_admin`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `convert_admin` (
  `convert_admin_old` varchar(30) NOT NULL,
  `convert_admin_new` varchar(30) DEFAULT NULL,
  PRIMARY KEY (`convert_admin_old`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `convert_coupon`
--

DROP TABLE IF EXISTS `convert_coupon`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `convert_coupon` (
  `convert_coupon_old` varchar(11) NOT NULL,
  `convert_coupon_new` varchar(11) NOT NULL,
  PRIMARY KEY (`convert_coupon_old`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `convert_couponcode`
--

DROP TABLE IF EXISTS `convert_couponcode`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `convert_couponcode` (
  `convert_couponcode_old` varchar(11) NOT NULL,
  `convert_couponcode_new` varchar(11) NOT NULL,
  PRIMARY KEY (`convert_couponcode_old`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `convert_member`
--

DROP TABLE IF EXISTS `convert_member`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `convert_member` (
  `convert_member_old` varchar(20) NOT NULL,
  `convert_member_new` varchar(20) NOT NULL,
  `convert_member_line_uid` varchar(50) DEFAULT NULL,
  PRIMARY KEY (`convert_member_old`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `convert_membernote`
--

DROP TABLE IF EXISTS `convert_membernote`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `convert_membernote` (
  `convert_membernote_old` varchar(20) NOT NULL,
  `convert_membernote_new` varchar(20) NOT NULL,
  PRIMARY KEY (`convert_membernote_old`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `convert_pointhistory`
--

DROP TABLE IF EXISTS `convert_pointhistory`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `convert_pointhistory` (
  `convert_pointhistory_old` varchar(11) NOT NULL,
  `convert_pointhistory_new` varchar(11) NOT NULL,
  PRIMARY KEY (`convert_pointhistory_old`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `convert_promotion`
--

DROP TABLE IF EXISTS `convert_promotion`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `convert_promotion` (
  `convert_promotion_old` varchar(11) NOT NULL,
  `convert_promotion_new` varchar(11) NOT NULL,
  PRIMARY KEY (`convert_promotion_old`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `convert_promotionspecial`
--

DROP TABLE IF EXISTS `convert_promotionspecial`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `convert_promotionspecial` (
  `convert_promotionspecial_old` varchar(50) NOT NULL,
  `convert_promotionspecial_new` varchar(50) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `convert_promotionspecialrecieve`
--

DROP TABLE IF EXISTS `convert_promotionspecialrecieve`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `convert_promotionspecialrecieve` (
  `convert_promotionspecialrecieve_old` varchar(30) NOT NULL,
  `convert_promotionspecialrecieve_new` varchar(30) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `convert_topupmoney`
--

DROP TABLE IF EXISTS `convert_topupmoney`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `convert_topupmoney` (
  `convert_topupmoney_old` varchar(20) NOT NULL,
  `convert_topupmoney_new` varchar(20) NOT NULL,
  PRIMARY KEY (`convert_topupmoney_old`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `convert_wallet`
--

DROP TABLE IF EXISTS `convert_wallet`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `convert_wallet` (
  `convert_wallet_old` varchar(30) NOT NULL,
  `convert_wallet_new` varchar(30) NOT NULL,
  PRIMARY KEY (`convert_wallet_old`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `coupon`
--

DROP TABLE IF EXISTS `coupon`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `coupon` (
  `coupon_id` int(11) NOT NULL AUTO_INCREMENT,
  `coupon_name` varchar(300) DEFAULT NULL,
  `coupon_type` varchar(100) DEFAULT NULL,
  `coupon_detail` text DEFAULT NULL,
  `coupon_photo` varchar(100) DEFAULT NULL,
  `coupon_point` varchar(11) DEFAULT NULL,
  `coupon_amount_limit` varchar(1) DEFAULT NULL,
  `coupon_amount` varchar(11) DEFAULT NULL,
  `coupon_by_id_limit_amount_limit` varchar(1) DEFAULT NULL,
  `coupon_by_id_limit_amount` varchar(11) DEFAULT NULL,
  `coupon_limit_by_day` varchar(1) DEFAULT NULL,
  `coupon_limit_by_day_amount` varchar(11) DEFAULT NULL,
  `coupon_limit_by_month` varchar(2) DEFAULT NULL,
  `coupon_datefrom` datetime DEFAULT NULL,
  `coupon_dateto` datetime DEFAULT NULL,
  `coupon_active` varchar(1) DEFAULT NULL,
  `coupon_sequence` int(11) DEFAULT NULL,
  `shop_id` varchar(11) DEFAULT NULL,
  `coupon_price` varchar(11) DEFAULT NULL,
  `coupon_redeembuttontext` varchar(200) DEFAULT NULL,
  `coupon_redeembuttontextactive` varchar(1) DEFAULT NULL,
  `coupon_hide` varchar(1) DEFAULT NULL,
  `coupon_show_membergroup_period` varchar(11) DEFAULT NULL,
  `coupon_show_membergroup_period_active` varchar(1) DEFAULT NULL,
  `coupon_hide_from_member` varchar(1) DEFAULT NULL,
  PRIMARY KEY (`coupon_id`)
) ENGINE=InnoDB AUTO_INCREMENT=2116 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `couponcode`
--

DROP TABLE IF EXISTS `couponcode`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `couponcode` (
  `couponcode_id` int(11) NOT NULL AUTO_INCREMENT,
  `coupon_id` varchar(11) DEFAULT NULL,
  `couponcode_code` varchar(300) DEFAULT NULL,
  PRIMARY KEY (`couponcode_id`)
) ENGINE=InnoDB AUTO_INCREMENT=782519 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `couponmembergroup`
--

DROP TABLE IF EXISTS `couponmembergroup`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `couponmembergroup` (
  `couponmembergroup_id` int(11) NOT NULL AUTO_INCREMENT,
  `coupon_id` varchar(11) DEFAULT NULL,
  `membergroup_id` varchar(11) DEFAULT NULL,
  PRIMARY KEY (`couponmembergroup_id`)
) ENGINE=InnoDB AUTO_INCREMENT=3481 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `couponphoto`
--

DROP TABLE IF EXISTS `couponphoto`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `couponphoto` (
  `couponphoto_id` int(11) NOT NULL AUTO_INCREMENT,
  `coupon_id` varchar(11) DEFAULT NULL,
  `couponphoto_name` varchar(100) DEFAULT NULL,
  PRIMARY KEY (`couponphoto_id`)
) ENGINE=InnoDB AUTO_INCREMENT=319 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `couponrecieve`
--

DROP TABLE IF EXISTS `couponrecieve`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `couponrecieve` (
  `couponrecieve_id` int(11) NOT NULL AUTO_INCREMENT,
  `member_id` varchar(11) DEFAULT NULL,
  `coupon_id` varchar(11) DEFAULT NULL,
  `couponcode_id` varchar(11) DEFAULT NULL,
  `couponrecieve_complete` varchar(1) DEFAULT NULL,
  `couponrecieve_datetime` datetime DEFAULT NULL,
  `pointhistory_id` varchar(11) DEFAULT NULL,
  PRIMARY KEY (`couponrecieve_id`),
  KEY `coupon_id` (`coupon_id`),
  KEY `couponcode_id` (`couponcode_id`)
) ENGINE=InnoDB AUTO_INCREMENT=129051 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `identification`
--

DROP TABLE IF EXISTS `identification`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `identification` (
  `identification_id` int(11) NOT NULL AUTO_INCREMENT,
  `member_id` varchar(11) NOT NULL,
  `identification_start` date NOT NULL,
  `identification_end` date NOT NULL,
  `identification_note` mediumtext NOT NULL,
  PRIMARY KEY (`identification_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `log`
--

DROP TABLE IF EXISTS `log`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `log` (
  `log_id` int(11) NOT NULL AUTO_INCREMENT,
  `log_detail` mediumtext DEFAULT NULL,
  `member_id` varchar(11) DEFAULT NULL,
  `line_id` varchar(100) DEFAULT NULL,
  `shop_id` varchar(11) DEFAULT NULL,
  `log_ip` varchar(30) DEFAULT NULL,
  `log_datetime` timestamp NOT NULL DEFAULT current_timestamp(),
  `log_type` varchar(200) DEFAULT NULL,
  `log_url` varchar(300) DEFAULT NULL,
  `log_superadmin_action` varchar(10) DEFAULT NULL,
  PRIMARY KEY (`log_id`),
  KEY `log_type` (`log_type`)
) ENGINE=InnoDB AUTO_INCREMENT=17000698 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `log_error`
--

DROP TABLE IF EXISTS `log_error`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `log_error` (
  `log_id` int(11) NOT NULL AUTO_INCREMENT,
  `log_detail` mediumtext DEFAULT NULL,
  `member_id` varchar(11) DEFAULT NULL,
  `line_id` varchar(100) DEFAULT NULL,
  `shop_id` varchar(11) DEFAULT NULL,
  `log_ip` varchar(30) DEFAULT NULL,
  `log_datetime` timestamp NOT NULL DEFAULT current_timestamp(),
  `log_type` varchar(200) DEFAULT NULL,
  `log_url` varchar(300) DEFAULT NULL,
  `log_superadmin_action` varchar(10) DEFAULT NULL,
  PRIMARY KEY (`log_id`),
  KEY `log_type` (`log_type`)
) ENGINE=InnoDB AUTO_INCREMENT=40952 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `log_expirepoint`
--

DROP TABLE IF EXISTS `log_expirepoint`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `log_expirepoint` (
  `log_expirepoint_id` int(11) NOT NULL AUTO_INCREMENT,
  `log_expirepoint_datetime` datetime NOT NULL,
  `member_id` int(11) DEFAULT NULL,
  `log_expirepoint_point` int(11) DEFAULT NULL,
  PRIMARY KEY (`log_expirepoint_id`)
) ENGINE=InnoDB AUTO_INCREMENT=46020 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `log_loadtime`
--

DROP TABLE IF EXISTS `log_loadtime`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `log_loadtime` (
  `log_loadtime_id` int(11) NOT NULL AUTO_INCREMENT,
  `log_loadtime_page` varchar(50) DEFAULT NULL,
  `log_loadtime_time` varchar(11) DEFAULT NULL,
  `log_loadtime_ip` varchar(50) DEFAULT NULL,
  `log_loadtime_device` varchar(300) DEFAULT NULL,
  `shop_id` varchar(11) DEFAULT NULL,
  `log_loadtime_datetime` datetime DEFAULT NULL,
  PRIMARY KEY (`log_loadtime_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `log_monthly`
--

DROP TABLE IF EXISTS `log_monthly`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `log_monthly` (
  `member_id` int(11) NOT NULL AUTO_INCREMENT,
  `log_monthly_month` int(11) NOT NULL,
  `log_monthly_point_recieve_count` int(11) DEFAULT NULL,
  `log_monthly_point_recieve_amount` int(11) DEFAULT NULL,
  `log_monthly_point_use_count` int(11) DEFAULT NULL,
  `log_monthly_point_use_amount` int(11) DEFAULT NULL,
  `log_monthly_fromprice_amount` int(11) DEFAULT NULL,
  PRIMARY KEY (`member_id`,`log_monthly_month`),
  KEY `member_id` (`member_id`),
  KEY `log_monthly_month` (`log_monthly_month`)
) ENGINE=InnoDB AUTO_INCREMENT=1710191 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `log_recheckpoint`
--

DROP TABLE IF EXISTS `log_recheckpoint`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `log_recheckpoint` (
  `log_recheckpoint_shop_id` int(11) NOT NULL,
  `log_recheckpoint_member_id` int(11) NOT NULL,
  `log_recheckpoint_pointhistory_total` int(11) NOT NULL,
  `log_recheckpoint_member_point` int(11) NOT NULL,
  PRIMARY KEY (`log_recheckpoint_shop_id`,`log_recheckpoint_member_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `log_update`
--

DROP TABLE IF EXISTS `log_update`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `log_update` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `logname` varchar(100) NOT NULL,
  `lasttime` datetime DEFAULT NULL,
  `last_id` int(11) DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `logaccess`
--

DROP TABLE IF EXISTS `logaccess`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `logaccess` (
  `logaccess_id` int(11) NOT NULL AUTO_INCREMENT,
  `shop_id` varchar(11) DEFAULT NULL,
  `member_id` varchar(11) DEFAULT NULL,
  `logaccess_datetime` datetime DEFAULT NULL,
  `logaccess_ip` varchar(30) DEFAULT NULL,
  `logaccess_uri` varchar(300) DEFAULT NULL,
  `line_id` varchar(100) DEFAULT NULL,
  PRIMARY KEY (`logaccess_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `logloadnotsuccess`
--

DROP TABLE IF EXISTS `logloadnotsuccess`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `logloadnotsuccess` (
  `logloadnotsuccess_id` int(11) NOT NULL AUTO_INCREMENT,
  `shop_id` varchar(11) DEFAULT NULL,
  `member_id` varchar(11) DEFAULT NULL,
  `logloadnotsuccess_datestart` datetime DEFAULT NULL,
  `logloadnotsuccess_url` varchar(500) DEFAULT NULL,
  PRIMARY KEY (`logloadnotsuccess_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `logshop`
--

DROP TABLE IF EXISTS `logshop`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `logshop` (
  `logshop_id` int(11) NOT NULL AUTO_INCREMENT,
  `shop_id` varchar(11) DEFAULT NULL,
  `admin_id` varchar(11) DEFAULT NULL,
  `logshop_detail` mediumtext DEFAULT NULL,
  `logshop_datetime` datetime DEFAULT current_timestamp(),
  PRIMARY KEY (`logshop_id`)
) ENGINE=InnoDB AUTO_INCREMENT=3155 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `manager`
--

DROP TABLE IF EXISTS `manager`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `manager` (
  `manager_id` int(11) NOT NULL AUTO_INCREMENT,
  `manager_name` varchar(100) DEFAULT NULL,
  `manager_linetoken` varchar(100) DEFAULT NULL,
  `manager_notify_expire_text` text DEFAULT NULL,
  `manager_telegram_token` varchar(100) DEFAULT NULL,
  `manager_telegram_chatid` varchar(100) DEFAULT NULL,
  `manager_notify_expire_image` varchar(30) DEFAULT NULL,
  `manager_notify_expire_text_with_link` text DEFAULT NULL,
  `manager_notify_expire_text_with_bill` text DEFAULT NULL,
  PRIMARY KEY (`manager_id`)
) ENGINE=InnoDB AUTO_INCREMENT=24 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `member`
--

DROP TABLE IF EXISTS `member`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `member` (
  `member_id` int(11) NOT NULL AUTO_INCREMENT,
  `member_name` varchar(300) DEFAULT NULL,
  `member_surname` varchar(100) DEFAULT NULL,
  `member_groupname` varchar(500) DEFAULT NULL,
  `member_birthday` date DEFAULT NULL,
  `member_sex` varchar(10) DEFAULT NULL,
  `shop_id` varchar(11) DEFAULT NULL COMMENT 'ร้านค้าของไอดีนี้',
  `member_point` int(11) DEFAULT NULL COMMENT 'คะแนนสะสม',
  `member_dateregister` date DEFAULT NULL,
  `member_lastlogin` datetime DEFAULT NULL,
  `member_lastlogin_line` datetime DEFAULT NULL,
  `member_lastlogin_google` datetime DEFAULT NULL,
  `member_lastlogin_facebook` datetime DEFAULT NULL,
  `member_address` mediumtext DEFAULT NULL,
  `member_linename` varchar(300) DEFAULT NULL,
  `member_namefacebook` varchar(300) DEFAULT NULL,
  `member_namegoogle` varchar(300) DEFAULT NULL,
  `member_note` mediumtext DEFAULT NULL,
  `member_language` varchar(30) DEFAULT NULL,
  `member_linetoken` varchar(100) DEFAULT NULL COMMENT 'Login Token Line',
  `member_gsuitemail` varchar(300) DEFAULT NULL COMMENT 'Login Gsuit',
  `member_facebook_id` varchar(300) DEFAULT NULL COMMENT 'Login Facebook',
  `member_photo` varchar(300) DEFAULT NULL,
  `member_changelogin_token` varchar(32) DEFAULT NULL,
  `membergroup_id` varchar(11) DEFAULT NULL,
  `member_email3` varchar(100) DEFAULT NULL,
  `member_tmp_merge_id` varchar(200) DEFAULT NULL,
  `member_tmp_merge_type` varchar(200) DEFAULT NULL,
  `member_tmp_merge_token` varchar(32) DEFAULT NULL,
  `member_tmp_merge_expire` datetime DEFAULT NULL,
  `member_line_accesstoken` mediumtext DEFAULT NULL,
  `member_customerview` text DEFAULT NULL,
  `member_checkdevice` varchar(120) DEFAULT NULL,
  `member_pdpa` datetime DEFAULT NULL,
  `member_pdpactpcrm` varchar(30) DEFAULT NULL,
  `member_pdpa660506` varchar(30) DEFAULT NULL,
  `member_report_groupname` varchar(300) DEFAULT NULL,
  `member_report_deposit_count` int(11) DEFAULT NULL,
  `member_report_last_create_membertime` datetime DEFAULT NULL,
  `member_report_start_membertime` date DEFAULT NULL,
  `member_report_end_membertime` date DEFAULT NULL,
  `topup_balance` decimal(10,2) DEFAULT NULL,
  `topup_balance_lastupdate` timestamp NOT NULL DEFAULT '0000-00-00 00:00:00' ON UPDATE current_timestamp(),
  `member_provideruid` varchar(100) DEFAULT NULL,
  `member_tmp_for_update_linename` varchar(1) DEFAULT NULL,
  `custom_label_1` varchar(250) DEFAULT NULL,
  `custom_label_2` varchar(250) DEFAULT NULL,
  `custom_label_3` varchar(250) DEFAULT NULL,
  `member_report_totalprice` decimal(13,2) DEFAULT NULL COMMENT 'ยอดชำระรวม',
  `member_report_use_promotion_count` int(11) NOT NULL DEFAULT 0 COMMENT 'จำนวนครั้งที่ใช้โปรโมชั่น',
  `member_report_use_promotionspecial_count` int(11) NOT NULL DEFAULT 0 COMMENT 'จำนวนครั้งที่ใช้แพคเกจพิเศษ',
  `member_report_use_topupmoney_count` int(11) NOT NULL DEFAULT 0 COMMENT 'จำนวนครั้งที่ใช้ Topup Money',
  `member_report_use_coupon_count` int(11) NOT NULL DEFAULT 0 COMMENT 'จำนวนครั้งที่ใช้คูปอง',
  PRIMARY KEY (`member_id`),
  KEY `membergroup_id` (`membergroup_id`),
  KEY `shop_id` (`shop_id`)
) ENGINE=InnoDB AUTO_INCREMENT=1710199 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `membercoupon`
--

DROP TABLE IF EXISTS `membercoupon`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `membercoupon` (
  `membercoupon_id` int(11) NOT NULL AUTO_INCREMENT,
  `member_id` varchar(11) NOT NULL,
  `coupon_id` varchar(11) NOT NULL,
  PRIMARY KEY (`membercoupon_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `membergroup`
--

DROP TABLE IF EXISTS `membergroup`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `membergroup` (
  `membergroup_id` int(11) NOT NULL AUTO_INCREMENT,
  `shop_id` varchar(11) DEFAULT NULL,
  `membergroup_name` varchar(250) DEFAULT NULL,
  `membergroup_minpoint_addauto` int(11) DEFAULT NULL,
  `membergroup_createby` varchar(11) DEFAULT NULL,
  `membergroup_lastupdate` datetime DEFAULT NULL,
  `membergroup_renew_month` int(11) DEFAULT NULL,
  PRIMARY KEY (`membergroup_id`),
  KEY `membergroup_id` (`membergroup_id`),
  KEY `membergroup_name` (`membergroup_name`)
) ENGINE=InnoDB AUTO_INCREMENT=3359 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `memberingroup`
--

DROP TABLE IF EXISTS `memberingroup`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `memberingroup` (
  `memberingroup_id` int(11) NOT NULL AUTO_INCREMENT,
  `member_id` varchar(11) DEFAULT NULL,
  `membergroup_id` varchar(11) DEFAULT NULL,
  `membergroup_dateadd` datetime DEFAULT NULL,
  PRIMARY KEY (`memberingroup_id`),
  KEY `memberingroup_id` (`memberingroup_id`),
  KEY `member_id` (`member_id`)
) ENGINE=InnoDB AUTO_INCREMENT=928767 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `membermove`
--

DROP TABLE IF EXISTS `membermove`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `membermove` (
  `membermove_id` int(11) NOT NULL AUTO_INCREMENT,
  `shop_id` int(11) DEFAULT NULL,
  `membermove_name` varchar(100) DEFAULT NULL,
  `membermove_surname` varchar(100) DEFAULT NULL,
  `membermove_birthday` date DEFAULT NULL,
  `membermove_tel` varchar(20) DEFAULT NULL,
  `membermove_email` varchar(100) DEFAULT NULL,
  `membermove_email2` varchar(100) DEFAULT NULL,
  `membermove_sex` varchar(1) DEFAULT NULL,
  `membermove_address` varchar(500) DEFAULT NULL,
  `member_id` varchar(11) DEFAULT NULL,
  `membermove_point` int(11) DEFAULT NULL,
  `membermove_topupmoney` int(11) DEFAULT NULL,
  `membermove_success` varchar(1) DEFAULT NULL,
  `membermove_memberdatestart` date DEFAULT NULL,
  `membermove_memberdateend` date DEFAULT NULL,
  `membermove_note` text DEFAULT NULL,
  PRIMARY KEY (`membermove_id`),
  KEY `shop_id` (`shop_id`),
  KEY `member_id` (`member_id`)
) ENGINE=InnoDB AUTO_INCREMENT=32731 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `membermove_membernote`
--

DROP TABLE IF EXISTS `membermove_membernote`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `membermove_membernote` (
  `membermove_membernote_id` int(11) NOT NULL AUTO_INCREMENT,
  `member_tel` char(11) DEFAULT NULL,
  `membernote_name` varchar(500) DEFAULT NULL,
  `membernote_detail` text DEFAULT NULL,
  `membernote_datefrom` date DEFAULT NULL,
  `membernote_dateto` date DEFAULT NULL,
  `membernote_photo` varchar(100) DEFAULT NULL,
  `membernote_datetime` datetime DEFAULT NULL,
  PRIMARY KEY (`membermove_membernote_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `membermoveskip`
--

DROP TABLE IF EXISTS `membermoveskip`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `membermoveskip` (
  `membermoveskip_id` int(11) NOT NULL AUTO_INCREMENT,
  `member_id` int(11) DEFAULT NULL,
  `shop_id` int(11) DEFAULT NULL,
  `tel` varchar(20) DEFAULT NULL,
  PRIMARY KEY (`membermoveskip_id`),
  KEY `shop_id` (`shop_id`)
) ENGINE=InnoDB AUTO_INCREMENT=10 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `membernote`
--

DROP TABLE IF EXISTS `membernote`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `membernote` (
  `membernote_id` int(11) NOT NULL AUTO_INCREMENT,
  `member_id` varchar(11) DEFAULT NULL,
  `membernote_name` varchar(500) DEFAULT NULL,
  `membernote_detail` text DEFAULT NULL,
  `membernote_datefrom` date DEFAULT NULL,
  `membernote_dateto` date DEFAULT NULL,
  `membernote_photo` varchar(300) DEFAULT NULL,
  `membernote_datetime` datetime DEFAULT NULL,
  `admin_member_id` varchar(11) DEFAULT NULL,
  PRIMARY KEY (`membernote_id`),
  KEY `member_id` (`member_id`)
) ENGINE=InnoDB AUTO_INCREMENT=30044 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `membernotedetail`
--

DROP TABLE IF EXISTS `membernotedetail`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `membernotedetail` (
  `membernotedetail_id` int(11) NOT NULL AUTO_INCREMENT,
  `membernote_id` varchar(11) DEFAULT NULL,
  `membernotedetail_detail` mediumtext DEFAULT NULL,
  `membernotedetail_photo` varchar(300) DEFAULT NULL,
  `membernotedetail_datetime` datetime DEFAULT NULL,
  PRIMARY KEY (`membernotedetail_id`)
) ENGINE=InnoDB AUTO_INCREMENT=2350 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `membernotephoto`
--

DROP TABLE IF EXISTS `membernotephoto`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `membernotephoto` (
  `membernotephoto_id` int(11) NOT NULL AUTO_INCREMENT,
  `member_id` varchar(11) DEFAULT NULL,
  `membernotephoto_name` varchar(200) DEFAULT NULL,
  PRIMARY KEY (`membernotephoto_id`)
) ENGINE=InnoDB AUTO_INCREMENT=2824 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `membertime`
--

DROP TABLE IF EXISTS `membertime`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `membertime` (
  `membertime_id` int(11) NOT NULL AUTO_INCREMENT,
  `member_id` varchar(11) NOT NULL,
  `membertime_datefrom` date NOT NULL,
  `membertime_dateto` date NOT NULL,
  `membertime_addby_member_id` varchar(11) DEFAULT NULL,
  `membertime_datetime` datetime DEFAULT NULL,
  `membertime_note` varchar(300) DEFAULT NULL,
  `membertime_cancel` varchar(1) DEFAULT NULL,
  PRIMARY KEY (`membertime_id`)
) ENGINE=InnoDB AUTO_INCREMENT=678700 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `message`
--

DROP TABLE IF EXISTS `message`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `message` (
  `message_id` int(11) NOT NULL AUTO_INCREMENT,
  `member_id` varchar(11) DEFAULT NULL,
  `message_detail` text DEFAULT NULL,
  `message_datetime` datetime DEFAULT NULL,
  `message_read` varchar(1) DEFAULT NULL,
  `announce_id` varchar(11) DEFAULT NULL,
  PRIMARY KEY (`message_id`)
) ENGINE=InnoDB AUTO_INCREMENT=13509 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `messagepopup`
--

DROP TABLE IF EXISTS `messagepopup`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `messagepopup` (
  `messagepopup_id` int(11) NOT NULL AUTO_INCREMENT,
  `member_id` varchar(11) DEFAULT NULL,
  `messagepopup_detail` text DEFAULT NULL,
  `messagepopup_datetime` datetime DEFAULT NULL,
  `messagepopup_read` varchar(30) DEFAULT NULL,
  `announcepopup_id` varchar(11) DEFAULT NULL,
  PRIMARY KEY (`messagepopup_id`),
  KEY `announce_id` (`announcepopup_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `pointexpire`
--

DROP TABLE IF EXISTS `pointexpire`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `pointexpire` (
  `pointexpire_id` int(11) NOT NULL AUTO_INCREMENT,
  `pointhistory_id` varchar(11) DEFAULT NULL,
  `pointexpire_amount` varchar(11) DEFAULT NULL,
  `pointexpire_balance` varchar(11) DEFAULT NULL,
  `pointexpire_deleteamount` varchar(11) DEFAULT NULL,
  `pointexpire_date` date DEFAULT NULL,
  `member_id` varchar(11) DEFAULT NULL,
  `shop_id` varchar(11) DEFAULT NULL,
  `pointexpire_note` varchar(50) DEFAULT NULL,
  PRIMARY KEY (`pointexpire_id`),
  KEY `pointexpire_id` (`pointexpire_id`),
  KEY `member_id` (`member_id`)
) ENGINE=InnoDB AUTO_INCREMENT=1308984 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `pointhistory`
--

DROP TABLE IF EXISTS `pointhistory`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `pointhistory` (
  `pointhistory_id` int(11) NOT NULL AUTO_INCREMENT,
  `shop_id` varchar(11) DEFAULT NULL,
  `member_id` varchar(11) DEFAULT NULL,
  `pointhistory_type` varchar(100) DEFAULT NULL,
  `pointhistory_amount` int(11) DEFAULT NULL,
  `pointhistory_total` varchar(11) DEFAULT NULL,
  `promotion_id` varchar(11) DEFAULT NULL,
  `promotion_type` varchar(100) DEFAULT NULL,
  `pointhistory_datetime` datetime NOT NULL,
  `pointhistory_addby_member_id` varchar(11) DEFAULT NULL,
  `pointhistory_ip` varchar(100) DEFAULT NULL,
  `pointhistory_note` varchar(300) DEFAULT NULL,
  `pointqrcodenouser_id` varchar(11) DEFAULT NULL,
  `pointqrcodenouser_name` varchar(300) DEFAULT NULL,
  `pointhistory_proof` varchar(1000) DEFAULT NULL,
  `pointhistory_fromprice` varchar(11) DEFAULT NULL,
  `promotion_name_log` varchar(300) DEFAULT NULL,
  `pointhistory_report_expire` date DEFAULT NULL,
  `promotion_name` varchar(300) DEFAULT NULL,
  `member_name` varchar(300) DEFAULT NULL,
  `member_tel` varchar(300) DEFAULT NULL,
  `member_linename` varchar(300) DEFAULT NULL,
  `member_report_groupname` varchar(300) DEFAULT NULL,
  `adminname` varchar(300) DEFAULT NULL,
  PRIMARY KEY (`pointhistory_id`),
  KEY `pointhistory_id` (`pointhistory_id`),
  KEY `shop_id` (`shop_id`),
  KEY `member_id` (`member_id`),
  KEY `pointhistory_type` (`pointhistory_type`),
  KEY `pointhistory_datetime` (`pointhistory_datetime`)
) ENGINE=InnoDB AUTO_INCREMENT=5499258 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `pointqrcode`
--

DROP TABLE IF EXISTS `pointqrcode`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `pointqrcode` (
  `pointqrcode_id` int(11) NOT NULL AUTO_INCREMENT,
  `pointqrcode_point` int(11) NOT NULL,
  `member_id` varchar(300) DEFAULT NULL,
  `shop_id` varchar(11) NOT NULL,
  `pointqrcode_addby_member_id` varchar(11) DEFAULT NULL,
  `pointqrcode_price` int(11) DEFAULT NULL,
  `pointqrcode_pointexpire` date DEFAULT NULL,
  `pointqrcode_create` datetime DEFAULT NULL,
  `pointqrcode_expire` datetime DEFAULT NULL,
  `pointqrcode_proof` varchar(100) DEFAULT NULL,
  `pointqrcode_note` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`pointqrcode_id`)
) ENGINE=InnoDB AUTO_INCREMENT=8335 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `pointqrcodenouser`
--

DROP TABLE IF EXISTS `pointqrcodenouser`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `pointqrcodenouser` (
  `pointqrcodenouser_id` int(11) NOT NULL AUTO_INCREMENT,
  `pointqrcodenouser_code` varchar(100) DEFAULT NULL,
  `pointqrcodenouser_point` int(11) DEFAULT NULL,
  `shop_id` varchar(11) DEFAULT NULL,
  `member_id` varchar(11) DEFAULT NULL,
  `pointqrcodenouser_datetime` datetime DEFAULT NULL,
  `pointqrcodenouser_pointexpiredate` date DEFAULT NULL,
  `pointqrcodenouser_name` varchar(200) DEFAULT NULL,
  `pointqrcodenouser_limit` varchar(11) DEFAULT NULL,
  `pointqrcodenouser_limit_active` varchar(1) DEFAULT NULL,
  `pointqrcodenouser_limitbyuser` varchar(11) DEFAULT NULL,
  `pointqrcodenouser_limitbyuser_active` varchar(1) DEFAULT NULL,
  `pointqrcodenouser_note` varchar(300) DEFAULT NULL,
  `pointqrcodenouser_limit_by_day` varchar(11) DEFAULT NULL,
  `pointqrcodenouser_limit_by_day_active` varchar(1) DEFAULT NULL,
  PRIMARY KEY (`pointqrcodenouser_id`),
  KEY `pointqrcodenouser_id` (`pointqrcodenouser_id`)
) ENGINE=InnoDB AUTO_INCREMENT=5040 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `promotion`
--

DROP TABLE IF EXISTS `promotion`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `promotion` (
  `promotion_id` int(11) NOT NULL AUTO_INCREMENT,
  `promotion_name` varchar(300) DEFAULT NULL,
  `promotion_detail` text DEFAULT NULL,
  `promotion_photo` varchar(100) DEFAULT NULL,
  `promotion_point` int(11) DEFAULT NULL,
  `promotion_amount_limit` varchar(1) DEFAULT NULL COMMENT 'จำกัดจำนวน',
  `promotion_amount` varchar(11) DEFAULT NULL COMMENT 'จำนวน (ครั้ง)',
  `promotion_by_id_limit_amount_limit` varchar(1) DEFAULT NULL,
  `promotion_by_id_limit_amount` varchar(11) DEFAULT NULL,
  `promotion_limit_by_day` varchar(1) DEFAULT NULL,
  `promotion_limit_by_day_amount` varchar(11) DEFAULT NULL,
  `promotion_limit_by_month` varchar(2) DEFAULT NULL,
  `promotion_datefrom` datetime DEFAULT NULL,
  `promotion_dateto` datetime DEFAULT NULL,
  `promotion_active` varchar(1) DEFAULT NULL,
  `promotion_sequence` int(11) DEFAULT NULL,
  `shop_id` varchar(11) DEFAULT NULL,
  `promotion_redeembuttontext` varchar(200) DEFAULT NULL,
  `promotion_redeembuttontextactive` varchar(1) DEFAULT NULL,
  `promotion_limit_by_dayofweek` varchar(100) DEFAULT NULL,
  `promotion_limit_by_dayofweek_day` varchar(100) DEFAULT NULL,
  `promotion_hide` varchar(1) DEFAULT NULL,
  `promotion_redeembuttonlink` varchar(200) DEFAULT NULL,
  `promotion_redeembuttonlinkactive` varchar(1) DEFAULT NULL,
  PRIMARY KEY (`promotion_id`)
) ENGINE=InnoDB AUTO_INCREMENT=8723 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `promotionmembergroup`
--

DROP TABLE IF EXISTS `promotionmembergroup`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `promotionmembergroup` (
  `promotionmembergroup_id` int(11) NOT NULL AUTO_INCREMENT,
  `promotion_id` varchar(11) NOT NULL,
  `membergroup_id` varchar(11) NOT NULL,
  PRIMARY KEY (`promotionmembergroup_id`)
) ENGINE=InnoDB AUTO_INCREMENT=8408 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `promotionphoto`
--

DROP TABLE IF EXISTS `promotionphoto`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `promotionphoto` (
  `promotionphoto_id` int(11) NOT NULL AUTO_INCREMENT,
  `promotion_id` varchar(11) DEFAULT NULL,
  `promotionphoto_name` varchar(300) DEFAULT NULL,
  PRIMARY KEY (`promotionphoto_id`)
) ENGINE=InnoDB AUTO_INCREMENT=2333 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `promotionrecieve`
--

DROP TABLE IF EXISTS `promotionrecieve`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `promotionrecieve` (
  `promotionrecieve_id` int(11) NOT NULL AUTO_INCREMENT,
  `member_id` varchar(11) DEFAULT NULL,
  `line_id` varchar(100) DEFAULT NULL,
  `promotion_id` varchar(11) DEFAULT NULL,
  `promotionrecieve_complete` varchar(1) DEFAULT NULL,
  `promotionrecieve_datetime` datetime DEFAULT NULL,
  PRIMARY KEY (`promotionrecieve_id`)
) ENGINE=InnoDB AUTO_INCREMENT=335671 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `promotionspecial`
--

DROP TABLE IF EXISTS `promotionspecial`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `promotionspecial` (
  `promotionspecial_id` int(11) NOT NULL AUTO_INCREMENT,
  `promotionspecial_name` varchar(300) DEFAULT NULL,
  `promotionspecial_detail` text DEFAULT NULL,
  `promotionspecial_photo` varchar(300) DEFAULT NULL,
  `promotionspecial_time` int(11) DEFAULT NULL,
  `promotionspecial_point` int(11) DEFAULT NULL,
  `promotionspecial_amount_limit` varchar(1) DEFAULT NULL,
  `promotionspecial_amount` varchar(11) DEFAULT NULL,
  `promotionspecial_by_id_limit_amount_limit` varchar(1) DEFAULT NULL,
  `promotionspecial_by_id_limit_amount` varchar(11) DEFAULT NULL,
  `promotionspecial_datefrom` date DEFAULT NULL,
  `promotionspecial_dateto` date DEFAULT NULL,
  `promotionspecial_active` varchar(1) DEFAULT NULL,
  `shop_id` varchar(11) DEFAULT NULL,
  `promotionspecial_limit_by_day` varchar(1) DEFAULT NULL,
  `promotionspecial_limit_by_day_amount` varchar(11) DEFAULT NULL,
  `promotionspecial_redeembuttontext` varchar(200) DEFAULT NULL,
  `promotionspecial_redeembuttontextactive` varchar(1) DEFAULT NULL,
  `promotionspecial_hide` varchar(1) DEFAULT NULL,
  PRIMARY KEY (`promotionspecial_id`)
) ENGINE=InnoDB AUTO_INCREMENT=4140 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `promotionspecialphoto`
--

DROP TABLE IF EXISTS `promotionspecialphoto`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `promotionspecialphoto` (
  `promotionspecialphoto_id` int(11) NOT NULL AUTO_INCREMENT,
  `promotionspecial_id` varchar(11) DEFAULT NULL,
  `promotionspecialphoto_name` varchar(300) DEFAULT NULL,
  PRIMARY KEY (`promotionspecialphoto_id`)
) ENGINE=InnoDB AUTO_INCREMENT=145 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `promotionspecialrecieve`
--

DROP TABLE IF EXISTS `promotionspecialrecieve`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `promotionspecialrecieve` (
  `promotionspecialrecieve_id` int(11) NOT NULL AUTO_INCREMENT,
  `member_id` varchar(11) DEFAULT NULL,
  `promotionspecial_id` varchar(11) DEFAULT NULL,
  `promotionspecialrecieve_remaining` int(11) DEFAULT NULL,
  `promotionspecialrecieve_datetime` datetime DEFAULT NULL,
  `promotionspecialrecieve_start` date DEFAULT NULL,
  `promotionspecialrecieve_expire` date DEFAULT NULL,
  `promotionspecialrecieve_hide` varchar(1) DEFAULT NULL,
  `promotionspecialrecieve_addby` varchar(11) DEFAULT NULL,
  `promotionspecialrecieve_note` mediumtext DEFAULT NULL,
  `promotionspecialrecieve_photo` varchar(100) DEFAULT NULL,
  PRIMARY KEY (`promotionspecialrecieve_id`)
) ENGINE=InnoDB AUTO_INCREMENT=109268 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `promotionspecialrecieveservice`
--

DROP TABLE IF EXISTS `promotionspecialrecieveservice`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `promotionspecialrecieveservice` (
  `promotionspecialrecieveservice_id` int(11) NOT NULL AUTO_INCREMENT,
  `promotionspecialrecieve_id` varchar(11) DEFAULT NULL,
  `promotionspecialrecieveservice_complete` varchar(1) DEFAULT NULL,
  `promotionspecialrecieveservice_datetime` datetime DEFAULT NULL,
  `promotionspecialrecieveservice_use` varchar(11) DEFAULT NULL,
  `promotionspecialrecieveservice_remain` varchar(11) DEFAULT NULL,
  `admin_id` varchar(11) DEFAULT NULL,
  `promotionspecialrecieveservice_note` text DEFAULT NULL,
  `promotionspecialrecieveservice_proof` varchar(100) DEFAULT NULL,
  PRIMARY KEY (`promotionspecialrecieveservice_id`)
) ENGINE=InnoDB AUTO_INCREMENT=259960 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `promotiontopup`
--

DROP TABLE IF EXISTS `promotiontopup`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `promotiontopup` (
  `promotiontopup_id` int(11) NOT NULL AUTO_INCREMENT,
  `promotiontopup_name` varchar(300) DEFAULT NULL,
  `promotiontopup_detail` mediumtext DEFAULT NULL,
  `promotiontopup_credit` varchar(11) DEFAULT NULL,
  `promotiontopup_datestart` date DEFAULT NULL,
  `promotiontopup_dateend` date DEFAULT NULL,
  `promotiontopup_photo` varchar(300) DEFAULT NULL,
  `promotiontopup_active` varchar(1) DEFAULT NULL,
  `shop_id` varchar(11) DEFAULT NULL,
  PRIMARY KEY (`promotiontopup_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `promotiontopupphoto`
--

DROP TABLE IF EXISTS `promotiontopupphoto`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `promotiontopupphoto` (
  `promotiontopupphoto_id` int(11) NOT NULL AUTO_INCREMENT,
  `promotiontopup_id` varchar(11) DEFAULT NULL,
  `promotiontopupphoto_name` varchar(300) DEFAULT NULL,
  PRIMARY KEY (`promotiontopupphoto_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `promotiontopuprecieve`
--

DROP TABLE IF EXISTS `promotiontopuprecieve`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `promotiontopuprecieve` (
  `promotiontopuprecieve_id` int(11) NOT NULL AUTO_INCREMENT,
  `member_id` varchar(11) DEFAULT NULL,
  `promotiontopup_id` varchar(11) DEFAULT NULL,
  `promotiontopuprecieve_complete` varchar(1) DEFAULT NULL,
  `promotiontopuprecieve_datetime` datetime DEFAULT NULL,
  PRIMARY KEY (`promotiontopuprecieve_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `report_download_log`
--

DROP TABLE IF EXISTS `report_download_log`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `report_download_log` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `shop_id` int(11) DEFAULT NULL,
  `report_type` varchar(50) DEFAULT NULL,
  `report_datefrom` varchar(50) DEFAULT NULL,
  `report_dateto` varchar(50) DEFAULT NULL,
  `admin_id` int(11) DEFAULT NULL,
  `ip` varchar(20) DEFAULT NULL,
  `create_date` datetime DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=12441 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `sentlinenotify_tmp`
--

DROP TABLE IF EXISTS `sentlinenotify_tmp`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `sentlinenotify_tmp` (
  `sentlinenotify_tmp_id` int(11) NOT NULL AUTO_INCREMENT,
  `sentlinenotify_tmp_token` varchar(100) DEFAULT NULL,
  `sentlinenotify_tmp_chatid` varchar(100) DEFAULT NULL,
  `sentlinenotify_tmp_message` text DEFAULT NULL,
  `sentlinenotify_tmp_image` varchar(100) DEFAULT NULL,
  `shop_id` varchar(20) DEFAULT NULL,
  PRIMARY KEY (`sentlinenotify_tmp_id`)
) ENGINE=InnoDB AUTO_INCREMENT=2755 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `sentmail`
--

DROP TABLE IF EXISTS `sentmail`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `sentmail` (
  `sentmail_id` int(11) NOT NULL AUTO_INCREMENT,
  `sentmail_to` varchar(300) DEFAULT NULL,
  `sentmail_topic` mediumtext DEFAULT NULL,
  `sentmail_detail` mediumtext DEFAULT NULL,
  PRIMARY KEY (`sentmail_id`)
) ENGINE=InnoDB AUTO_INCREMENT=223707 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `sentreportqueue`
--

DROP TABLE IF EXISTS `sentreportqueue`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `sentreportqueue` (
  `sentreport_id` int(11) NOT NULL AUTO_INCREMENT,
  `shop_id` varchar(11) DEFAULT NULL,
  `shop_name` varchar(100) DEFAULT NULL,
  `sentreport_type` varchar(300) DEFAULT NULL,
  `sentreport_datefrom` date DEFAULT NULL,
  `sentreport_dateto` date DEFAULT NULL,
  `sentreport_email` varchar(300) DEFAULT NULL,
  `sentreport_language` varchar(100) DEFAULT NULL,
  `create_date` datetime DEFAULT NULL,
  `sent_date` datetime DEFAULT NULL,
  `status` enum('pending','inprogress','success') NOT NULL DEFAULT 'pending',
  `from_sender` varchar(100) DEFAULT NULL,
  PRIMARY KEY (`sentreport_id`)
) ENGINE=InnoDB AUTO_INCREMENT=5872 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `sex`
--

DROP TABLE IF EXISTS `sex`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `sex` (
  `sex_id` int(11) NOT NULL AUTO_INCREMENT,
  `sex_name` varchar(10) NOT NULL,
  PRIMARY KEY (`sex_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `shop`
--

DROP TABLE IF EXISTS `shop`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `shop` (
  `shop_id` int(11) NOT NULL AUTO_INCREMENT,
  `shop_name` varchar(100) DEFAULT NULL,
  `shop_logo` varchar(100) DEFAULT NULL,
  `shop_logo_show` varchar(1) DEFAULT 'y',
  `shop_liffurl` varchar(100) DEFAULT NULL,
  `shop_premiumid` varchar(100) DEFAULT NULL,
  `shop_smsusername` varchar(100) DEFAULT NULL,
  `shop_smspassword` varchar(100) DEFAULT NULL,
  `shop_otp_register` varchar(1) DEFAULT NULL COMMENT 'จะให้ยืนยันเบอร์โทรเมื่อเข้าใช้หรือไม่ (ยกเลิก)',
  `shop_email_customer` varchar(1) DEFAULT NULL COMMENT 'แสดงอีเมลของลูกค้าหรือไม่',
  `shop_promotion` varchar(1) DEFAULT NULL COMMENT 'F1 : ฟังก์ชั่นโปรโมชั่น',
  `shop_qrcode_customer` varchar(1) DEFAULT NULL COMMENT 'ปรินท์ QRCode ระบุตัวตนลูกค้า',
  `shop_sms` varchar(1) DEFAULT NULL COMMENT 'แจ้งเตือนทาง sms',
  `shop_adminlimit` int(11) NOT NULL DEFAULT 20,
  `shop_linenotify_usepoint_to_shop` varchar(100) DEFAULT '1' COMMENT 'ใส่ token ส่ง Line Notify ให้ร้านค้าเมื่อมีการใช้คะแนน',
  `shop_note` varchar(300) DEFAULT NULL,
  `shop_datestart` date DEFAULT NULL,
  `shop_dateend` date DEFAULT NULL,
  `shop_contactlink` varchar(300) DEFAULT NULL,
  `shop_limituser` varchar(11) DEFAULT NULL,
  `shop_firstregisterpoint` varchar(11) DEFAULT NULL,
  `shop_firstregisterpointuse` varchar(1) DEFAULT NULL,
  `shop_topupmoney` varchar(1) DEFAULT NULL,
  `timezone_id` varchar(11) DEFAULT NULL,
  `shop_demo` varchar(1) DEFAULT NULL,
  `shop_createby_member_id` varchar(11) DEFAULT NULL,
  `shop_outerlinktext` varchar(300) DEFAULT NULL,
  `shop_outerlink` mediumtext DEFAULT NULL,
  `shop_outerlinkactive` varchar(1) DEFAULT NULL,
  `shop_showmenutopup` varchar(1) DEFAULT NULL,
  `shop_suspended` varchar(1) DEFAULT NULL,
  `shop_jstag` text DEFAULT NULL,
  `shop_themecolor` varchar(30) DEFAULT NULL,
  `shop_fontcolor` varchar(30) DEFAULT NULL,
  `shop_buttoncolor` varchar(30) DEFAULT NULL,
  `shop_buttonfontcolor` varchar(30) DEFAULT NULL,
  `shop_buttonredeemcolor` varchar(30) DEFAULT NULL,
  `shop_buttonredeemfontcolor` varchar(30) DEFAULT NULL,
  `shop_tablecolor1` varchar(30) DEFAULT NULL,
  `shop_tablefontcolor1` varchar(30) DEFAULT NULL,
  `shop_tablecolor2` varchar(30) DEFAULT NULL,
  `shop_tablefontcolor2` varchar(30) DEFAULT NULL,
  `shop_pricetopoint` varchar(11) DEFAULT NULL,
  `shop_pricetopointuse` varchar(1) DEFAULT NULL,
  `shop_showtopupcomment` varchar(1) DEFAULT NULL,
  `shop_showcoupon` varchar(1) DEFAULT NULL,
  `shop_custommenuspecialpackage` varchar(200) DEFAULT NULL,
  `shop_custommenuspecialpackageactive` varchar(1) DEFAULT NULL,
  `shop_custommenutopupmoney` varchar(200) DEFAULT NULL,
  `shop_custommenutopupmoneyactive` varchar(1) DEFAULT NULL,
  `shop_custommenushowdeposit` varchar(200) DEFAULT NULL,
  `shop_custommenushowdepositactive` varchar(1) DEFAULT NULL,
  `shop_showIncreasereducepoint` varchar(1) DEFAULT NULL,
  `shop_disable` varchar(1) DEFAULT NULL,
  `manager_id` varchar(11) DEFAULT NULL,
  `shop_notifybeforeexpire` varchar(1) DEFAULT NULL,
  `shop_custommenucoupon` varchar(200) DEFAULT NULL,
  `shop_custommenucouponactive` varchar(1) DEFAULT NULL,
  `shop_defaulttab` varchar(30) DEFAULT NULL,
  `shop_custommenupromotion` varchar(200) DEFAULT NULL,
  `shop_custommenupromotionactive` varchar(1) DEFAULT NULL,
  `shop_registerlogo` varchar(100) DEFAULT NULL,
  `shop_registerbackground` varchar(100) DEFAULT NULL,
  `shop_registerfontcolor` varchar(7) DEFAULT NULL,
  `shop_showpromotionspecial` varchar(1) DEFAULT NULL,
  `shop_closelogin_line` varchar(1) DEFAULT NULL,
  `shop_closelogin_gmail` varchar(1) DEFAULT NULL,
  `shop_closelogin_facebook` varchar(1) DEFAULT NULL,
  `shop_showgroup` varchar(1) DEFAULT NULL,
  `shop_addtopup_addpoint` varchar(11) DEFAULT NULL,
  `shop_addtopup_addpoint_active` varchar(1) DEFAULT NULL,
  `shop_usetopup_addpoint` varchar(11) DEFAULT NULL,
  `shop_usetopup_addpoint_active` varchar(1) DEFAULT NULL,
  `shop_autogroupbypoint` varchar(1) DEFAULT NULL,
  `shop_shortcut_shop_profile` varchar(1) DEFAULT NULL,
  `shop_shortcut_shop_shopmember` varchar(1) DEFAULT NULL,
  `shop_shortcut_shop_promotionadmin` varchar(1) DEFAULT NULL,
  `shop_shortcut_shop_qrcodepointadmin` varchar(1) DEFAULT NULL,
  `shop_shortcut_shop_report` varchar(1) DEFAULT NULL,
  `shop_shortcut_shop_yourlink` varchar(1) DEFAULT NULL,
  `shop_shortcut_customer_promotion` varchar(1) DEFAULT NULL,
  `shop_shortcut_customer_promotionspecial` varchar(1) DEFAULT NULL,
  `shop_shortcut_customer_topupmoney` varchar(1) DEFAULT NULL,
  `shop_shortcut_customer_coupon` varchar(1) DEFAULT NULL,
  `shop_shortcut_customer_history` varchar(1) DEFAULT NULL,
  `shop_shortcut_customer_news` varchar(1) DEFAULT NULL,
  `shop_shortcut_customer_note` varchar(1) DEFAULT NULL,
  `shop_shortcut_customer_contactlink` varchar(1) DEFAULT NULL,
  `shop_shortcut_customer_outerlink` varchar(1) DEFAULT NULL,
  `shop_show_reset_group` varchar(1) DEFAULT NULL,
  `shop_shortcutcolor` varchar(30) DEFAULT NULL,
  `shop_firstregisterpoint_expire` varchar(30) DEFAULT NULL,
  `shop_firstregisterpoint_expire_active` varchar(1) DEFAULT NULL,
  `shop_firstregisterpoint_expire_after` varchar(10) DEFAULT NULL,
  `shop_custommenushopnews` varchar(200) DEFAULT NULL,
  `shop_custommenushopnewsactive` varchar(1) DEFAULT NULL,
  `shop_memberexpire_active` varchar(1) DEFAULT NULL,
  `shop_memberexpire_type` varchar(30) DEFAULT NULL,
  `shop_memberexpire_value` varchar(20) DEFAULT NULL,
  `shop_orderid` varchar(20) DEFAULT NULL,
  `shop_registertitle` varchar(100) DEFAULT NULL,
  `shop_module_specialpackage` varchar(1) DEFAULT NULL,
  `shop_module_topupmoney` varchar(1) DEFAULT NULL,
  `shop_text_point` varchar(100) DEFAULT NULL,
  `shop_text_point_active` varchar(1) DEFAULT NULL,
  `shop_lastupdate_configshop` datetime DEFAULT NULL,
  `digishop_id` varchar(11) DEFAULT NULL,
  `shop_smartreport` varchar(1) DEFAULT NULL,
  `shop_showspecialpackage_note` varchar(1) DEFAULT NULL,
  `shop_report_month` varchar(1) DEFAULT NULL,
  `shop_register_show_photo` varchar(1) DEFAULT NULL,
  `shop_channel_id` varchar(100) DEFAULT NULL,
  `shop_channel_secret` varchar(100) DEFAULT NULL,
  `shop_channel_access_token` varchar(300) DEFAULT NULL,
  `shop_move` varchar(30) DEFAULT NULL,
  `shop_membertime_autorenew` varchar(1) DEFAULT NULL,
  `shop_notsentannounce` varchar(1) DEFAULT NULL,
  `shop_custommenushopmember` varchar(200) DEFAULT NULL,
  `shop_custommenushopmemberactive` varchar(1) DEFAULT NULL,
  `shop_showimage_specialpackage_manual` varchar(1) DEFAULT 'y',
  `shop_linelogin_channel_id` varchar(100) DEFAULT NULL,
  `shop_linelogin_channel_secret` varchar(100) DEFAULT NULL,
  `shop_member_recieve_specialpackage` varchar(1) DEFAULT 'y',
  `shop_giveaway_id` varchar(30) DEFAULT NULL,
  `shop_pricetopointmax` varchar(11) DEFAULT '50000',
  `shop_yeartype` varchar(2) DEFAULT 'ad',
  `shop_discord_token` varchar(500) DEFAULT NULL,
  `shop_discord_alert` varchar(1) DEFAULT NULL,
  `shop_telegram_token` varchar(100) DEFAULT NULL,
  `shop_telegram_chatid` varchar(100) DEFAULT NULL,
  `shop_telegram_group` varchar(100) DEFAULT NULL,
  `shop_telegram_joined` tinyint(1) DEFAULT 0 COMMENT 'เข้ากลุ่ม Telegram แล้ว = 1',
  `shop_type` varchar(20) DEFAULT '1001',
  `shop_linkbill` varchar(200) DEFAULT NULL,
  `shop_shortcut_qrcode_point` varchar(1) DEFAULT NULL,
  `shop_shortcut_qrcode_pointfromprice` varchar(1) DEFAULT NULL,
  `shop_config` text DEFAULT NULL COMMENT 'เก็บค่าต่างๆของร้าน เพื่อนำไปแสดง กรณีที่ฟิวด์ใดมีการเปลี่ยนค่า ให้มาสั่งอัพเดทด้วยบ ไม่งั้นการแสดงอาจไม่ถูก',
  `shop_member_show_proof` varchar(1) DEFAULT NULL,
  `shop_shortcut_shop_broadcastflex` varchar(1) DEFAULT 'y',
  `shop_affiliate` varchar(1) DEFAULT NULL COMMENT 'แสดงเมนู Affiliate หรือไม่',
  PRIMARY KEY (`shop_id`)
) ENGINE=InnoDB AUTO_INCREMENT=10000677 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `shop_`
--

DROP TABLE IF EXISTS `shop_`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `shop_` (
  `shop_id` int(11) NOT NULL AUTO_INCREMENT,
  `shop_name` varchar(100) DEFAULT NULL,
  `shop_logo` varchar(100) DEFAULT NULL,
  `shop_logo_show` varchar(1) DEFAULT 'y',
  `shop_liffurl` varchar(100) DEFAULT NULL,
  `shop_premiumid` varchar(100) DEFAULT NULL,
  `shop_smsusername` varchar(100) DEFAULT NULL,
  `shop_smspassword` varchar(100) DEFAULT NULL,
  `shop_otp_register` varchar(1) DEFAULT NULL COMMENT 'จะให้ยืนยันเบอร์โทรเมื่อเข้าใช้หรือไม่ (ยกเลิก)',
  `shop_email_customer` varchar(1) DEFAULT NULL COMMENT 'แสดงอีเมลของลูกค้าหรือไม่',
  `shop_promotion` varchar(1) DEFAULT NULL COMMENT 'F1 : ฟังก์ชั่นโปรโมชั่น',
  `shop_qrcode_customer` varchar(1) DEFAULT NULL COMMENT 'ปรินท์ QRCode ระบุตัวตนลูกค้า',
  `shop_sms` varchar(1) DEFAULT NULL COMMENT 'แจ้งเตือนทาง sms',
  `shop_adminlimit` int(11) NOT NULL DEFAULT 20,
  `shop_linenotify_usepoint_to_shop` varchar(100) DEFAULT '1' COMMENT 'ใส่ token ส่ง Line Notify ให้ร้านค้าเมื่อมีการใช้คะแนน',
  `shop_note` varchar(300) DEFAULT NULL,
  `shop_datestart` date DEFAULT NULL,
  `shop_dateend` date DEFAULT NULL,
  `shop_contactlink` varchar(300) DEFAULT NULL,
  `shop_limituser` varchar(11) DEFAULT NULL,
  `shop_firstregisterpoint` varchar(11) DEFAULT NULL,
  `shop_firstregisterpointuse` varchar(1) DEFAULT NULL,
  `shop_topupmoney` varchar(1) DEFAULT NULL,
  `timezone_id` varchar(11) DEFAULT NULL,
  `shop_demo` varchar(1) DEFAULT NULL,
  `shop_createby_member_id` varchar(11) DEFAULT NULL,
  `shop_outerlinktext` varchar(300) DEFAULT NULL,
  `shop_outerlink` mediumtext DEFAULT NULL,
  `shop_outerlinkactive` varchar(1) DEFAULT NULL,
  `shop_showmenutopup` varchar(1) DEFAULT NULL,
  `shop_suspended` varchar(1) DEFAULT NULL,
  `shop_jstag` text DEFAULT NULL,
  `shop_themecolor` varchar(30) DEFAULT NULL,
  `shop_fontcolor` varchar(30) DEFAULT NULL,
  `shop_buttoncolor` varchar(30) DEFAULT NULL,
  `shop_buttonfontcolor` varchar(30) DEFAULT NULL,
  `shop_buttonredeemcolor` varchar(30) DEFAULT NULL,
  `shop_buttonredeemfontcolor` varchar(30) DEFAULT NULL,
  `shop_tablecolor1` varchar(30) DEFAULT NULL,
  `shop_tablefontcolor1` varchar(30) DEFAULT NULL,
  `shop_tablecolor2` varchar(30) DEFAULT NULL,
  `shop_tablefontcolor2` varchar(30) DEFAULT NULL,
  `shop_pricetopoint` varchar(11) DEFAULT NULL,
  `shop_pricetopointuse` varchar(1) DEFAULT NULL,
  `shop_showtopupcomment` varchar(1) DEFAULT NULL,
  `shop_showcoupon` varchar(1) DEFAULT NULL,
  `shop_custommenuspecialpackage` varchar(200) DEFAULT NULL,
  `shop_custommenuspecialpackageactive` varchar(1) DEFAULT NULL,
  `shop_custommenutopupmoney` varchar(200) DEFAULT NULL,
  `shop_custommenutopupmoneyactive` varchar(1) DEFAULT NULL,
  `shop_custommenushowdeposit` varchar(200) DEFAULT NULL,
  `shop_custommenushowdepositactive` varchar(1) DEFAULT NULL,
  `shop_showIncreasereducepoint` varchar(1) DEFAULT NULL,
  `shop_disable` varchar(1) DEFAULT NULL,
  `manager_id` varchar(11) DEFAULT NULL,
  `shop_notifybeforeexpire` varchar(1) DEFAULT NULL,
  `shop_custommenucoupon` varchar(200) DEFAULT NULL,
  `shop_custommenucouponactive` varchar(1) DEFAULT NULL,
  `shop_defaulttab` varchar(30) DEFAULT NULL,
  `shop_custommenupromotion` varchar(200) DEFAULT NULL,
  `shop_custommenupromotionactive` varchar(1) DEFAULT NULL,
  `shop_registerlogo` varchar(100) DEFAULT NULL,
  `shop_registertitle` varchar(100) DEFAULT NULL,
  `shop_registerbackground` varchar(100) DEFAULT NULL,
  `shop_registerfontcolor` varchar(7) DEFAULT NULL,
  `shop_showpromotionspecial` varchar(1) DEFAULT NULL,
  `shop_closelogin_line` varchar(1) DEFAULT NULL,
  `shop_closelogin_gmail` varchar(1) DEFAULT NULL,
  `shop_closelogin_facebook` varchar(1) DEFAULT NULL,
  `shop_showgroup` varchar(1) DEFAULT NULL,
  `shop_addtopup_addpoint` varchar(11) DEFAULT NULL,
  `shop_addtopup_addpoint_active` varchar(1) DEFAULT NULL,
  `shop_usetopup_addpoint` varchar(11) DEFAULT NULL,
  `shop_usetopup_addpoint_active` varchar(1) DEFAULT NULL,
  `shop_autogroupbypoint` varchar(1) DEFAULT NULL,
  `shop_shortcut_shop_broadcastflex` varchar(1) DEFAULT 'y' COMMENT 'Shortcut ไปยัง Broadcast Flex',
  `shop_shortcut_shop_profile` varchar(1) DEFAULT NULL,
  `shop_shortcut_shop_shopmember` varchar(1) DEFAULT NULL,
  `shop_shortcut_shop_promotionadmin` varchar(1) DEFAULT NULL,
  `shop_shortcut_shop_qrcodepointadmin` varchar(1) DEFAULT NULL,
  `shop_shortcut_shop_report` varchar(1) DEFAULT NULL,
  `shop_shortcut_shop_yourlink` varchar(1) DEFAULT NULL,
  `shop_shortcut_customer_promotion` varchar(1) DEFAULT NULL,
  `shop_shortcut_customer_promotionspecial` varchar(1) DEFAULT NULL,
  `shop_shortcut_customer_topupmoney` varchar(1) DEFAULT NULL,
  `shop_shortcut_customer_coupon` varchar(1) DEFAULT NULL,
  `shop_shortcut_customer_history` varchar(1) DEFAULT NULL,
  `shop_shortcut_customer_news` varchar(1) DEFAULT NULL,
  `shop_shortcut_customer_note` varchar(1) DEFAULT NULL,
  `shop_shortcut_customer_contactlink` varchar(1) DEFAULT NULL,
  `shop_shortcut_customer_outerlink` varchar(1) DEFAULT NULL,
  `shop_shortcut_qrcode_point` varchar(1) DEFAULT NULL,
  `shop_shortcut_qrcode_pointfromprice` varchar(1) DEFAULT NULL,
  `shop_show_reset_group` varchar(1) DEFAULT NULL,
  `shop_firstregisterpoint_expire` varchar(30) DEFAULT NULL,
  `shop_firstregisterpoint_expire_active` varchar(1) DEFAULT NULL,
  `shop_firstregisterpoint_expire_after` varchar(10) DEFAULT NULL,
  `shop_shortcutcolor` varchar(7) DEFAULT NULL,
  `shop_custommenushopnews` varchar(200) DEFAULT NULL,
  `shop_custommenushopnewsactive` varchar(1) DEFAULT NULL,
  `shop_memberexpire_active` varchar(1) DEFAULT NULL,
  `shop_memberexpire_type` varchar(30) DEFAULT NULL,
  `shop_memberexpire_value` varchar(20) DEFAULT NULL,
  `shop_orderid` varchar(20) DEFAULT NULL,
  `shop_module_specialpackage` varchar(1) DEFAULT NULL,
  `shop_module_topupmoney` varchar(1) DEFAULT NULL,
  `shop_text_point` varchar(100) DEFAULT NULL,
  `shop_text_point_active` varchar(1) DEFAULT NULL,
  `shop_lastupdate_configshop` datetime DEFAULT NULL,
  `digishop_id` varchar(11) DEFAULT NULL,
  `shop_smartreport` varchar(1) DEFAULT NULL,
  `shop_showspecialpackage_note` varchar(1) DEFAULT NULL,
  `shop_report_month` int(11) DEFAULT NULL,
  `shop_register_show_photo` varchar(1) DEFAULT NULL,
  `shop_channel_id` varchar(100) DEFAULT NULL,
  `shop_channel_secret` varchar(100) DEFAULT NULL,
  `shop_channel_access_token` varchar(300) DEFAULT NULL,
  `shop_notsentannounce` varchar(1) DEFAULT NULL,
  `shop_move` varchar(30) DEFAULT NULL,
  `shop_membertime_autorenew` varchar(1) DEFAULT NULL,
  `shop_custommenushopmember` varchar(200) DEFAULT NULL,
  `shop_custommenushopmemberactive` varchar(1) DEFAULT NULL,
  `shop_linelogin_channel_id` varchar(100) DEFAULT NULL,
  `shop_linelogin_channel_secret` varchar(100) DEFAULT NULL,
  `shop_showimage_specialpackage_manual` varchar(1) DEFAULT 'y',
  `shop_giveaway_id` varchar(30) DEFAULT NULL,
  `shop_member_recieve_specialpackage` varchar(1) DEFAULT 'y',
  `shop_pricetopointmax` varchar(11) DEFAULT '50000',
  `shop_yeartype` varchar(2) DEFAULT 'ad',
  `shop_discord_token` varchar(500) DEFAULT NULL,
  `shop_discord_alert` varchar(2) DEFAULT NULL,
  `shop_type` varchar(20) DEFAULT '1001',
  `shop_telegram_token` varchar(100) DEFAULT NULL,
  `shop_telegram_chatid` varchar(100) DEFAULT NULL,
  `shop_telegram_group` varchar(100) DEFAULT NULL,
  `shop_telegram_joined` tinyint(1) DEFAULT 0 COMMENT 'เข้ากลุ่ม Telegram แล้ว = 1',
  `shop_linkbill` varchar(200) DEFAULT NULL COMMENT 'ลิงก์ใบวางบิล',
  `shop_member_show_proof` varchar(1) DEFAULT NULL COMMENT 'แสดงไฟล์หลักฐาน เช่น คะแนน Topup ในประวัติลูกค้า',
  `shop_config` text DEFAULT NULL COMMENT 'เก็บค่าต่างๆของร้าน เพื่อนำไปแสดง กรณีที่ฟิวด์ใดมีการเปลี่ยนค่า ให้มาสั่งอัพเดทด้วยบ ไม่งั้นการแสดงอาจไม่ถูก สั่งอัพเดทใน shop_manage_config.php',
  `shop_affiliate` varchar(1) DEFAULT NULL COMMENT 'แสดงเมนู Affiliate หรือไม่',
  PRIMARY KEY (`shop_id`)
) ENGINE=InnoDB AUTO_INCREMENT=3441543 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `shop_config_json`
--

DROP TABLE IF EXISTS `shop_config_json`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `shop_config_json` (
  `id_shop_config` int(11) NOT NULL AUTO_INCREMENT,
  `shop_id` int(11) NOT NULL,
  `config_data` longtext NOT NULL,
  `setting_data` longtext DEFAULT NULL COMMENT 'เอาไว้เช็คเมื่อกดใช้โปรว่าต้องมีข้อมูลส่วนตัวอะไรบ้างจึงใช้ได้',
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `member_id` int(11) DEFAULT NULL,
  PRIMARY KEY (`id_shop_config`),
  UNIQUE KEY `unique_shop` (`shop_id`),
  KEY `idx_member_id` (`member_id`)
) ENGINE=InnoDB AUTO_INCREMENT=9981 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `shopnews`
--

DROP TABLE IF EXISTS `shopnews`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `shopnews` (
  `shopnews_id` int(11) NOT NULL AUTO_INCREMENT,
  `shopnews_title` varchar(500) NOT NULL,
  `shopnews_detail` longtext DEFAULT NULL,
  `shopnews_photo` varchar(100) DEFAULT NULL,
  `shopnews_datetime` datetime NOT NULL,
  `shop_id` varchar(11) NOT NULL,
  `member_id` varchar(11) DEFAULT NULL,
  `shopnews_pin` varchar(1) DEFAULT NULL,
  PRIMARY KEY (`shopnews_id`)
) ENGINE=InnoDB AUTO_INCREMENT=378 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `smshistory`
--

DROP TABLE IF EXISTS `smshistory`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `smshistory` (
  `smshistory_id` int(11) NOT NULL AUTO_INCREMENT,
  `shop_id` varchar(11) NOT NULL,
  `member_id` varchar(11) NOT NULL,
  `smshistory_text` mediumtext NOT NULL,
  `smshistory_datetime` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`smshistory_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `smtpuse`
--

DROP TABLE IF EXISTS `smtpuse`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `smtpuse` (
  `smtpuse_id` int(11) NOT NULL AUTO_INCREMENT,
  `smtpuse_email` varchar(100) DEFAULT NULL,
  `smtpuse_datetime` timestamp NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`smtpuse_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `superadmin`
--

DROP TABLE IF EXISTS `superadmin`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `superadmin` (
  `superadmin_id` int(11) NOT NULL AUTO_INCREMENT,
  `line_id` varchar(100) DEFAULT NULL,
  `gsuitemail` varchar(100) DEFAULT NULL,
  `member_id` varchar(100) DEFAULT NULL,
  `superadmin_name` varchar(100) DEFAULT NULL,
  `superadmintype_id` varchar(11) DEFAULT NULL,
  `superadmin_quota` varchar(11) DEFAULT NULL,
  `manager_id` varchar(40) DEFAULT NULL,
  `superadmin_notshowshopreport` varchar(1) DEFAULT NULL,
  PRIMARY KEY (`superadmin_id`)
) ENGINE=InnoDB AUTO_INCREMENT=41 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `superadmintype`
--

DROP TABLE IF EXISTS `superadmintype`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `superadmintype` (
  `superadmintype_id` int(11) NOT NULL AUTO_INCREMENT,
  `superadmintype_name` varchar(100) DEFAULT NULL,
  PRIMARY KEY (`superadmintype_id`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `test`
--

DROP TABLE IF EXISTS `test`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `test` (
  `a` text DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `timezone`
--

DROP TABLE IF EXISTS `timezone`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `timezone` (
  `timezone_id` int(11) NOT NULL AUTO_INCREMENT,
  `timezone_name` varchar(300) DEFAULT NULL,
  PRIMARY KEY (`timezone_id`)
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `topupmoney`
--

DROP TABLE IF EXISTS `topupmoney`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `topupmoney` (
  `topupmoney_id` int(11) NOT NULL AUTO_INCREMENT,
  `member_id` varchar(11) DEFAULT NULL,
  `topupmoney_amount` int(11) DEFAULT NULL,
  `topupmoney_balance` int(11) DEFAULT NULL,
  `topupmoney_expire` date DEFAULT NULL,
  `topupmoney_datetime` datetime DEFAULT NULL,
  `topupmoney_proof` varchar(300) DEFAULT NULL,
  `topupmoney_note` varchar(500) DEFAULT NULL,
  `admin_id` varchar(11) DEFAULT NULL,
  `topupmoney_notcancel` varchar(1) DEFAULT NULL,
  `wallet_id` varchar(11) DEFAULT NULL,
  PRIMARY KEY (`topupmoney_id`),
  KEY `member_id` (`member_id`),
  KEY `topupmoney_expire` (`topupmoney_expire`)
) ENGINE=InnoDB AUTO_INCREMENT=189397 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `topupmoneyhistory`
--

DROP TABLE IF EXISTS `topupmoneyhistory`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `topupmoneyhistory` (
  `topupmoneyhistory_id` int(11) NOT NULL AUTO_INCREMENT,
  `topupmoney_id` varchar(11) DEFAULT NULL,
  `member_id` varchar(11) DEFAULT NULL,
  `topupmoneyhistory_detail` varchar(100) DEFAULT NULL,
  `topupmoneyhistory_amount` int(11) DEFAULT NULL,
  `topupmoneyhistory_expire` date DEFAULT NULL,
  `topupmoneyhistory_balance` varchar(11) DEFAULT NULL,
  `topupmoneyhistory_datetime` datetime DEFAULT NULL,
  `topupmoneyhistory_note` varchar(500) DEFAULT NULL,
  `admin_id` varchar(11) DEFAULT NULL,
  `topupmoneytype_id` varchar(11) DEFAULT NULL,
  `wallet_id` varchar(11) DEFAULT NULL,
  `wallet_name` varchar(200) DEFAULT NULL,
  `topupmoneyhistory_proof` varchar(200) DEFAULT NULL,
  PRIMARY KEY (`topupmoneyhistory_id`)
) ENGINE=InnoDB AUTO_INCREMENT=444446 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `topupmoneytype`
--

DROP TABLE IF EXISTS `topupmoneytype`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `topupmoneytype` (
  `topupmoneytype_id` int(11) NOT NULL AUTO_INCREMENT,
  `topupmoneytype_name` varchar(100) DEFAULT NULL,
  PRIMARY KEY (`topupmoneytype_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `wallet`
--

DROP TABLE IF EXISTS `wallet`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `wallet` (
  `wallet_id` int(11) NOT NULL AUTO_INCREMENT,
  `member_id` varchar(11) DEFAULT NULL,
  `wallet_name` varchar(200) DEFAULT NULL,
  `wallet_icon` varchar(200) DEFAULT NULL,
  `wallet_active` varchar(1) DEFAULT NULL,
  PRIMARY KEY (`wallet_id`),
  KEY `wallet_id` (`wallet_id`),
  KEY `member_id` (`member_id`)
) ENGINE=InnoDB AUTO_INCREMENT=8206610 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*M!100616 SET NOTE_VERBOSITY=@OLD_NOTE_VERBOSITY */;

-- Dump completed on 2026-06-18 11:12:28
