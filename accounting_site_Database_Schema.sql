-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: localhost
-- Generation Time: Dec 21, 2026 at 12:52 PM
-- Server version: 10.4.32-MariaDB
-- PHP Version: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `accounting_site`
--

-- --------------------------------------------------------

--
-- Table structure for table `admin_profiles`
--

CREATE TABLE `admin_profiles` (
  `id` int(11) NOT NULL,
  `user_identifier` varchar(150) NOT NULL,
  `phone` varchar(30) DEFAULT '',
  `address` text DEFAULT NULL,
  `designation` varchar(120) DEFAULT 'Managing Partner & Admin',
  `bio` text DEFAULT NULL,
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `admin_profiles`
--

INSERT INTO `admin_profiles` (`id`, `user_identifier`, `phone`, `address`, `designation`, `bio`, `updated_at`) VALUES
(1, 'Karunesh.cma@gmail.com', '+917209749002', 'Flat no. 403 rps more malti kunj near rp', 'Managing Partner & Admin', '', '2026-11-27 09:52:23');

-- --------------------------------------------------------

--
-- Table structure for table `admin_schedules`
--

CREATE TABLE `admin_schedules` (
  `id` int(11) NOT NULL,
  `title` varchar(255) NOT NULL,
  `task_date` date NOT NULL,
  `task_time` time NOT NULL,
  `category` varchar(50) DEFAULT 'General',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `attendance`
--

CREATE TABLE `attendance` (
  `id` int(11) NOT NULL,
  `email` varchar(255) NOT NULL,
  `log_date` date NOT NULL,
  `login_time` time NOT NULL,
  `logout_time` time DEFAULT NULL,
  `status` varchar(50) DEFAULT 'Present'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `attendance`
--

INSERT INTO `attendance` (`id`, `email`, `log_date`, `login_time`, `logout_time`, `status`) VALUES
(9, 'pulkitkrishna2005@gmail.com', '2026-04-08', '15:02:23', '15:02:25', 'Present'),
(10, 'pulkitkrishna2005@gmail.com', '2026-04-10', '12:11:17', '12:11:19', 'Present'),
(11, 'pulkitkrishna2005@gmail.com', '2026-04-17', '12:48:23', '12:48:26', 'Present'),
(12, 'pulkitkrishna2005@gmail.com', '2026-04-19', '22:42:46', '22:42:51', 'Present'),
(13, 'pulkitkrishna2005@gmail.com', '2026-04-23', '19:32:58', '19:33:01', 'Present'),
(14, 'pulkitkrishna2005@gmail.com', '2026-04-26', '23:37:39', '23:41:28', 'Present'),
(15, 'rahul@gmail.com', '2026-04-26', '23:47:48', '23:47:58', 'Present'),
(16, 'agr.jkrishna@gmail.com', '2026-04-26', '23:48:46', '23:48:49', 'Present'),
(17, 'raju@gmail.com', '2026-04-26', '23:53:02', '23:53:07', 'Present'),
(18, 'pulkitkrishna2005@gmail.com', '2026-04-27', '00:01:48', '00:01:50', 'Present'),
(19, 'raju@gmail.com', '2026-04-27', '00:02:19', '00:02:31', 'Present'),
(20, 'agr.jkrishna@gmail.com', '2026-04-27', '00:58:22', '00:58:25', 'Present'),
(21, 'jitendar@gmail.com', '2026-05-07', '09:55:30', '09:55:34', 'Present'),
(22, 'mohit@gmail.com', '2026-05-07', '10:11:26', '10:17:50', 'Present'),
(23, 'agr.jkrishna@gmail.com', '2026-06-20', '22:34:32', '22:34:37', 'Present'),
(24, 'pulkitkrishna2005@gmail.com', '2026-06-21', '15:01:36', '15:01:38', 'Present'),
(25, 'pulkitkrishna2005@gmail.com', '2026-11-25', '23:44:33', NULL, 'Present'),
(26, 'pulkitkrishna2005@gmail.com', '2026-11-26', '00:07:12', '00:07:16', 'Present');

-- --------------------------------------------------------

--
-- Table structure for table `boards`
--

CREATE TABLE `boards` (
  `id` int(11) NOT NULL,
  `board_name` varchar(100) NOT NULL,
  `board_color` varchar(20) DEFAULT '#0b3c74',
  `board_icon` varchar(50) DEFAULT 'fa-folder'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `boards`
--

INSERT INTO `boards` (`id`, `board_name`, `board_color`, `board_icon`) VALUES
(1, 'GSTR 1', '#fbbf24', 'fa-box-open'),
(2, 'INCOME TAX FILING', '#818cf8', 'fa-file-invoice-dollar'),
(4, 'TDS', '#f87171', 'fa-percent'),
(6, 'Gst Registration', '#1fe5ff', 'fa-folder');

-- --------------------------------------------------------

--
-- Table structure for table `career_applications`
--

CREATE TABLE `career_applications` (
  `id` int(11) NOT NULL,
  `name` varchar(100) DEFAULT NULL,
  `email` varchar(100) DEFAULT NULL,
  `phone` varchar(20) DEFAULT NULL,
  `position` varchar(100) DEFAULT NULL,
  `experience` varchar(50) DEFAULT NULL,
  `resume` varchar(255) DEFAULT NULL,
  `cover_letter` text DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `career_applications`
--

INSERT INTO `career_applications` (`id`, `name`, `email`, `phone`, `position`, `experience`, `resume`, `cover_letter`, `created_at`) VALUES
(2, 'Jayant krishna', 'agr.jkrishna@gmail.com', '9801066182', 'accounatant', '2', '1774456705_student_cv__19_.pdf', 'hello', '2026-03-25 16:38:25');

-- --------------------------------------------------------

--
-- Table structure for table `client_custom_groups`
--

CREATE TABLE `client_custom_groups` (
  `id` int(11) NOT NULL,
  `group_name` varchar(255) NOT NULL,
  `client_ids` text NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `client_documents`
--

CREATE TABLE `client_documents` (
  `id` int(11) NOT NULL,
  `client_id` varchar(50) DEFAULT NULL,
  `doc_category` enum('center','vault') DEFAULT 'center',
  `file_name` varchar(255) DEFAULT NULL,
  `file_path` varchar(255) DEFAULT NULL,
  `upload_date` timestamp NOT NULL DEFAULT current_timestamp(),
  `category` varchar(100) DEFAULT 'Other',
  `assigned_to` varchar(255) DEFAULT NULL,
  `status` varchar(50) DEFAULT 'Assigned',
  `employee_remarks` text DEFAULT NULL,
  `result_file` varchar(255) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `admin_note` text DEFAULT NULL,
  `instruction` text DEFAULT NULL,
  `shared_with_client` tinyint(1) NOT NULL DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `client_documents`
--

INSERT INTO `client_documents` (`id`, `client_id`, `doc_category`, `file_name`, `file_path`, `upload_date`, `category`, `assigned_to`, `status`, `employee_remarks`, `result_file`, `created_at`, `admin_note`, `instruction`, `shared_with_client`) VALUES
(48, '501801', '', 'gst filling — Task Update', NULL, '2026-11-27 18:57:40', 'gst filling', 'pulkitkrishna2005@gmail.com', 'In-Progress', NULL, NULL, '2026-11-27 18:57:40', NULL, 'gst filling document of the company send it', 0),
(49, '501801', 'vault', 'gst filling', NULL, '2026-11-27 18:58:29', 'gst filling', 'pulkitkrishna2005@gmail.com', 'Released', NULL, '1795805909_Attendance_Master_Report_2026-11-25.xlsx', '2026-11-27 18:58:29', NULL, 'gst filling document of the company send it', 1),
(50, '501801', 'vault', 'GST return copy', NULL, '2026-11-27 19:04:49', 'GST return copy', 'Karunesh.cma@gmail.com', 'Released', NULL, '1795806289_client_ChatGPT_Image_Nov_27__2026__12_20_05_PM.png', '2026-11-27 19:04:49', '[Admin Direct Send]: thsi si the docuemnt', 'thsi si the docuemnt', 1),
(51, '501802', 'vault', 'company data', NULL, '2026-11-27 19:19:08', 'company data', 'Karunesh.cma@gmail.com', 'Released', NULL, '1795807148_client_Mars_Curiosity_Rover_Image_Classifier_____Project_Summary.pdf', '2026-11-27 19:19:08', '[Admin Direct Send]: this is the compny data documnent', 'this is the compny data documnent', 1),
(52, '501802', '', 'company data — Task Update', NULL, '2026-11-28 05:12:42', 'company data', 'pulkitkrishna2005@gmail.com', 'In-Progress', NULL, NULL, '2026-11-28 05:12:42', NULL, 'give data', 0),
(53, '501802', 'vault', 'company data', NULL, '2026-11-28 05:13:17', 'company data', 'pulkitkrishna2005@gmail.com', 'Released', NULL, '1795842797_Gemini_Generated_Image_s5k2jps5k2jps5k2.png', '2026-11-28 05:13:17', NULL, 'give data', 1),
(54, '501801', '', 'TDS Return — Task Update', NULL, '2026-11-29 08:42:30', 'TDS Return', 'pulkitkrishna2005@gmail.com', 'In-Progress', NULL, NULL, '2026-11-29 08:42:30', NULL, 'TDS RETURE FILE', 0),
(55, '501801', 'vault', 'TDS Return', NULL, '2026-11-29 08:43:05', 'TDS Return', 'pulkitkrishna2005@gmail.com', 'Released', NULL, '1795943081_Screenshot_2026-10-05_105955.png', '2026-11-29 08:43:05', NULL, 'TDS RETURE FILE', 1),
(56, '501801', '', 'TDS Return — Task Update', NULL, '2026-11-29 09:00:18', 'TDS Return', 'pulkitkrishna2005@gmail.com', 'In-Progress', NULL, NULL, '2026-11-29 09:00:18', NULL, 'g', 0),
(57, '501801', 'vault', 'TDS Return', NULL, '2026-11-29 09:00:40', 'TDS Return', 'pulkitkrishna2005@gmail.com', 'Released', NULL, '1795943072_Screenshot_2026-09-21_193019.png', '2026-11-29 09:00:40', NULL, 'g', 1);

-- --------------------------------------------------------

--
-- Table structure for table `client_files`
--

CREATE TABLE `client_files` (
  `id` int(11) NOT NULL,
  `client_id` varchar(50) DEFAULT NULL,
  `file_name` varchar(255) DEFAULT NULL,
  `file_type` varchar(50) DEFAULT NULL,
  `upload_date` datetime DEFAULT current_timestamp(),
  `file_path` varchar(255) DEFAULT NULL,
  `status` enum('Internal','Released') DEFAULT 'Internal',
  `subfolder` varchar(255) NOT NULL DEFAULT ''
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `client_files`
--

INSERT INTO `client_files` (`id`, `client_id`, `file_name`, `file_type`, `upload_date`, `file_path`, `status`, `subfolder`) VALUES
(32, '501802', 'Pulkit Krishna report.pdf', 'GST', '2026-06-28 13:43:13', '../storage/clients/501802/1782634393_Pulkit Krishna report.pdf', 'Internal', ''),
(34, '501802', '1[2].docx', 'invice', '2026-06-28 15:13:20', '../storage/clients/501802/1782639800_1[2].docx', 'Internal', ''),
(35, '501802', 'College-Authorization-letter-SIH2025_Team_1_cse_4th_sem_1[1].docx', 'PAN', '2026-06-28 15:22:03', '../storage/clients/501802/1782640323_College-Authorization-letter-SIH2025_Team_1_cse_4th_sem_1[1].docx', 'Internal', ''),
(36, '501806', 'Screenshot 2026-06-27 204617.png', 'PAN', '2026-06-28 15:42:41', '../storage/clients/501806/1782641561_Screenshot 2026-06-27 204617.png', 'Released', ''),
(37, '501804', 'Screenshot 2026-06-27 220114.png', 'ITR', '2026-06-28 15:54:16', '../storage/clients/501804/1782642256_Screenshot 2026-06-27 220114.png', 'Internal', ''),
(38, '501803', 'Screenshot 2026-06-27 204617.png', 'License', '2026-06-28 15:58:29', '../storage/clients/501803/1782642509_Screenshot 2026-06-27 204617.png', 'Released', ''),
(39, '501801', 'CLIENT MASTER (2).csv', 'GST', '2026-12-13 20:44:28', '../storage/clients/501801/1797174868_CLIENT MASTER (2).csv', 'Internal', ''),
(41, '501801', 'documents_compressed.pdf', 'GST', '2026-12-13 20:55:36', '../storage/clients/501801/ITR-2025-26/1797175536_documents_compressed.pdf', 'Released', 'ITR-2025-26'),
(42, '501801', 'LIST OF THE EQUIPMENTS.pdf', 'gst 2025', '2026-12-13 20:56:16', '../storage/clients/501801/GST-2025-26/1797175576_LIST OF THE EQUIPMENTS.pdf', 'Internal', 'GST-2025-26');

-- --------------------------------------------------------

--
-- Table structure for table `client_profiles`
--

CREATE TABLE `client_profiles` (
  `id` int(11) NOT NULL,
  `client_id` varchar(50) DEFAULT NULL,
  `company_name` varchar(255) DEFAULT NULL,
  `owner_name` varchar(255) DEFAULT NULL,
  `phone` varchar(20) DEFAULT NULL,
  `business_email` varchar(100) DEFAULT NULL,
  `gst_no` varchar(20) DEFAULT NULL,
  `pan_no` varchar(20) DEFAULT NULL,
  `tan_no` varchar(10) DEFAULT NULL,
  `cin_no` varchar(21) DEFAULT NULL,
  `address` text DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `profile_pic` varchar(255) DEFAULT 'default-company.png',
  `business_nature` varchar(150) DEFAULT NULL,
  `aadhaar_no` varchar(20) DEFAULT NULL,
  `task_asked` text DEFAULT NULL,
  `custom_fields` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`custom_fields`))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `client_profiles`
--

INSERT INTO `client_profiles` (`id`, `client_id`, `company_name`, `owner_name`, `phone`, `business_email`, `gst_no`, `pan_no`, `tan_no`, `cin_no`, `address`, `created_at`, `profile_pic`, `business_nature`, `aadhaar_no`, `task_asked`, `custom_fields`) VALUES
(1, '501801', 'SHREE KRISHNA ENTERPRISES', 'Jayant krishna', '9801066182', '', '', '', '', '', '', '2026-10-17 09:44:23', 'default-company.png', '', '', 'company incoporation, gst', '[]'),
(2, '501802', 'yashu enterprises', 'YASHASAWI KRISHNA', '07209749002', 'yashasawai@gmail.com', '10CBGPK2675C1Z5', '12345', '', '', 'Flat no. 403 rps more malti kunj near rp', '2026-11-25 17:13:54', 'default-company.png', '', '', 'company incoporation', '[]'),
(3, '501803', 'Manav Digital Enterprises', 'ayush kumar', '07209749002', '', '', '', '', '', '', '2026-12-13 15:37:48', 'default-company.png', '', '', '', '[]');

-- --------------------------------------------------------

--
-- Table structure for table `client_subfolders`
--

CREATE TABLE `client_subfolders` (
  `id` int(11) NOT NULL,
  `client_id` varchar(50) NOT NULL,
  `folder_name` varchar(255) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `client_subfolders`
--

INSERT INTO `client_subfolders` (`id`, `client_id`, `folder_name`, `created_at`) VALUES
(1, '501801', 'ITR-2025-26', '2026-12-13 15:17:37'),
(4, '501801', 'GST-2025-26', '2026-12-13 15:24:01'),
(6, '501801', 'msme', '2026-12-13 15:25:50'),
(8, '501801', 'FOLDER 1', '2026-12-13 15:30:13'),
(9, '501802', 'GST-2025-2026', '2026-12-13 15:30:46');

-- --------------------------------------------------------

--
-- Table structure for table `contact_leads`
--

CREATE TABLE `contact_leads` (
  `id` int(11) NOT NULL,
  `full_name` varchar(100) NOT NULL,
  `email` varchar(100) NOT NULL,
  `query_message` text NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `contact_messages`
--

CREATE TABLE `contact_messages` (
  `id` int(11) NOT NULL,
  `name` varchar(100) NOT NULL,
  `email` varchar(100) NOT NULL,
  `subject` varchar(150) NOT NULL,
  `message` text NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `contact_messages`
--

INSERT INTO `contact_messages` (`id`, `name`, `email`, `subject`, `message`, `created_at`) VALUES
(1, 'pulkit krishna', 'pulkitkrishna2005@gmail.com', 'need internhsip', 'hello', '2026-03-19 12:21:10'),
(2, 'Jayant krishna', 'agr.jkrishna@gmail.com', 'servces required', 'company registartion', '2026-03-25 14:30:18'),
(3, 'rahul singh', 'agr.jkrishna@gmail.com', 'need internhsip', 'need internship[', '2026-11-25 14:37:40');

-- --------------------------------------------------------

--
-- Table structure for table `darpan_clients`
--

CREATE TABLE `darpan_clients` (
  `id` int(11) NOT NULL,
  `org_name` varchar(255) NOT NULL,
  `pan` varchar(20) DEFAULT '',
  `mobile` varchar(25) DEFAULT '',
  `email` varchar(150) DEFAULT '',
  `portal_user_id` varchar(100) DEFAULT '',
  `portal_password` varchar(255) DEFAULT '',
  `reg_no` varchar(100) DEFAULT '',
  `remarks` text DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `darpan_clients`
--

INSERT INTO `darpan_clients` (`id`, `org_name`, `pan`, `mobile`, `email`, `portal_user_id`, `portal_password`, `reg_no`, `remarks`, `created_at`, `updated_at`) VALUES
(1, 'Gurudev Foundation', '', '7739066731', 'devendrakumarsingh100@gmail.com', 'AAETG4131A', 'Guru@1988', '', '', '2026-12-14 09:39:24', '2026-12-14 09:39:24'),
(2, 'Pradyuman Education and Charitable Trust', '', '', '', '', '', '', '', '2026-12-14 09:39:24', '2026-12-14 09:39:24'),
(3, 'SATYA SHANTI EDUCATIONAL AND CHARITABLE TRUST', 'ABDTS0739C', '7079154555', 'sanjeevlal1964@gmail.com', 'ABDTS0739C', 'Satya@0739', 'BR/2025/0489316', '', '2026-12-14 09:39:24', '2026-12-14 09:39:24');

-- --------------------------------------------------------

--
-- Table structure for table `dsc_register`
--

CREATE TABLE `dsc_register` (
  `id` int(11) NOT NULL,
  `dsc_no` varchar(100) NOT NULL,
  `client_name` varchar(255) NOT NULL,
  `color` varchar(50) DEFAULT NULL,
  `expiry_date` date NOT NULL,
  `box_no` varchar(50) DEFAULT NULL,
  `status` enum('In','Out') DEFAULT 'In',
  `phone_no` varchar(20) DEFAULT NULL,
  `remarks` text DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `dsc_register`
--

INSERT INTO `dsc_register` (`id`, `dsc_no`, `client_name`, `color`, `expiry_date`, `box_no`, `status`, `phone_no`, `remarks`, `created_at`) VALUES
(6, '12345678', 'rahul umar', 'red', '2026-11-27', 'Box-A1', 'In', '9801066182', 'dsc', '2026-11-25 14:39:08');

-- --------------------------------------------------------

--
-- Table structure for table `employee_profiles`
--

CREATE TABLE `employee_profiles` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `first_name` varchar(100) DEFAULT NULL,
  `last_name` varchar(100) DEFAULT NULL,
  `phone` varchar(20) DEFAULT NULL,
  `dob` date DEFAULT NULL,
  `aadhaar_no` varchar(20) DEFAULT NULL,
  `aadhaar_photo` varchar(255) DEFAULT NULL,
  `pan_no` varchar(20) DEFAULT NULL,
  `pan_photo` varchar(255) DEFAULT NULL,
  `marksheet_10` varchar(255) DEFAULT NULL,
  `marksheet_12` varchar(255) DEFAULT NULL,
  `emergency_contact` varchar(20) DEFAULT NULL,
  `address` text DEFAULT NULL,
  `date_of_joining` date DEFAULT NULL,
  `profile_pic` varchar(255) DEFAULT 'default-avatar.png',
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `is_locked` tinyint(1) DEFAULT 0,
  `firm_reg_no` varchar(100) DEFAULT NULL,
  `prof_qualification` varchar(255) DEFAULT NULL,
  `prof_doc_path` varchar(255) DEFAULT NULL,
  `tenure_start` date DEFAULT NULL,
  `tenure_end` date DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `employee_profiles`
--

INSERT INTO `employee_profiles` (`id`, `user_id`, `first_name`, `last_name`, `phone`, `dob`, `aadhaar_no`, `aadhaar_photo`, `pan_no`, `pan_photo`, `marksheet_10`, `marksheet_12`, `emergency_contact`, `address`, `date_of_joining`, `profile_pic`, `updated_at`, `is_locked`, `firm_reg_no`, `prof_qualification`, `prof_doc_path`, `tenure_start`, `tenure_end`) VALUES
(1, 2, 'pulkit', 'krishna', '9801066182', '2026-03-29', 'y4y258y25y25', 'aadhaar_2_1783151407.png', '12345', 'pan_doc_2_1783151407.png', 'm10_2_1783151407.png', 'm12_2_1783151407.png', '7209749002', 'abc', '2026-03-21', 'avatar_2_1795631778.png', '2026-11-25 19:28:05', 1, '2310567', 'CA', '', '2026-07-14', NULL),
(2, 40, 'Jayant', 'agrawal', '7209749002', '2026-04-21', '123456789234', 'aadhaar_40_1782148481.png', 'BKWPK799876G', 'pan_doc_40_1782148481.png', 'm10_40_1782148481.png', 'm12_40_1782148481.png', '7209749002', 'Flat no. 403 rps more malti kunj near rps law college ram raj path', '2026-05-02', 'avatar_40_1782148495.png', '2026-10-15 16:28:32', 1, '2310579', 'CA', 'prof_deg_40_1782148507.png', '2026-01-07', '2026-10-13'),
(4, 42, 'raju', 'kumar', '8709640939', '2026-05-08', 'y4y258y25y25', 'aadhaar_42_1777227866.png', 'CBGPK2675C', 'pan_doc_42_1778129396.png', 'm10_42_1778129396.png', 'm12_42_1778129396.png', '7209749002', 'Flat no. 403 rps more malti kunj near rps law college ram raj path', '2026-04-26', 'avatar_42_1777227866.png', '2026-06-22 17:15:53', 1, NULL, NULL, NULL, NULL, NULL),
(5, 48, 'Mohit', 'sharma', '90655 56918', '2026-05-07', '123456789234', 'aadhaar_48_1778129261.png', 'CBGPK2675C', 'pan_doc_48_1778129261.png', 'm10_48_1778129261.png', 'm12_48_1778129261.png', '7209749002', 'Flat no. 403 rps more malti kunj near rps law college ram raj path', '2026-05-07', 'default-avatar.png', '2026-11-25 16:52:18', 1, NULL, NULL, NULL, '2026-03-10', '2026-11-23');

-- --------------------------------------------------------

--
-- Table structure for table `gem_portal_clients`
--

CREATE TABLE `gem_portal_clients` (
  `id` int(11) NOT NULL,
  `org_name` varchar(255) NOT NULL DEFAULT '',
  `gem_id` varchar(190) NOT NULL DEFAULT '',
  `gem_password` varchar(255) NOT NULL DEFAULT '',
  `remarks` text DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `gem_portal_clients`
--

INSERT INTO `gem_portal_clients` (`id`, `org_name`, `gem_id`, `gem_password`, `remarks`, `created_at`, `updated_at`) VALUES
(3, 'SAMRIDDHI ENGINEERING & INFRATECH', 'Samriddhi_001', 'Neptune#2021', '', '2026-12-14 09:59:04', '2026-12-14 09:59:04'),
(4, 'BALCHANDRA ENTERPRISES', 'BALCHANDRA', 'Manish$2021', '', '2026-12-14 09:59:04', '2026-12-14 09:59:04'),
(5, 'NIRKAYA PRIVATE LIMITED', 'NIRKAYA', 'Nir@2021', '', '2026-12-14 09:59:04', '2026-12-14 09:59:04'),
(6, 'SWADHA ENTERPTISES', 'Swadha_01', 'Devmani@2024', '', '2026-12-14 09:59:04', '2026-12-14 09:59:04'),
(7, 'PRADYUMAN ENTERPRISES', 'kumarpradyuman847@gmail.com', 'Airport@612', '', '2026-12-14 09:59:04', '2026-12-14 09:59:04'),
(8, 'KKANDASSOCIATES', 'KKANDASSOCIATES', 'Mandideep@123456', '', '2026-12-14 09:59:04', '2026-12-14 09:59:04'),
(9, '', 'balmikiprasad.00123@gmail.com', 'Raman@123', '', '2026-12-14 09:59:04', '2026-12-14 09:59:04'),
(10, 'Shanvi Tour', 'sk8926337@gmail.com', 'Travels@2050', '', '2026-12-14 09:59:04', '2026-12-14 09:59:04');

-- --------------------------------------------------------

--
-- Table structure for table `gst_client_records`
--

CREATE TABLE `gst_client_records` (
  `id` int(11) NOT NULL,
  `record_code` varchar(32) DEFAULT NULL,
  `return_ay` varchar(20) NOT NULL DEFAULT '2026-27',
  `sl_no` varchar(32) DEFAULT NULL,
  `client_name` varchar(255) NOT NULL DEFAULT '',
  `trade_name` varchar(255) NOT NULL DEFAULT '',
  `appl_date` varchar(100) NOT NULL DEFAULT '',
  `trn_no` varchar(100) NOT NULL DEFAULT '',
  `arn_no` varchar(100) NOT NULL DEFAULT '',
  `email_id` varchar(255) NOT NULL DEFAULT '',
  `mobile_no` varchar(50) NOT NULL DEFAULT '',
  `gstin` varchar(32) NOT NULL DEFAULT '',
  `gst_type` varchar(100) NOT NULL DEFAULT '',
  `app_14a` varchar(100) NOT NULL DEFAULT '',
  `portal_id` varchar(150) NOT NULL DEFAULT '',
  `portal_password` varchar(255) NOT NULL DEFAULT '',
  `eway_bill` varchar(150) NOT NULL DEFAULT '',
  `password_2` varchar(255) NOT NULL DEFAULT '',
  `notes_remarks` text DEFAULT NULL,
  `created_by` varchar(255) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `gst_client_records`
--

INSERT INTO `gst_client_records` (`id`, `record_code`, `return_ay`, `sl_no`, `client_name`, `trade_name`, `appl_date`, `trn_no`, `arn_no`, `email_id`, `mobile_no`, `gstin`, `gst_type`, `app_14a`, `portal_id`, `portal_password`, `eway_bill`, `password_2`, `notes_remarks`, `created_by`, `created_at`, `updated_at`) VALUES
(1, NULL, '2026-27', '1', 'RAJ KUMAR TIWARI', 'DHARAMRAAZ CONSTRUCTION', '', '', '', 'raj.archon@gmail.com', '8298589171', '10AKNPT6419R1ZF', 'REGULAR', '', 'Dharamraaz_cons', 'Hunk$2024', 'Neptune_1', 'Neptune#2014', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(2, NULL, '2026-27', '2', 'PRAMOD KUMAR TIWARI', 'AAKASH SECURITY FORCE', '', '', '', 'pktiwary1@gmail.com', '9835671007', '10AFYPT2643D1ZE', 'REGULAR', '', 'akash1_00', 'Akash@789', '', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(3, NULL, '2026-27', '3', 'PRAMOD KUMAR TIWARI', 'LAXMI TRAVEL AGENCY', '', '', '', 'pktiwary1@gmail.com', '9835671007', '10AFYPT2643D2ZD', 'REGULAR', '', 'laxmi1_001', 'Hunk@1999', '', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(4, NULL, '2026-27', '4', 'MANOJ KUMAR TIWARI', 'ABHIMANYU ENTERPRISES', '', '101800019645TRN', '', 'karunesh.hcdsh@gmail.com', '9097047484', '10ANZPT6450D1ZR', 'REGULAR', '', 'Neptune_02', 'Neptune#2027', '', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(5, NULL, '2026-27', '5', 'VINEET KUMAR', 'VMS ENTERPRISES', '', '101800055437TRN', '', 'neptune.gst@gmail.com', '9955656837', '10BWHPK1902K1ZX', 'REGULAR', '', 'Neptune_04', 'Ram@1950', '', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(6, NULL, '2026-27', '6', 'ALOK KUMAR TIWARI', 'M/S SHREYA ENTERPRISES', '', '101800084841TRN', '', 'neptune.gst@gmail.com', '9031000514', '10BAMPT5597E1ZE', 'REGULAR', '', 'Neptunegst_09', 'Hunk$%1999', '', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(7, NULL, '2026-27', '7', 'DIGVIJAY KUMAR', 'R.D ENTERPRISES', '', '', '', 'digvijaykumar40@gmail.com', '7903099304', '10AGYPC4309E1ZS', 'REGULAR', '', 'R.D_enterprises', 'Hunter@2023', '', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(8, NULL, '2026-27', '8', '0', 'ADBIOCARE', '', '101800122979TRN', '', 'neptune.gst@gmail.com', '9431074324', '10AODPK4943F1ZE', 'REGULAR', '', 'CMAPHARMA_2018', 'Ajit*1981', 'Ajit*1981', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(9, NULL, '2026-27', '9', 'VICKY KUMAR', 'TIVRA ENTERPRISES', '', '101800134017TRN', 'AA100720002241D', 'neptune.gst@gmail.com', '8789668805', '10DSBPK3080E1ZD', 'REGULAR', '', 'CMATIVRA_18', 'Hunk@1987', '', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(10, NULL, '2026-27', '10', 'ABHAY KUMAR', 'SAI MEDICO', '', '101900004785TRN', '', 'abhaykr260@gmail.com', '9431002643', '10AVIPK1698K1ZE', 'REGULAR', '', 'Neptunegst_34', 'Game#2023', '', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(11, NULL, '2026-27', '11', 'RESHMA KUMARI', 'BHAGYAMANI TRADERS', '', '101800187925TRN', '', 'tradersbhagyamani@gmail.com', '7061054034', '10FVYPK3224E1ZO', 'REGULAR', '', 'Neptunegst_38', 'Hunk@2001', '', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(12, NULL, '2026-27', '12', 'ANDHI SAH', 'SHANTI SUHAG CENTER', '', '101900077878TRN', '', 'neptune.gst@gmail.com', '9576383380', '10EGRPS7462F1Z1', 'REGULAR', '', 'Perfume_93', 'Perfume#2025', 'shantitraders1965@yahoo.com', 'Bindan@1992', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(13, NULL, '2026-27', '13', 'PYZER MEDIJOURNEY PRIVATE LIMITED', 'PYZER MEDIJOURNEY PRIVATE LIMITED', '', '', '', 'pyzermedijourney@gmail.com', '9334836433', '10AAKCP1728M1ZE', 'REGULAR', '', 'Pyzer_123', 'Game#1993', 'Game#1993', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(14, NULL, '2026-27', '14', 'TNN INFRAS', 'TNN INFRASTRUCTURE PRIVATE LIMITED', '', '', 'AA1010220060793', '', '8210236004', '10AAHCT2277L1Z9', 'REGULAR', '', 'tnn_ifrast', 'Mishra@2023', '', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(15, NULL, '2026-27', '15', 'VANDANA KUMARI', 'JAI SAI ENTERPRISES', '', '101900131735TRN', 'AA101019019025Y', '', '', '10FSTPK1302M1ZR', 'REGULAR', '', 'Neptune_60', 'Hunk@2000', '', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(16, NULL, '2026-27', '16', 'PREETI TRIPATHI', 'TAKSHAK ENTERPRISES', '', '', '', '', '', '10AMLPM0456F2ZF', 'REGULAR', '', 'Takshak.1', '', '', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(17, NULL, '2026-27', '17', 'PRABHAKAR KUMAR', 'MAA VAISHNO TRADERS', '', '', 'AA1004210343714', 'maavaishnao2021@gmail.com', '', '10BMVPK9154P1Z9', 'REGULAR', '', 'gtspkumar', 'Hunter^1993', 'Hunter^1993', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(18, NULL, '2026-27', '18', 'AADITYA KUMAR', 'AADITYA ENTERPRISES', '', '', '', '', '9031862638', '10BDFPK7957K1ZB', 'REGULAR', '', 'additya.2005', 'Game#2023', '', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(19, NULL, '2026-27', '19', 'AVANISH KUMAR', 'BALCHANDRA ENTERPRISES', '', '102000186877TRN', 'AA1010200411891', 'manyadavk19@gmail.com', '9472979464', '10IDMPK4771D1ZM', 'REGULAR', '', 'Avanish_20', 'Hunter#1993', 'Manish&2025', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(20, NULL, '2026-27', '20', 'NEW AKASH SECURITY FORCE', 'NEW AKASH SECURITY FORCE', '', '102000189666TRN', 'AA101120028915V', 'nasfpatna@gmail.com', '7004216757', '10AAHCN0171F1Z3', 'REGULAR', '', 'Nasf_001', 'Neptune#789', '', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(21, NULL, '2026-27', '21', 'AJAY KUMAR SINGH', 'KANHA MOTORS', '', '102000219356TRN', 'AA1012200264527', 'neptune.gst@gmail.com', '9798753171', '10DYAPS1707P1ZD', 'REGULAR', '', 'Kanha_71', 'Ajay@1234', '', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(22, NULL, '2026-27', '22', 'RAJIVA KAMAL PRASAD', 'S R TRADERS', '', '102100007657TRN', 'AA100121016647X', 'rajivakamal1966@gmail.com', '9472210362', '10AKVPP5536D1Z4', 'REGULAR', '', 'Brajeshvirat_21', 'Rajiv#2022', 'Kamal_21', 'Rajiv#2021', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(23, NULL, '2026-27', '23', 'BASHISHTHA PRASAD', 'EXPRESS ENTERPRISES', '', '', '', 'bashishthaprasad2202@gmail.com', '9304499206', '10BUXPP0581K1Z7', 'REGULAR', '', 'express_1920', 'Hunk@1234', '', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(24, NULL, '2026-27', '24', 'RAHUL KUMAR', 'SWASTIK CONSTRUCTION', '', '', '', '10bxnpk3426m2zd', '8553969118', '10BXNPK3426M2ZD', 'REGULAR', '', 'SHIVANGIINFRATE', 'Hunter@2025', '', '10CNGPS4420K1Z4', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(25, NULL, '2026-27', '25', 'SONI PATEL', 'SONI ENTERPRISES', '', '', '', 'sonipatel.patel@gmail.com', '7739469940', '10BNOPP7731H1ZV', 'REGULAR', '', 'sonipatel_10', 'Soni@123456', '', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(26, NULL, '2026-27', '26', 'HARSH HILARIAN SAH', 'SAMRIDDHI ENGINEERING & INFRATECH', '', '102100053601TRN', 'AA100321007944U', 'harsh.sah@gmail.com', '8285830091', '10BLXPS6923B1ZZ', 'REGULAR', '', 'Blxps6923b.', 'Harsh@6924', 'Harsh_6923', 'Harsh@6923', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(27, NULL, '2026-27', '27', 'NAVNEET KUMAR (PROP)', 'MANAV DIGITAL ENTERPRISES', '', '', '', 'manavdigitalpatna@gmail.com', '8252261511', '10BKWPK7996Q1ZW', 'REGULAR', '', 'Manavdigital', '', '', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(28, NULL, '2026-27', '28', 'PRADYUMAN KUMAR', 'PRADYUMAN ENTERPRISES', '', '', '', '', '', '10GKPPK0161K1Z7', 'REGULAR', '', 'pradyuman_654', 'Prady%2047', '', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(29, NULL, '2026-27', '29', 'MAMTA DEVI', 'HARI OM ENTERPRISES', '', '062100064835TRN', 'AA060621001773M', 'hariom2021enterprises@gmail.com', '9717293747', '06ESFPD5283M1ZE', 'REGULAR', '', 'Omhari_007', 'Hunter#2023', 'Hari_01', 'Mamta@2023', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(30, NULL, '2026-27', '30', 'NIKHIL KUMAR', 'NIRKAYA PRIVATE LIMITED', '', '102100325906TRN', 'AA1001220078505', 'nik.mittra@gmail.com', '9523778897', '10AAHCN6398Q1ZR', 'REGULAR', '', 'NIRKAYA621', 'Nirkaya@2025', 'Nirkaya@2025', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(31, NULL, '2026-27', '31', 'UDAY KUMAR', 'SHRISHANT ENTERPRISES', '', '102100124376TRN', 'AA100621029837F', 'udaykumar44asc@gmail.com', '7654455290', '10CPCPK9997P1Z2', 'REGULAR', '', 'Shri_ent001', 'Hunter#2023', '', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(32, NULL, '2026-27', '32', 'RAUSHAN KUMAR', 'RJ ENTERPRISES', '', '', '', 'rknfbs@gmail.com', '7050003851', '10GPJPK6534P1ZG', 'REGULAR', '', 'RjEnt_001', 'Hunter@2024', '', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(33, NULL, '2026-27', '33', 'SURJEET KUMAR', 'DEV MEDICAL HALL', '', '102100262937TRN', 'AA100921030486L', 'mrsujeet1000@gmail.com', '9471282355', '10BMHPK7777C1Z5', 'REGULAR', '', 'Devmedico_21', 'Hunk#2000', 'Hunk#2000', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(34, NULL, '2026-27', '34', 'AJAY KUMAR', 'PATLIPUTRA AUTOMOBILE', '', '102100312022TRN', 'AA101221007948N', 'patliputraautomobile37@gmail.com', '9334135858', '10CBTPK7915A1ZV', 'REGULAR', '', 'Ajay_7915', 'Game&2025', '', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(35, NULL, '2026-27', '35', 'SUNIL KUMAR SINGH', 'SWADHA ENTERPRISES', '', '102100309840TRN', 'AA101221004353B', 'sunilbhz@rediffmail.com', '9431045261', '10ATUPS6152N1Z1', 'REGULAR', '', 'Dev_muni01', 'Swadha@2022', 'Swadha@2022', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(36, NULL, '2026-27', '36', 'PAPPU YADAV', 'PAPPU YADAV', '', '', '', '', '8541011734', '10ALVPY8925A1ZS', 'REGULAR', '', 'PAPPUY2019', 'Neptune#1989', '', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(37, NULL, '2026-27', '37', 'DHARMENDRA KUMAR', 'MAA VAISHNAVI ENTERPRISES', '', '102200005846TRN', 'AA100122012111O', 'dharmendranchala@gmail.com', '9955863007', '10FOXPK4638L1ZC', 'REGULAR', '', 'Maa_dk01', 'Hunter&1993', 'Dharm@#2023', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(38, NULL, '2026-27', '38', 'MENKA KUMARI', 'THE DREAMS', '', '102200052129TRN', 'AA100322014248Z', 'aaditienterprises147@gmail.com', '7542008745', '10BWMPK7099E1ZD', 'REGULAR', '', 'Drms_2022', 'Hunk#2002', '', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(39, NULL, '2026-27', '39', 'SANJEEV KUMAR', 'SHREE KRISHNA ENTERPRISES', '', '102200048303TRN', 'AA100322014978I', 'sanjeevchaudhary488@gmail.com', '8002661186', '10CBGPK2675C1Z5', 'REGULAR', '', 'Neptunegst_2022', 'Sanjeev#2026', '', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(40, NULL, '2026-27', '40', 'PREETI', 'ASHRAY ENTERPRISES', '', '062200035096TRN', 'AA060322017685F', 'preetigst1998@gmail.com', '8882072065', '06FPHPP6847F1ZG', 'REGULAR', '', 'Neptunegst_89', 'Hunk@2000', '', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(41, NULL, '2026-27', '41', 'ARUN KUMAR', 'GREATER PRADHAN SEVICES', '', '', '', '', '9934909004', '10AUGPK9937N1Z6', 'REGULAR', '', 'gps-2574', 'Hunter#2025', '', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(42, NULL, '2026-27', '42', 'ANSHU KUMARI', 'MANASH TRADERS', '', '102200062160TRN', 'AA100322041416Z', 'manashtraders22@gmail.com', '9472979464', '10LUTPK5898N1ZE', 'REGULAR', '', 'Manash_280322', 'Hunter#2023', '', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(43, NULL, '2026-27', '43', 'DIPTI KUMARI', 'DIVISHA ENTERPRISES', '', '102200115211TRN', 'AA100622033613V', 'deeptigupta9534@gmail.com', '8877577223', '10DYPPK3872N1ZW', 'REGULAR', '', 'Divisha_99', 'Hunter@1994', '', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(44, NULL, '2026-27', '44', 'CHHOTELAL SAHNI', 'CHHOTELAL SAHNI', '', '', '', 'chhotelalsahni5580@gmail.com', '9708241320', '10FPAPS1731E1ZG', 'REGULAR', '', 'Chhotelal5580', 'Brajesh&2020', '', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(45, NULL, '2026-27', '45', 'SIDDHI VINAYAK ENTERPRISES', 'SIDDHI VINAYAK ENTERPRISES', '', '102200160009TRN', 'AA100922001096V', 'crazybablu87@gmail.com', '9123240896', '10AETFS2881J1ZM', 'REGULAR', '', 'Siddhi_0896', 'Hunter@2023', 'Hunter%1993', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(46, NULL, '2026-27', '46', 'NIRKAYA INDUSTRIES PVT LTD', 'NIRKAYA INDUSTRIES PVT LTD', '', '102300044162TRN', 'AA100223048902R', 'info@nirkaya.com', '9523778897', '10AAICN4802C1Z6', 'REGULAR', '', 'Nir_ind23', 'Nirkaya@2025', '', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(47, NULL, '2026-27', '47', 'RENU KUMARI', 'DEEPAK NARAYAN', '', '102200190719TRN', 'AA101022028546W', 'pradhanpriyanshu03@gmail.com', '7519607037', '10BSEPK3516J1Z4', 'REGULAR', '', 'Deepak_3516', 'Deepak#2023', '', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(48, NULL, '2026-27', '48', 'UJJWAL KUMAR GUPTA', 'UNIVERSAL SOLUTIONS', '', '102200200550TRN', 'AA1011220098510', 'universalsolution2022@gmail.com', '9934910832', '10APJPG9587Q2Z4', 'REGULAR', '', 'Univer_87', 'Hunter@2025', 'Hunter@2025', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(49, NULL, '2026-27', '49', 'AMLENDU BHUSHAN', 'AMLENDU BHUSHAN', '', '', '', 'bamlendu@gmail.com', '9006460939', '', 'REGULAR', '', 'AMLENDU_19', 'Gst#2222', '', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(50, NULL, '2026-27', '50', 'VINOD PRASAD PASWAN', 'M/S VINOD ENTERPRISES', '', '102300094567TRN', 'AA100523022773Q', 'vinodpd844506@gmail.com', '8507559449', '10BGCPP9391L1Z1', 'REGULAR', '', 'Vinod_052023', 'Hunk@2000', '', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(51, NULL, '2026-27', '51', 'DEEPAK KUMAR JHA', 'DEEPAK ENTERPRISES', '', '102300025328TRN', 'AA100223003749Q', 'deepak2022ent@gmail.com', '7004089090', '10BEXPJ0296K1Z6', 'REGULAR', '', 'Deep_ak23', 'Hunk$2025', '', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(52, NULL, '2026-27', '52', 'PRADEEP KUMAR CHAUDHARY', 'JAISWAL TRADERS', '', '102300102625TRN.', 'AA100523049487C', 'pradeepchaudhary564@gmail.com', '7004370875', '10BSVPC0107Q1ZS', 'REGULAR', '', 'pradepjas_2023', 'Hunk@2001', '', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(53, NULL, '2026-27', '53', 'RAHUL RANJAN', 'RAHUL RANJAN', '', '102300082799TRN', 'AA100423043747I', 'rahul.ranjan4636@gmail.com', '9709964147', '10CJFPR2412H1ZP', 'REGULAR', '', 'Ranjan_4636', 'Rahul@47', '', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(54, NULL, '2026-27', '54', 'AKIRASHVI INFRA PRIVATE LIMITED', 'AKIRASHVI INFRA PRIVATE LIMITED', '', '092300227536TRN', 'AA090523146708X', 'tiwarianubandh@gmail.com', '9661664200', '09AAYCA5409N1ZU', 'REGULAR', '', 'Akirashvi-manis', 'Anvi@54321', '', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(55, NULL, '2026-27', '55', 'DHARAMRAAZ CONSTRUCTION', 'RAJ KUMAR TIWARI', '', '', '', '', '', '20AKNPT6419R1ZE', 'REGULAR', '', 'Tiwari.raj', 'Hunk%1980', '', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(56, NULL, '2026-27', '56', 'TAKSHAK CONSTRUCTIONSERVICES PVT LTD', 'TAKSHAK CONSTRUCTIONSERVICES PVT LTD', '', '092300332173TRN', 'AA090723113092J', 'vikashtripathi2007@gmail.com', '8188888048', '09AAKCT0443P1ZT', 'REGULAR', '', 'TAKSHAKJULY_23', 'Takshak@2023', '', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(57, NULL, '2026-27', '57', 'PRABHAT KUMAR', 'KAPSWIFT', '', '102300234904TRN', 'AA101223010947Q', 'prabhat.kumar88855@gmail.com', '9955588863', '10AZRPK8957A1ZA', 'REGULAR', '', 'Neptune_76', 'Hunter@170', '', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(58, NULL, '2026-27', '58', 'PRADYUMAN KUMAR?', 'YES GROUP & INDUSTRIES', '', '', '', 'amangstsuvidha@gmail.com', '8340363175', '10GKPPK0161K2Z6', 'REGULAR', '', 'Yushgroup_indus', 'Pradyu@12345', '', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(59, NULL, '2026-27', '59', 'LOVELY KUMARI', 'SHIRISTI ARCHITECTURAL & SURVEY SOLUTIONS', '', '', '', 'amangstsuvidha@gmail.com', '8340363175', '10IVCPK1960C1Z4', 'REGULAR', '', 'lovelypraduman_', 'Aman#123', '', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(60, NULL, '2026-27', '60', 'KAMLENDU KUMAR', 'SONU MEDICO', '', '', '', '', '', '10FVGPK3346P1ZC', 'REGULAR', '', 'Sonumedico_', 'Sonu@56789', '', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(61, NULL, '2026-27', '61', 'KARUNESH KUMAR', 'KARUNESH KUMAR & ASSOCIATES', '8/3/2024', '102400129531TRN', 'AA100824003588E', 'karunesh.cma@outlook.com', '9097047484', '', 'REGULAR', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(62, NULL, '2026-27', '62', 'BHARAT BHUSHAN YADAV', 'MAHAVEER CONSTRUCTION', '8/7/2024', '', 'AA230824008472H', '', '', '', 'REGULAR', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(63, NULL, '2026-27', '63', 'MANTOSH KUMAR', 'M.K TRADING COMPANY', '8/30/2024', '102400147507TRN', 'AA100924017415L', 'mantoshk357@gmail.com', '8603480249', '', 'REGULAR', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(64, NULL, '2026-27', '64', 'BHARAT BHUSHAN YADAV', 'MAHAVEER CONSTRUCTION', '9/2/2024', '232400096600TRN', 'AA230924001134S', 'neptune.gst@gmail.com', '9630092444', '', 'REGULAR', '', 'AA230924001134S', 'FF743958c2@', '', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(65, NULL, '2026-27', '65', 'LOVELY KUMARI', 'MAA MANJU CONSTRUCTION GROUP', '8/30/2024', '102400148249TRN', 'AA100924001583O', 'mmcgroup731@gmail.com', '8340363175', '', 'REGULAR', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(66, NULL, '2026-27', '66', 'RANJAN KUMAR', 'VR TRADERS', '8/30/2024', '182400044420TRN', 'AA1809240008643', 'ranjanprajapati03@gmail.com', '7764086951', '', 'REGULAR', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(67, NULL, '2026-27', '67', 'KARUNESH KUMAR', 'KARUNESH KUMAR & ASSOCIATES', '', '', 'AA100924019432N', 'karunesh.cma@outlook.com', '9097047484', '', '', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(68, NULL, '2026-27', '68', 'MITHILESH KUMAR', 'SSM INFRACON', '', '', '', '', '', '', '', '', 'ssm_infracon', '10abncs6072m1Z@', '', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(69, NULL, '2026-27', '69', 'PATNA FODDIES', 'HIMANSHU BISHT', '', '', 'AA101024049248P', '', '', '', '', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(70, NULL, '2026-27', '70', 'DHARAMRAAZ FOOD INDUSTRIES PVT LTD', 'DHARAMRAAZ FOOD INDUSTRIES PVT LTD', '9/10/2024', '', 'AA100924062344H', '', '', '', '', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(71, NULL, '2026-27', '71', '', '', '', '102500194194TRN', '', '', '', '', '', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(72, NULL, '2026-27', '72', '', '', '', '', '', '', '', '', '', '', 'PM7918_E', 'Wali@890', '', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(73, NULL, '2026-27', '73', 'SANJEEV KUMAR LAL', 'ATULYAA TRAVELS', '13/12/2025', '102500219888TRN', 'AA101225047183T', 'sanjiiblall@gmail.com', '7079154555', '10ABEPL4842J1ZW', 'REGULAR', '', 'ATULYA_13122025', 'ATAtulya@123', '', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(74, NULL, '2026-27', '74', 'NEEL KAMAL JHA', 'UNIVERSUS CHEMISTRY PRIVATE LIMITED', '07/01/2026', '102600005153TRN', 'AA100126019398J', 'universus.chemistry@yahoo.com', '8210080586', '10AADCU9992M1ZQ', '', '', 'Krishnadeo_25', 'Hunter_2025', '', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(75, NULL, '2026-27', '75', 'PAWAN GUPTA', 'SHAMBHAVISAANVI INFRASTRUCTURE PRIVATE LIMITED', '31/12/2025', '102500232949TRN', '', 'mailme.pawangupta@gmail.com', '6204402940', '10ABSCS2687R1ZF', '', '', 'Sambh_vi123', 'Hunk_2025', '', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(76, NULL, '2026-27', '76', 'RANI DEVI', 'NEW JAISWAL TRADING', '29/12/2025', '102500231696TRN', '', 'ranijaisawal1987@gmail.com', '9341844869', '10ARHPD9080F1Z5', '', '', 'Jaiswal_trd1', 'Hunk@2025', '', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(77, NULL, '2026-27', '77', 'MINTU KUMAR', 'LAXMI ALUMINIUM & DOOR HOUSE', '18/12/2025', '102500223710TRN', 'AA101225072559B', 'mintuyadavstm12@gmail.com', '7715058169', '10BYRPR9460D1Z6', '', '', 'Mintukr', 'Hunk@2025', '', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(78, NULL, '2026-27', '78', 'SHANKAR RAY', 'VISHWAKARMA ALMINIUM & GLASS', '18/11/2025', '102500200402TRN', 'AA1011250415502', 'shankarray150389@gmail.com', '8779543688', '10EYWPR0603C2ZO', '', '', 'Shankar_Ray', 'Hunk@1503', '', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(79, NULL, '2026-27', '79', 'BALMIKEE PARSAD', 'M/S JYOTI ENTERPRISES', '19/11/2025', '', 'AA1011250441911', 'balmikip400@gmail.com', '9097028214', '10BEWPP9799C1ZS', '', '', 'Jyoti_9799C', 'Hunk@9799', '', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(80, NULL, '2026-27', '80', 'NAVLESH KUMAR YADAV', 'JAI MATA DI ENTERPRISES AND TRADERS', '13/12/2025', '', '', 'jmdeat@yahoo.com', '9006783626', '10AKOPY1131G1ZD', '', '', 'jmd_13122025', 'Mata@123', '', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(81, NULL, '2026-27', '81', 'PRAGYAAN FOODS PRIVATE LIMITED', 'PRAGYAAN FOODS PRIVATE LIMITED', '26/05/2026', '102600103577TRN', '', '', '9661726284', '', '', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(82, NULL, '2026-27', '82', 'RACHITA KUMARI', 'DIVYAKANHA FASHI0N WORLD', '19/03/2026', '102600058936TRN.', 'AA100326046005X', 'cmatheuntoldstory@gmail.com', '9341711466', '10QGMPK5040J1Z7', 'REGULAR', 'Yes', 'DIVYA_FASION', 'Hunk@2026', '', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(83, NULL, '2026-27', '83', 'RAKESH KUMAR', 'M/S KANISHKA ENTERPRISES', '07/04/2026', '102600072085TRN', 'AA100426012494Q', 'smicky571@gmail.com', '9308114132', '10FMDPK2785Q1ZM', 'REGULAR', 'Yes', 'K_nishka123', 'Hunk@123', '', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(84, NULL, '2026-27', '84', 'JYOTI KUMARI', 'M/S JYOTI ENTERPRISES', '06/05/2026', '102600090024TRN', 'AA100526023932L', 'jyotisharma9939@gmail.com', '8340246620', '10MJGPK8120A1ZQ', 'REGULAR', 'Yes', 'Anil_krSharma', 'Hunter@2026', '', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(85, NULL, '2026-27', '85', 'ARVIND KUMAR', 'M/S AS ENERGY SERVICE', '11/05/2026', '102600093288TRN.', 'AA100526023762M', 'erarvind23@gmail.com', '9131128272', '10FJTPK3098H1ZV', 'REGULAR', 'Yes', 'Arvin_1205', 'Arvind@1205', '', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(86, NULL, '2026-27', '86', 'AMAN KUMAR', 'M/S AMAN KUMAR', '12/05/2026', '102600093930TRN', 'AA100526024540V', 'aman.yadavk1998@gmail.com', '8709356739', '10GZTPK9863H1ZP', 'REGULAR', 'Yes', 'dinesh_9863', 'Hunk@2026', '', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(87, NULL, '2026-27', '87', 'ABDUL KARIM', 'MODERN ELECTRONICA', '', '102600125380TRN', '', 'abdulkarim887733@gmail', '7986674398', '', 'REGULAR', 'Yes', 'Karim.887733', 'K@rim1569', '', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(88, NULL, '2026-27', '88', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(89, NULL, '2026-27', '89', 'DOLLY SINHA', 'NEELVI', '04/07/2026', '102600129371TRN', 'AA100726008463L', 'neelvi.theblingvows@gmail.com', '9279772828', '', 'REGULAR', 'Yes', 'Neel_060725', 'Neel@2025', '', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(90, NULL, '2026-27', '90', 'DOLLY SINHA', 'NEELVI', '', '', '', 'neelvi.theblingvows@gmail.com', '9279772828', '', 'REGULAR', 'Yes', 'Neelvi_09', 'Neelvi@09', '', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(91, NULL, '2026-27', '91', 'SHUSHANT KUMAR', '', '', '', 'AA100726088303D', '', '', '', 'REGULAR', 'Yes', '', '', '', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(92, NULL, '2026-27', '92', 'GRIN METAUX INDUSTRIES PRIVATE LIMITED', 'GRIN METAUX INDUSTRIES PRIVATE LIMITED', '12/08/2026', '102600157310TRN', 'AA100826030954A', 'grinmetaux@gmail.com', '7004401261', '10AANCG2375G1ZS', 'REGULAR', 'No', 'grin2406', 'Grin@25082026', '', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(93, NULL, '2026-27', '93', 'NITU KUMARI MISHRA', 'SHIVNIT', '14/08/2026', '102600159525TRN', '', 'shivamtiwari.79846@gmail.com', '8210774726', '10AKCPT1005A1Z9', 'REGULAR', 'Yes', 'Shivnit_2026', 'Shivnit@2026', '', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(94, NULL, '2026-27', '94', 'PRIYANSHU SAW', 'M/S APEX HARDWARE', '22/08/2026', '102600164850TRN', 'AA100826056425B', 'priyanshusaw770@gmail.com', '7782915888', '10OBNPS2518M1Z3', 'REGULAR', 'Yes', '', '', '', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(95, NULL, '2026-27', '95', 'MANISH KUMAR MODAK', 'M/S APEX POWER', '', '', '', 'manishmodak813@gmail.com', '9973644846', 'GNYPM3097N', 'REGULAR', 'Yes', '', '', '', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(96, NULL, '2026-27', '96', 'SUMIT KUMAR SAH', 'NISHA TRENDS & COLLECTION', '30/08/2026', '102600169179TRN', 'AA100826070866Z', 'sumitsah2056@gmail.com', '8825149866', '10OVVPS5424N1ZL', 'REGULAR', 'Yes', 'Nisha_5424N', 'Nisha@5424', '', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(97, NULL, '2026-27', '97', 'PUJA KUMARI', '10MVFPK0901E1Z6', '30/08/2026', '102600168875TRN', 'AA1008260708742', 'ptrustsolutions01@gmail.com', '8804894402', '10MVFPK0901E1Z6', 'REGULAR', 'Yes', 'PTRUST_0901E', 'Ptrust@0901', '', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(98, NULL, '2026-27', '98', 'DOLLY SINHA', 'NEELVI', '', '092600497192TRN', 'AA090926087029L', 'neelvi.theblingvows@gmail.com', '9279772828', '09DHCPS5898Q2ZY', 'REGULAR', 'No', 'Neelvi_8875', 'Neelvi@8875', '', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(99, NULL, '2026-27', '99', 'MITHLESH KUMAR', 'VAISHNAVI ENTERPRISES', '', '', '', 'vaishnavienterprises140191@gmail.com', '7011763329', '10CNOPK4276P1ZG', 'REGULAR', 'No', 'mvaishnavi91', 'Maa@123456', '', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(100, NULL, '2026-27', '100', '', 'SHREE RAM TRADERS', '17/09/2026', '102600183830TRN', 'AA100926048462B', 'bihar shreeramtraders. @gmail.com', '9507710260', '10EEMPK9513J1ZD', 'REGULAR', 'Yes', 'Srt_3830', 'Srt@3830', '', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(101, NULL, '2026-27', '101', 'JITENDRA KUMAR', 'JITENDRA KUMAR', '', '', '', '', '', '10AHAPK7851Q2Z3', 'REGULAR', 'No', 'KUMAR.JITENDAR', '@Abcdef123', '', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(102, NULL, '2026-27', '102', '', '', '', '', '', '', '', '10QGMPK5040J1Z7', 'REGULAR', 'Yes', '', '', 'Divya_9513J', 'Divya@9513', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(103, NULL, '2026-27', '103', 'GRIN METAUX INDUSTRIES PRIVATE LIMITED', 'GRIN METAUX INDUSTRIES PRIVATE LIMITED', '', '', '', 'grinmetaux@gmail.com', '9110032612', '20AANCG2375G1ZR', 'REGULAR', 'No', 'Green_JH20', 'Green@jh20', '', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(104, NULL, '2026-27', '104', 'SUMAN TIWARI', 'DHARAMRAAZ GRIH UDYOG', '', '102600195775TRN', '', 'sumantiwaridharma@gmail.com', '8298589171', '10JWIPK0912A1Z9', 'REGULAR', 'Yes', 'grih_2026', 'Suman@2026', '', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(105, NULL, '2026-27', '105', 'RAVI KUMAR', 'P:B:R EARTHMOVERS', '11/07/2026', '102600210872TRN', '', 'ravirajop123@gmail.com', '6207969765', '', 'REGULAR', 'Yes', '', '', '', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(106, NULL, '2026-27', '106', 'REYA & ASSOCIATES', 'REYA & ASSOCIATES', '', '102600218666TRN', '', 's.fundsforge@gmail.com', '9430050770', 'ABOFR9240C', '', '', 'REYA_2026', '', '', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31'),
(107, NULL, '2026-27', '107', 'NEWS PARK MEDIA PRIVATE LIMITED', 'NEWS PARK MEDIA PRIVATE LIMITED', '', '102600227371TRN', '', 'newsparkmedia.news@gmail.com', '9189338844', '10AAMCN2502K1ZS', '', 'Yes', 'News.Park', 'News@2026', '', '', '', 'Karunesh Kumar', '2026-12-13 07:09:31', '2026-12-13 07:09:31');

-- --------------------------------------------------------

--
-- Table structure for table `gst_compliance_records`
--

CREATE TABLE `gst_compliance_records` (
  `id` int(11) NOT NULL,
  `record_code` varchar(32) DEFAULT NULL,
  `compliance_month` varchar(7) NOT NULL,
  `s_no` int(11) DEFAULT NULL,
  `client_code` varchar(100) DEFAULT NULL,
  `portal_password` varchar(255) DEFAULT NULL,
  `client_name` varchar(255) NOT NULL,
  `trade_name` varchar(255) DEFAULT NULL,
  `email_id` varchar(255) DEFAULT NULL,
  `mobile_no` varchar(50) DEFAULT NULL,
  `gstin` varchar(30) DEFAULT NULL,
  `d_type` varchar(50) DEFAULT NULL,
  `r_type` varchar(50) DEFAULT NULL,
  `app_14a` varchar(50) DEFAULT NULL,
  `portal_id_2` varchar(150) DEFAULT NULL,
  `password_2` varchar(255) DEFAULT NULL,
  `otp_mail` varchar(255) DEFAULT NULL,
  `gstr3b_status` varchar(100) NOT NULL DEFAULT '',
  `gstr1_status` varchar(100) NOT NULL DEFAULT '',
  `tds_status` varchar(100) NOT NULL DEFAULT '',
  `cmp08_status` varchar(100) NOT NULL DEFAULT '',
  `bill_status` varchar(100) NOT NULL DEFAULT '',
  `created_by` varchar(255) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `gst_compliance_records`
--

INSERT INTO `gst_compliance_records` (`id`, `record_code`, `compliance_month`, `s_no`, `client_code`, `portal_password`, `client_name`, `trade_name`, `email_id`, `mobile_no`, `gstin`, `d_type`, `r_type`, `app_14a`, `portal_id_2`, `password_2`, `otp_mail`, `gstr3b_status`, `gstr1_status`, `tds_status`, `cmp08_status`, `bill_status`, `created_by`, `created_at`, `updated_at`) VALUES
(1, NULL, '2026-10', NULL, 'Client ID', 'Password', 'NAME', 'TRADE NAME', 'EMAIL ID', 'MOBILE NO.', 'GSTIN', 'D. TYPE', 'OTP Mail', '14A App.', 'ID', 'PASSWORD2', 'OTP Mail', 'GSTR3B', 'GSTR1', 'TDS', 'CMP08', 'Bill Status', 'Karunesh Kumar', '2026-12-09 06:14:33', '2026-12-09 06:14:33'),
(2, NULL, '2026-10', 1, '501884', '', 'Raj Kumar Tiwari', 'Dharamraaz Construction', 'raj.archon@gmail.com', '8298589171', '10AKNPT6419R1ZF', 'Regular', 'raj.archon@gmail.com', 'No', 'Dharamraaz_cons', 'Raj@12345', 'raj.archon@gmail.com', '21-11-2026', '21-11-2026', '', '', '', 'Karunesh Kumar', '2026-12-09 06:14:33', '2026-12-09 06:14:33'),
(3, NULL, '2026-10', 2, '501801', '', 'Pramod Kumar Tiwari', 'Aakash Security Force', 'pktiwary1@gmail.com', '9835671007', '10AFYPT2643D1ZE', 'Regular', 'pktiwary1@gmail.com', 'No', 'akash1_00', 'Patna_2026', 'pktiwary1@gmail.com', '', '11-11-2026', '', '', '', 'Karunesh Kumar', '2026-12-09 06:14:33', '2026-12-09 06:14:33'),
(4, NULL, '2026-10', 3, '501883', '', 'Pramod Kumar Tiwari', 'Laxmi Travel Agency', 'pktiwary1@gmail.com', '9835671007', '10AFYPT2643D2ZD', 'Regular', 'pktiwary1@gmail.com', 'No', 'laxmi1_001', 'Patna_2026', 'pktiwary1@gmail.com', '20-11-2026', '11-11-2026', '', '', '', 'Karunesh Kumar', '2026-12-09 06:14:33', '2026-12-09 06:14:33'),
(5, NULL, '2026-10', 4, '501803', '', 'Digvijay Kumar', 'R.D Enterprises', 'digvijaykumar40@gmail.com', '7903099304', '10AGYPC4309E1ZS', 'Regular', 'digvijaykumar40@gmail.com', 'No', 'R.D_enterprises', 'Diggi@890', 'digvijaykumar40@gmail.com', '21-11-2026', '11-11-2026', '', '', '', 'Karunesh Kumar', '2026-12-09 06:14:33', '2026-12-09 06:14:33'),
(6, NULL, '2026-10', 5, '501815', '', 'Ajit Kumar', 'Adbiocare', 'neptune.gst@gmail.com', '9431074324', '10AODPK4943F1ZE', 'Regular', 'neptune.gst@gmail.com', 'No', 'CMAPHARMA_2018', 'Ajit@2031', 'neptune.gst@gmail.com', '', '11-11-2026', '', '', '', 'Karunesh Kumar', '2026-12-09 06:14:33', '2026-12-09 06:14:33'),
(7, NULL, '2026-10', 6, '501816', '', 'Abhay Kumar', 'Sai Medico', 'abhaykr260@gmail.com', '9431002643', '10AVIPK1698K1ZE', 'Regular', 'abhaykr260@gmail.com', 'No', 'Neptunegst_34', 'Gst@2026', 'abhaykr260@gmail.com', '23-11-2026', '23-11-2026', '', '', '', 'Karunesh Kumar', '2026-12-09 06:14:33', '2026-12-09 06:14:33'),
(8, NULL, '2026-10', 7, '501882', '', 'Reshma Kumari', 'Bhagyamani Traders', 'tradersbhagyamani@gmail.com', '7061054034', '10FVYPK3224E1ZO', 'Regular', 'tradersbhagyamani@gmail.com', 'No', 'Neptunegst_38', 'Reshma@890', 'tradersbhagyamani@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 06:14:33', '2026-12-09 06:14:33'),
(9, NULL, '2026-10', 8, '501881', '', 'Pyzer Medijourney Private Limited', 'Pyzer Medijourney Private Limited', 'priyanka2624@gmail.com', '9334836433', '10AAKCP1728M1ZE', 'Regular', 'priyanka2624@gmail.com', 'No', 'Pyzer_123', 'Pyzer@345', 'priyanka2624@gmail.com', '22-11-2026', '11-11-2026', '', '', '', 'Karunesh Kumar', '2026-12-09 06:14:33', '2026-12-09 06:14:33'),
(10, NULL, '2026-10', 9, '501880', '', 'Tnn Infrastructure Private Limited', 'Tnn Infrastructure Private Limited', '', '8210236004', '10AAHCT2277L1Z9', 'Regular', '', 'No', 'tnn_ifrast', 'Mishra@2026', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 06:14:33', '2026-12-09 06:14:33'),
(11, NULL, '2026-10', 10, '501879', '', 'Vandana Kumari', 'Jai Sai Enterprises', 'neptune.gst@gmail.com', '7091386186', '10FSTPK1302M1ZR', 'Regular', 'neptune.gst@gmail.com', 'No', 'Neptune_60', 'Hunk#2026', 'neptune.gst@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 06:14:33', '2026-12-09 06:14:33'),
(12, NULL, '2026-10', 11, '501878', '', 'Preeti Tripathi', 'Takshak Enterprises', 'vikashtripathi2007@gmail.com', '8188888048', '10AMLPM0456F2ZF', 'Regular', 'vikashtripathi2007@gmail.com', 'No', 'Takshak.1', 'Gst@2026', 'vikashtripathi2007@gmail.com', '23-11-2026', '23-11-2026', '', '', '', 'Karunesh Kumar', '2026-12-09 06:14:33', '2026-12-09 06:14:33'),
(13, NULL, '2026-10', 12, '501877', '', 'Prabhakar Kumar', 'Maa Vaishno Traders', 'maavaishnao2021@gmail.com', '8409146332', '10BMVPK9154P1Z9', 'Regular', 'maavaishnao2021@gmail.com', 'No', 'gtspkumar', 'Ram@123456789', 'maavaishnao2021@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 06:14:33', '2026-12-09 06:14:33'),
(14, NULL, '2026-10', 13, '501876', '', 'Avanish Kumar', 'Balchandra Enterprises', 'manyadavk19@gmail.com', '9472979464', '10IDMPK4771D1ZM', 'Regular', 'manyadavk19@gmail.com', 'No', 'Avanish_20', 'Manish@2030', 'manyadavk19@gmail.com', '21-11-2026', '21-11-2026', '', '', '', 'Karunesh Kumar', '2026-12-09 06:14:33', '2026-12-09 06:14:33'),
(15, NULL, '2026-10', 14, '501875', '', 'New Akash Security Force', 'New Akash Security Force', 'nasfpatna@gmail.com', '7004216757', '10AAHCN0171F1Z3', 'Regular', 'nasfpatna@gmail.com', 'No', 'Nasf_001', 'Gst@2026', 'nasfpatna@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 06:14:33', '2026-12-09 06:14:33'),
(16, NULL, '2026-10', 15, '501874', '', 'Ajay Kumar Singh', 'Kanha Motors', 'neptune.gst@gmail.com', '9798753171', '10DYAPS1707P1ZD', 'Regular', 'neptune.gst@gmail.com', 'No', 'Kanha_71', 'Kanha@2045', 'neptune.gst@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 06:14:33', '2026-12-09 06:14:33'),
(17, NULL, '2026-10', 16, '501873', '', 'Bashishtha Prasad', 'Express Enterprises', 'bashishthaprasad2202@gmail.com', '9304499206', '10BUXPP0581K1Z7', 'Regular', 'bashishthaprasad2202@gmail.com', 'No', 'express_1920', 'Gst@2026', 'bashishthaprasad2202@gmail.com', '22-11-2026', '18-11-2026', '', '', '', 'Karunesh Kumar', '2026-12-09 06:14:33', '2026-12-09 06:14:33'),
(18, NULL, '2026-10', 17, '501872', '', 'Harsh Hilarian Sah', 'Samridhi Engineering & Infratech', '', '8285830091', '10BLXPS6923B1ZZ', 'Regular', '', 'No', 'Blxps6923b.', 'Sachin@051', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 06:14:33', '2026-12-09 06:14:33'),
(19, NULL, '2026-10', 18, '501871', '', 'Navneet Kumar (Prop)', 'Manav Digital Enterprises', 'manavdigitalpatna@gmail.com', '8252261511', '', 'Regular', 'manavdigitalpatna@gmail.com', 'No', 'Manavdigital', 'Manav@2026', 'manavdigitalpatna@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 06:14:33', '2026-12-09 06:14:33'),
(20, NULL, '2026-10', 19, '501802', '', 'Pradyuman Kumar', 'Pradyuman Enterprises', 'pradyumankumar71061@gmail.com', '8340863175', '10GKPPK0161K1Z7', 'Regular', 'pradyumankumar71061@gmail.com', 'r', 'pradyuman_654', 'Sudha#2027', 'pradyumankumar71061@gmail.com', '22-11-2026', '11-11-2026', '', '', '', 'Karunesh Kumar', '2026-12-09 06:14:33', '2026-12-09 06:14:33'),
(21, NULL, '2026-10', 20, '501870', '', 'Mamta Devi', 'Hari Om Enterprises', 'maavaishnao2021@gmail.com', '9717293747', '06ESFPD5283M1ZE', 'Regular', 'maavaishnao2021@gmail.com', 'No', 'Omhari_007', 'Hari@12345', 'maavaishnao2021@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 06:14:33', '2026-12-09 06:14:33'),
(22, NULL, '2026-10', 21, '501869', '', 'Nikhil Kumar', 'Nirkaya Private Limited', 'nik.mittra@gmail.com', '9523778897', '10AAHCN6398Q1ZR', 'Regular', 'nik.mittra@gmail.com', 'No', 'NIRKAYA621', 'Gst@2026', 'nik.mittra@gmail.com', '21-11-2026', '21-11-2026', '', '', '', 'Karunesh Kumar', '2026-12-09 06:14:33', '2026-12-09 06:14:33'),
(23, NULL, '2026-10', 22, '501868', '', 'Uday Kumar', 'Shrishant Enterprises', 'udaykumar44asc@gmail.com', '7654455290', '10CPCPK9997P1Z2', 'Regular', 'udaykumar44asc@gmail.com', 'No', 'Shri_ent001', 'Hunk_2026', 'udaykumar44asc@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 06:14:33', '2026-12-09 06:14:33'),
(24, NULL, '2026-10', 23, '501867', '', 'Ajay Kumar', 'Patliputra Automobile', 'patliputraautomobile37@gmail.com', '9334135858', '10CBTPK7915A1ZV', 'Regular', 'patliputraautomobile37@gmail.com', 'No', 'Ajay_7915', 'Ajay@2025', 'patliputraautomobile37@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 06:14:33', '2026-12-09 06:14:33'),
(25, NULL, '2026-10', 24, '501866', '', 'Sunil Kumar Singh', 'Swadha Enterprises', 'sunilbhz@rediffmail.com', '9431045261', '10ATUPS6152N1Z1', 'Regular', 'sunilbhz@rediffmail.com', 'No', 'Dev_muni01', 'Anil@12345', 'sunilbhz@rediffmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 06:14:33', '2026-12-09 06:14:33'),
(26, NULL, '2026-10', 25, '501865', '', 'Pappu Yadav', 'Pappu Yadav', 'p.pappuyadav7832@gmail.com', '8541011734', '10ALVPY8925A1ZS', 'Regular', 'p.pappuyadav7832@gmail.com', 'No', 'PAPPUY2019', 'Pappu@89000', 'p.pappuyadav7832@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 06:14:33', '2026-12-09 06:14:33'),
(27, NULL, '2026-10', 26, '501864', '', 'Dharmendra Kumar', 'Maa Vaishnavi Enterprises', 'dharmendranchala@gmail.com', '9955863007', '10FOXPK4638L1ZC', 'Regular', 'dharmendranchala@gmail.com', 'No', 'Maa_dk01', 'Mve@12345678', 'dharmendranchala@gmail.com', '21-11-2026', '21-11-2026', '', '', '', 'Karunesh Kumar', '2026-12-09 06:14:33', '2026-12-09 06:14:33'),
(28, NULL, '2026-10', 27, 'xx', '', 'Menka Kumari', 'The Dreams', 'aaditienterprises147@gmail.com', '7542008745', '10BWMPK7099E1ZD', 'Regular', 'aaditienterprises147@gmail.com', 'No', 'Drms_2022', 'Dream@123', 'aaditienterprises147@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 06:14:33', '2026-12-09 06:14:33'),
(29, NULL, '2026-10', 28, '501807', '', 'Sanjeev Kumar', 'Shree Krishna Enterprises', 'sanjeevchaudhary488@gmail.com', '8002661186', '10CBGPK2675C1Z5', 'Regular', 'sanjeevchaudhary488@gmail.com', 'No', 'Neptunegst_2022', 'Sanjeev%2026', 'sanjeevchaudhary488@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 06:14:33', '2026-12-09 06:14:33'),
(30, NULL, '2026-10', 29, '501863', '', 'Arun Kumar', 'Greater Pradhan Sevices', 'arun27610@gmail.com', '9934909004', '10AUGPK9937N1Z6', 'Regular', 'arun27610@gmail.com', 'No', 'gps-2574', 'Arun#2027', 'arun27610@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 06:14:33', '2026-12-09 06:14:33'),
(31, NULL, '2026-10', 30, '501804', '', 'Dipti Kumari', 'Divisha Enterprises', 'deeptigupta9534@gmail.com', '8877577223', '10DYPPK3872N1ZW', 'Regular', 'deeptigupta9534@gmail.com', 'No', 'Divisha_99', 'Divi#2031', 'deeptigupta9534@gmail.com', '23-11-2026', '23-11-2026', '', '', 'Bill Sent', 'Karunesh Kumar', '2026-12-09 06:14:33', '2026-12-09 06:14:33'),
(32, NULL, '2026-10', 31, '501817', '', 'Chhotelal Sahni', 'Chhotelal Sahni', 'chhotelalsahni5580@gmail.com', '9708241320', '10FPAPS1731E1ZG', 'Regular', 'chhotelalsahni5580@gmail.com', 'No', 'Chhotelal5580', 'Hareram@12345', 'chhotelalsahni5580@gmail.com', '23-11-2026', '11-11-2026', '', '', '', 'Karunesh Kumar', '2026-12-09 06:14:33', '2026-12-09 06:14:33'),
(33, NULL, '2026-10', 32, '501862', '', 'Siddhi Vinayak Enterprises', 'Siddhi Vinayak Enterprises', 'crazybablu87@gmail.com', '9123240896', '10AETFS2881J1ZM', 'Regular', 'crazybablu87@gmail.com', 'No', 'Siddhi_0896', 'Hunter#1234', 'crazybablu87@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 06:14:33', '2026-12-09 06:14:33'),
(34, NULL, '2026-10', 33, '501861', '', 'Renu Kumari', 'Deepak Narayan', 'pradhanpriyanshu03@gmail.com', 'RIWA', '10BSEPK3516J1Z4', 'Regular', 'pradhanpriyanshu03@gmail.com', 'No', 'Deepak_3516', 'Renu@2026', 'pradhanpriyanshu03@gmail.com', '26-11-2026', '26-11-2026', '', '', '', 'Karunesh Kumar', '2026-12-09 06:14:33', '2026-12-09 06:14:33'),
(35, NULL, '2026-10', 34, '501860', '', 'Ujjwal Kumar Gupta', 'Unniversal', 'universalsolution2022@gmail.com', '9934910832', '10APJPG9587Q2Z4', 'Regular', 'universalsolution2022@gmail.com', 'No', 'Univer_87', 'Ujjwal@123', 'universalsolution2022@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 06:14:33', '2026-12-09 06:14:33'),
(36, NULL, '2026-10', 35, '501821', '', 'Deepak Kumar Jha', 'Deepak Enterprises', 'deepak2022ent@gmail.com', '7004089090', '10BEXPJ0296K1Z6', 'Regular', 'deepak2022ent@gmail.com', 'No', 'Deep_ak23', 'Deep@2026', 'deepak2022ent@gmail.com', '25-11-2026', '11-11-2026', '', '', '', 'Karunesh Kumar', '2026-12-09 06:14:33', '2026-12-09 06:14:33'),
(37, NULL, '2026-10', 36, '501859', '', 'Pradeep Kumar Chaudhary', 'Jaiswal Traders', 'pradeepchaudhary564@gmail.com', '7004370875', '10BSVPC0107Q1ZS', 'Comp.', 'pradeepchaudhary564@gmail.com', 'No', 'pradepjas_2023', 'Raman_2025', 'pradeepchaudhary564@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 06:14:33', '2026-12-09 06:14:33'),
(38, NULL, '2026-10', 37, '501858', '', 'Dharamraaz Construction', 'Raj Kumar Tiwari', '', '8298589171', '20AKNPT6419R1ZE', 'Regular', '', 'No', 'Tiwari.raj', 'Hunk@1991', '', '21-11-2026', '21-11-2026', '', '', '', 'Karunesh Kumar', '2026-12-09 06:14:33', '2026-12-09 06:14:33'),
(39, NULL, '2026-10', 38, '501857', '', 'Takshak Constructionservices Pvt Ltd', 'Takshak Constructionservices Pvt Ltd', 'vikashtripathi2007@gmail.com', '8188888048', '09AAKCT0443P1ZT', 'Regular', '', 'No', 'TAKSHAKJULY_23', 'Hari@#2014', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 06:14:33', '2026-12-09 06:14:33'),
(40, NULL, '2026-10', 39, '501856', '', 'Prabhat Kumar', 'Kap Swift', 'prabhat.kumar88855@gmail.com', '9955588863', '10AZRPK8957A1ZA', 'Regular', 'prabhat.kumar88855@gmail.com', 'No', 'Neptune_76', 'Kap#78900', 'prabhat.kumar88855@gmail.com', '18-11-2026', '11-11-2026', '', '', '', 'Karunesh Kumar', '2026-12-09 06:14:33', '2026-12-09 06:14:33'),
(41, NULL, '2026-10', 40, '501855', '', 'Pradyuman Kumar?', 'Yesh Group & Industries', 'amangstsuvidha@gmail.com', '8340363175', '10GKPPK0161K2Z6', 'Regular', 'amangstsuvidha@gmail.com', 'No', 'Yushgroup_indus', 'Yash@123', 'amangstsuvidha@gmail.com', '22-11-2026', '11-11-2026', '', '', '', 'Karunesh Kumar', '2026-12-09 06:14:33', '2026-12-09 06:14:33'),
(42, NULL, '2026-10', 41, '501854', '', 'Lovely Kumari', 'Shiristi Architectural & Survey Solutions', 'amangstsuvidha@gmail.com', '8340363175', '10IVCPK1960C1Z4', 'Regular', 'amangstsuvidha@gmail.com', 'No', 'lovelypraduman_', 'Aman@2050', 'amangstsuvidha@gmail.com', '22-11-2026', '11-11-2026', '', '', '', 'Karunesh Kumar', '2026-12-09 06:14:33', '2026-12-09 06:14:33'),
(43, NULL, '2026-10', 42, '501811', '', 'Kamlendu Kumar', 'Sonu Medico', 'sonukamlendu72@gmail.com', '7294858886', '10FVGPK3346P1ZC', 'Regular', 'sonukamlendu72@gmail.com', 'No', 'Sonumedico_', 'Sonu#2026', 'sonukamlendu72@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 06:14:33', '2026-12-09 06:14:33'),
(44, NULL, '2026-10', 43, '501853', '', 'Bharat Bhushan Yadav', 'Mahaveer Construction', 'mahvirco@gmail.com', '9630092444', '23ADIPY6903D1ZJ', 'Regular', 'mahvirco@gmail.com', 'No', 'AA230924001134S', 'Bharat@2026', 'mahvirco@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 06:14:33', '2026-12-09 06:14:33'),
(45, NULL, '2026-10', 44, '501852', '', 'Lovely Kumari', 'Maa Manju Construction Group', 'mmcgroup731@gmail.com', '8340363175', '10IVCPK1960C2Z3', 'Regular', 'mmcgroup731@gmail.com', 'No', 'mmcgroup', 'Pradyu@12345678', 'mmcgroup731@gmail.com', '22-11-2026', '11-11-2026', '', '', '', 'Karunesh Kumar', '2026-12-09 06:14:33', '2026-12-09 06:14:33'),
(46, NULL, '2026-10', 45, '', '', 'Karunesh Kumar', 'Karunesh Kumar And Associatess', 'karunesh.cma@outlook.com', '9097047484', '10DJZPK5889N1Z3', 'Regular', 'karunesh.cma@outlook.com', 'No', 'pragyaan_170824', 'Kumar@123', 'karunesh.cma@outlook.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 06:14:33', '2026-12-09 06:14:33'),
(47, NULL, '2026-10', 46, '501851', '', 'Raj Kumar Tiwari', 'Dharamraaz Food Insustries Private Limited', 'dharamraazfoodindustries@gmail.com', '9031000514', '10AAJCD6692H1ZL', 'Regular', 'dharamraazfoodindustries@gmail.com', 'No', 'DFI_2022', 'Hunk#2026', 'dharamraazfoodindustries@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 06:14:33', '2026-12-09 06:14:33'),
(48, NULL, '2026-10', 47, '501850', '', 'Raj Kumar Tiwari', 'Dharamraaz Constructions Private Limited', 'dharamraazconstruction@gmail.com', '8298589171', '10AALCD3230F1ZB', 'Regular', 'dharamraazconstruction@gmail.com', 'No', 'Dharamraj_1989', 'Raj#2027', 'dharamraazconstruction@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 06:14:33', '2026-12-09 06:14:33'),
(49, NULL, '2026-10', 48, '501814', '', 'Shashank Shekhar', 'Agadhanimus Technologies Private Limited', 'agadhanimus108@gmail.com', '9168299013', '10AATCA9513G1ZQ', 'Regular', 'agadhanimus108@gmail.com', 'No', 'agadhanimus', 'Karira@123456', 'agadhanimus108@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 06:14:33', '2026-12-09 06:14:33'),
(50, NULL, '2026-10', 49, '501849', '', 'Anshraj Infraproject Private Limited', 'Anshraj Infraproject Private Limited', 'p.pappuyadav7832@gmail.com', '8541011734', '10ABCCA1118R1ZX', 'Regular', 'p.pappuyadav7832@gmail.com', 'No', 'Anshraj_1990', 'Pappu@2026', 'p.pappuyadav7832@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 06:14:33', '2026-12-09 06:14:33'),
(51, NULL, '2026-10', 50, '501848', '', 'Pushpraj Kumar', 'Kiran Travels And Services', 'pushprajkmr453@gmail.com', '9471891223', '10FNNPK5491Q1Z9', 'Regular', 'pushprajkmr453@gmail.com', 'No', 'Push_raj2025', 'Pushp@2026', 'pushprajkmr453@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 06:14:33', '2026-12-09 06:14:33'),
(52, NULL, '2026-10', 51, '501847', '', 'Arohi Enterprises', 'Arohi Enterprises', '', '9334678397', '10IWTPK6488R1Z9', 'Regular', '', 'No', 'Anjalinandu', 'Nandu#12345678', '', '', '11-11-2026', '', '', '', 'Karunesh Kumar', '2026-12-09 06:14:33', '2026-12-09 06:14:33'),
(53, NULL, '2026-10', 52, '501806', '', 'Nandu Sameer Hardware', 'Nandu Sameer Hardware', '', '9334678397', '10AMYPK4814C1Z9', 'Regular', '', 'No', 'Sameerhardware1', 'Nandu@1234567', '', '21-11-2026', '11-11-2026', '', '', '', 'Karunesh Kumar', '2026-12-09 06:14:33', '2026-12-09 06:14:33'),
(54, NULL, '2026-10', 53, '501846', '', 'esh', 'Raw Engineering Works', '', '8340363175', '10PLTPK1608H1ZX', 'Regular', '', 'No', 'Kumarpradyu123', 'Pradyu@123456', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 06:14:33', '2026-12-09 06:14:33'),
(55, NULL, '2026-10', 54, '501845', '', 'Rajnish Ranjan Tiwari', 'Rajnish Ranjan Tiwari', '', '7250678997', '10AOIPT6390N1ZE', 'Regular', '', 'No', 'TIWARI-TRADER25', 'Raj#2027', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 06:14:33', '2026-12-09 06:14:33'),
(56, NULL, '2026-10', 55, '501808', '', 'Sandhya Mishra', 'Sandhya Hightech Private Limited', 'sandhyamishraa1989@gmail.com', '9608932890', '10ABQCS4894J1ZS', 'Regular', 'sandhyamishraa1989@gmail.com', 'Yes', 'Shvlkk_2025', 'Sandhya@2026', 'sandhyamishraa1989@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 06:14:33', '2026-12-09 06:14:33'),
(57, NULL, '2026-10', 56, '501809', '', 'Shankar Ray', 'Vishwakarma Alminium & Glass', 'shankarray150389@gmail.com', '8779543688', '10EYWPR0603C2ZO', 'Regular', 'shankarray150389@gmail.com', 'Yes', 'Shankar_Ray', 'Roy@1503', 'shankarray150389@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 06:14:33', '2026-12-09 06:14:33'),
(58, NULL, '2026-10', 57, '501810', '', 'Sanjeev kumar lal', 'Atulyaa Travels', 'sanjiiblall@gmail.com', '7079154555', '10ABEPL4842J1ZW', 'Regular', 'sanjiiblall@gmail.com', 'Yes', 'ATULYA_13122025', 'Ram@1947', 'sanjiiblall@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 06:14:33', '2026-12-09 06:14:33'),
(59, NULL, '2026-10', 58, '501844', '', 'Rani Devi', 'New Jaiswal Trading', 'ranijaisawal1987@gmail.com', '9341844869', '10ARHPD9080F1Z5', 'Comp.', 'ranijaisawal1987@gmail.com', 'Yes', 'Jaiswal_trd1', 'Tajpur@2050', 'ranijaisawal1987@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 06:14:33', '2026-12-09 06:14:33'),
(60, NULL, '2026-10', 59, '501812', '', 'Aditya Gupta', 'Aditya Enterprises', 'adityaenterprisespatna14@gmail.com', '7717723570', '10BDFPK7957K1ZB', 'Regular', 'adityaenterprisespatna14@gmail.com', 'No', 'additya.2005', 'Adit_2028', 'adityaenterprisespatna14@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 06:14:33', '2026-12-09 06:14:33'),
(61, NULL, '2026-10', 60, '501843', '', 'Baikunth Yadav', 'Baikunth Yadav', 'bk6126460@gmail.com', '8252123158', '10AFFPY6517A3ZR', 'Regular', 'bk6126460@gmail.com', 'No', 'baikunth-yadav', 'Modi@2048', 'bk6126460@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 06:14:33', '2026-12-09 06:14:33'),
(62, NULL, '2026-10', 61, '501842', '', 'Rahul Ranjan', 'Rahul Ranjan', '', '9709964147', '10CJFPR2412H1ZP', 'Regular', '', 'No', 'Ranjan_4636', 'Rahul@47', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 06:14:33', '2026-12-09 06:14:33'),
(63, NULL, '2026-10', 62, '501841', '', 'Navlesh kumar yadav', 'Jai mata di enterprises and Traders', 'jmdeat@yahoo.com', '9006783626', '10AKOPY1131G1ZD', 'Regular', 'jmdeat@yahoo.com', 'Yes', 'jmd_13122025', 'Mata@1234', 'jmdeat@yahoo.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 06:14:33', '2026-12-09 06:14:33'),
(64, NULL, '2026-10', 63, '501840', '', 'UNIVERSUS CHEMISTRY PRIVATE LIMITED', 'UNIVERSUS CHEMISTRY PRIVATE LIMITED', 'universus.chemistry@yahoo.com', '8210080586', '10AADCU9992M1ZQ', 'Regular', 'universus.chemistry@yahoo.com', 'Yes', 'Krishnadeo_25', 'Neel@2026', 'universus.chemistry@yahoo.com', '23-11-2026', '23-11-2026', '', '', '', 'Karunesh Kumar', '2026-12-09 06:14:33', '2026-12-09 06:14:33'),
(65, NULL, '2026-10', 64, '501805', '', 'AJIT KUMAR YADAV', 'NEW RAJDHANI SANITARY EMPORIUM', 'ajitkumaryadav750@gmail.com', '9110940857', '10APQPY2150Q1ZB', 'Regular', 'ajitkumaryadav750@gmail.com', 'No', 'Neptunegst_75', '', 'ajitkumaryadav750@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 06:14:33', '2026-12-09 06:14:33'),
(66, NULL, '2026-10', 65, '501813', '', 'RACHITA KUMARI', 'DIVYAKANHA FASHI0N WORLD', 'cmatheuntoldstory@gmail.com', '9341711466', '10QGMPK5040J1Z7', 'Regular', 'cmatheuntoldstory@gmail.com', 'Yes', 'DIVYA_FASION', 'Divya@2026', 'cmatheuntoldstory@gmail.com', '18-11-2026', '11-11-2026', '', '', '', 'Karunesh Kumar', '2026-12-09 06:14:33', '2026-12-09 06:14:33'),
(67, NULL, '2026-10', 66, '501839', '', 'Deepak narayan', 'Narayana Services', 'dd686872@gmail.com', '8210503404', '10BFVPN9108M1ZX', 'Regular', 'dd686872@gmail.com', '', 'deepaknr2026', 'Deep@2026', 'dd686872@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 06:14:33', '2026-12-09 06:14:33'),
(68, NULL, '2026-10', 67, '501838', '', 'SONU KUMAR', 'M/S SHANVI TOUR AND TRAVELS', 'sk8926337@gmail.com', '7480088161', '10GHHPK6825F1ZI', 'Regular', 'sk8926337@gmail.com', 'Yes', 'Neptune.71', 'Game@2026', 'sk8926337@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 06:14:33', '2026-12-09 06:14:33'),
(69, NULL, '2026-10', 68, '501837', '', 'Arvind Kumar', 'M/S As Energy Service', 'erarvind23@gmail.com', '9131128272', '10FJTPK3098H1ZV', 'Regular', 'erarvind23@gmail.com', 'Yes', 'Arvin_1205', 'Arvind@1205', 'erarvind23@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 06:14:33', '2026-12-09 06:14:33'),
(70, NULL, '2026-10', 69, '501820', '', 'Aman Kumar', 'M/S Aman Kumar', 'aman.yadavk1998@gmail.com', '8709356739', '10GZTPK9863H1ZP', 'Regular', 'aman.yadavk1998@gmail.com', 'Yes', 'dinesh_9863', 'Hunk@2026', 'aman.yadavk1998@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 06:14:33', '2026-12-09 06:14:33'),
(71, NULL, '2026-10', 70, '501836', '', 'ABDUL KARIM', 'Modern Electronica', 'abdulkarim887733@gmail.com', '7986674398', '10DOHPK3393Q1ZI', 'Regular', 'abdulkarim887733@gmail.com', 'Yes', 'Karim.887733', 'K@rim1569', 'abdulkarim887733@gmail.com', '18-11-2026', '11-11-2026', '', '', '', 'Karunesh Kumar', '2026-12-09 06:14:33', '2026-12-09 06:14:33'),
(72, NULL, '2026-10', 86, '501835', '', 'DOLLY SINHA', 'Neelvi', 'neelvi.theblingvows@gmail.com', '9279772828', '10DHCPS5898Q1ZG', 'Regular', 'neelvi.theblingvows@gmail.com', 'Yes', 'Neel_060725', 'Neelvi@2026', 'neelvi.theblingvows@gmail.com', '18-11-2026', '11-11-2026', '', '', '', 'Karunesh Kumar', '2026-12-09 06:14:33', '2026-12-09 08:53:12'),
(73, NULL, '2026-10', 72, '501834', '', 'DOLLY SINHA', 'NEELVI', 'neelvi.theblingvows@gmail.com', '9279772828', '09DHCPS5898Q1ZZ', 'Regular', 'neelvi.theblingvows@gmail.com', 'Yes', 'Neelvi_09', 'Neelvi@09', 'neelvi.theblingvows@gmail.com', 'closed', '', '', '', '', 'Karunesh Kumar', '2026-12-09 06:14:33', '2026-12-09 06:14:33'),
(74, NULL, '2026-10', 73, '501833', '', 'Sushant Kumar', 'HeliWind Energy Solution', 'sushantmail198@gmail.com', '8544247902', '10CICPK9758H2Z5', 'Regular', 'sushantmail198@gmail.com', 'Yes', 'Heliwind_2026', 'Sushant@123', 'sushantmail198@gmail.com', '', '', '', '', 'Bill Sent Sept', 'Karunesh Kumar', '2026-12-09 06:14:33', '2026-12-09 06:14:33'),
(75, NULL, '2026-10', 74, '501832', '', 'MANOJ KUMAR', 'MANOJ KUMAR', 'manojkumarsingh1960@gmail.com', '9431877758', '10ALMPK2578A1ZI', 'Regular', 'manojkumarsingh1960@gmail.com', 'Yes', 'ManoJ_Eng01', 'Manoj@00111950', 'manojkumarsingh1960@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 06:14:33', '2026-12-09 06:14:33'),
(76, NULL, '2026-10', 75, '501831', '', 'ATULYAA TRAVELS PRIVATE LIMITED', 'ATULYAA TRAVELS PRIVATE LIMITED', 'atulyaatravels@yahoo.com', '7079154555', '', 'Regular', 'atulyaatravels@yahoo.com', 'Yes', 'Atulya_1416', 'Atulya@1416', 'atulyaatravels@yahoo.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 06:14:33', '2026-12-09 06:14:33'),
(77, NULL, '2026-10', 76, '501830', '', 'ABHISHEK KUMAR', 'ABHISHEK ENTERPRISES', 'abhishekgst10@gmail.com', '9470265052', '10DPBPK1183K2Z5', 'Regular', 'abhishekgst10@gmail.com', 'No', 'abhishekrupas', 'Patna@2026', 'abhishekgst10@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 06:14:33', '2026-12-09 06:14:33'),
(78, NULL, '2026-10', 77, '501829', '', 'MUKUL KUMAR PANDEY', 'MUKUL KUMAR PANDEY', '', '9304698005', '10DAVPP9004D1ZR', 'Regular', '', 'No', 'Mukul-7000', 'Pandey@2005', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 06:14:33', '2026-12-09 06:14:33'),
(79, NULL, '2026-10', 78, 'XX', '', 'Sumit Kumar Sah', 'NISHA TRENDS & COLLECTION', 'sumitsah2056@gmail.com', '8825149866', '10OVVPS5424N1ZL', 'Regular', 'sumitsah2056@gmail.com', 'Yes', 'Nisha_5424N', 'Nisha@5424', 'sumitsah2056@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 06:14:33', '2026-12-09 06:14:33'),
(80, NULL, '2026-10', 79, '501828', '', 'NITU KUMARI MISHRA', 'SHIVNIT', 'shivamtiwari.79846@gmail.com', '8210774726', '10AKCPT1005A1Z9', 'Regular', 'shivamtiwari.79846@gmail.com', 'Yes', 'Shivnit_2026', 'Shivnit@2026', 'shivamtiwari.79846@gmail.com', '', '', '', '', 'Bill Sent sept', 'Karunesh Kumar', '2026-12-09 06:14:33', '2026-12-09 06:14:33'),
(81, NULL, '2026-10', 80, '501827', '', 'GRIN METAUX INDUSTRIES PRIVATE LIMITED', 'GRIN METAUX INDUSTRIES PRIVATE LIMITED', 'grinmetaux@gmail.com', '7004401261', '20AANCG2375G1ZR', 'Regular', 'grinmetaux@gmail.com', 'No', 'grin2406', 'Grin@25082026', 'grinmetaux@gmail.com', '23-11-2026', '23-11-2026', '', '', '', 'Karunesh Kumar', '2026-12-09 06:14:33', '2026-12-09 06:14:33'),
(82, NULL, '2026-10', 81, '501826', '', 'PUJA KUMARI', 'P-TRUST SOLUTIONS', 'ptrustsolutions01@gmail.com', '8004894402', '10MVFPK0901E1Z6', 'Regular', 'ptrustsolutions01@gmail.com', 'Yes', 'PTRUST_0901E', 'Ptrust@0901', 'ptrustsolutions01@gmail.com', '23-11-2026', '23-11-2026', '', '', 'Bill Sent', 'Karunesh Kumar', '2026-12-09 06:14:33', '2026-12-09 06:14:33'),
(83, NULL, '2026-10', 82, '', '', 'Neelvi', '', '', '', '', 'Regular', '', 'No', 'Neelvi_8875', 'Neelvi@890', '', '18-11-2026', '11-11-2026', '', '', '', 'Karunesh Kumar', '2026-12-09 06:14:33', '2026-12-09 06:14:33'),
(84, NULL, '2026-10', 83, '', '', 'GRIN METAUX INDUSTRIES PRIVATE LIMITED', 'GRIN METAUX INDUSTRIES PRIVATE LIMITED', 'grinmetaux@gmail.com', '9110032612', '20AANCG2375G1ZR', 'Regular', 'grinmetaux@gmail.com', 'No', 'Green_JH20', 'Green@jh20', 'grinmetaux@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 06:14:33', '2026-12-09 06:14:33'),
(85, NULL, '2026-10', 84, '', '', 'JITENDRA KUMAR', 'JITENDRA KUMAR', 'jitendrak04021973@gmail.com', '9470641179', '10AHAPK7851Q2Z3', '', 'jitendrak04021973@gmail.com', '', 'KUMAR.JITENDAR', 'Kumar@2026', 'jitendrak04021973@gmail.com', '23-11-2026', '23-11-2026', '', '', '', 'Karunesh Kumar', '2026-12-09 06:14:33', '2026-12-09 06:14:33'),
(86, NULL, '2026-10', 85, '', '', 'NEWS PARK MEDIA PRIVATE LIMITED', 'NEWS PARK MEDIA PRIVATE LIMITED', 'newsparkmedia.news@gmail.com', '9189338844', '10AAMCN2502K1ZS', 'Regular', 'newsparkmedia.news@gmail.com', '', 'News.Park', 'News@2026', 'newsparkmedia.news@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 06:14:33', '2026-12-09 06:14:33'),
(87, NULL, '2026-09', NULL, 'Client ID', 'Password', 'NAME', 'TRADE NAME', 'EMAIL ID', 'MOBILE NO.', 'GSTIN', 'D. TYPE', 'OTP Mail', '14A App.', 'ID', 'PASSWORD2', 'OTP Mail', 'GSTR3B', 'GSTR1', 'TDS', 'CMP08', 'Bill Status', 'Karunesh Kumar', '2026-12-09 07:36:09', '2026-12-09 07:36:09'),
(88, NULL, '2026-09', 1, '501884', '', 'Raj Kumar Tiwari', 'Dharamraaz Construction', 'raj.archon@gmail.com', '8298589171', '10AKNPT6419R1ZF', 'Regular', 'raj.archon@gmail.com', 'No', 'Dharamraaz_cons', 'Raj@12345', 'raj.archon@gmail.com', '20-10-2026', '12-10-2026', '', '', '', 'Karunesh Kumar', '2026-12-09 07:36:09', '2026-12-09 07:36:09'),
(89, NULL, '2026-09', 2, '501801', '', 'Pramod Kumar Tiwari', 'Aakash Security Force', 'pktiwary1@gmail.com', '9835671007', '10AFYPT2643D1ZE', 'Regular', 'pktiwary1@gmail.com', 'No', 'akash1_00', 'Patna_2026', 'pktiwary1@gmail.com', '', '11-10-2026', '', '', '', 'Karunesh Kumar', '2026-12-09 07:36:09', '2026-12-09 07:36:09'),
(90, NULL, '2026-09', 3, '501883', '', 'Pramod Kumar Tiwari', 'Laxmi Travel Agency', 'pktiwary1@gmail.com', '9835671007', '10AFYPT2643D2ZD', 'Regular', 'pktiwary1@gmail.com', 'No', 'laxmi1_001', 'Patna_2026', 'pktiwary1@gmail.com', '10-10-2026', '10-10-2026', '', '', '', 'Karunesh Kumar', '2026-12-09 07:36:09', '2026-12-09 07:36:09'),
(91, NULL, '2026-09', 4, '501803', '', 'Digvijay Kumar', 'R.D Enterprises', 'digvijaykumar40@gmail.com', '7903099304', '10AGYPC4309E1ZS', 'Regular', 'digvijaykumar40@gmail.com', 'No', 'R.D_enterprises', 'Diggi@890', 'digvijaykumar40@gmail.com', '20-10-2026', '11-10-2026', '', '', '', 'Karunesh Kumar', '2026-12-09 07:36:09', '2026-12-09 07:36:09'),
(92, NULL, '2026-09', 5, '501815', '', 'Ajit Kumar', 'Adbiocare', 'neptune.gst@gmail.com', '9431074324', '10AODPK4943F1ZE', 'Regular', 'neptune.gst@gmail.com', 'No', 'CMAPHARMA_2018', 'Ajit@2031', 'neptune.gst@gmail.com', '03-11-2026', '11-10-2026', '', '', '', 'Karunesh Kumar', '2026-12-09 07:36:09', '2026-12-09 07:36:09'),
(93, NULL, '2026-09', 6, '501816', '', 'Abhay Kumar', 'Sai Medico', 'abhaykr260@gmail.com', '9431002643', '10AVIPK1698K1ZE', 'Regular', 'abhaykr260@gmail.com', 'No', 'Neptunegst_34', 'Hunk@2026', 'abhaykr260@gmail.com', '20-10-2026', '11-10-2026', '', '', '', 'Karunesh Kumar', '2026-12-09 07:36:09', '2026-12-09 07:36:09'),
(94, NULL, '2026-09', 7, '501882', '', 'Reshma Kumari', 'Bhagyamani Traders', 'tradersbhagyamani@gmail.com', '7061054034', '10FVYPK3224E1ZO', 'Regular', 'tradersbhagyamani@gmail.com', 'No', 'Neptunegst_38', 'Reshma@890', 'tradersbhagyamani@gmail.com', '28-10-2026', '28-10-2026', '', '', '', 'Karunesh Kumar', '2026-12-09 07:36:09', '2026-12-09 07:36:09'),
(95, NULL, '2026-09', 8, '501881', '', 'Pyzer Medijourney Private Limited', 'Pyzer Medijourney Private Limited', 'priyanka2624@gmail.com', '9334836433', '10AAKCP1728M1ZE', 'Regular', 'priyanka2624@gmail.com', 'No', 'Pyzer_123', 'Pyzer@345', 'priyanka2624@gmail.com', '23-10-2026', '11-10-2026', '', '', '', 'Karunesh Kumar', '2026-12-09 07:36:09', '2026-12-09 07:36:09'),
(96, NULL, '2026-09', 9, '501880', '', 'Tnn Infrastructure Private Limited', 'Tnn Infrastructure Private Limited', '', '8210236004', '10AAHCT2277L1Z9', 'Regular', '', 'No', 'tnn_ifrast', 'Mishra@2026', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 07:36:09', '2026-12-09 07:36:09'),
(97, NULL, '2026-09', 10, '501879', '', 'Vandana Kumari', 'Jai Sai Enterprises', 'neptune.gst@gmail.com', '7091386186', '10FSTPK1302M1ZR', 'Regular', 'neptune.gst@gmail.com', 'No', 'Neptune_60', 'Hunk#2026', 'neptune.gst@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 07:36:09', '2026-12-09 07:36:09'),
(98, NULL, '2026-09', 11, '501878', '', 'Preeti Tripathi', 'Takshak Enterprises', 'vikashtripathi2007@gmail.com', '8188888048', '10AMLPM0456F2ZF', 'Regular', 'vikashtripathi2007@gmail.com', 'No', 'Takshak.1', 'Hunter@12345', 'vikashtripathi2007@gmail.com', '20-10-2026', '12-10-2026', '', '', '', 'Karunesh Kumar', '2026-12-09 07:36:09', '2026-12-09 07:36:09'),
(99, NULL, '2026-09', 12, '501877', '', 'Prabhakar Kumar', 'Maa Vaishno Traders', 'maavaishnao2021@gmail.com', '8409146332', '10BMVPK9154P1Z9', 'Regular', 'maavaishnao2021@gmail.com', 'No', 'gtspkumar', 'Ram@123456789', 'maavaishnao2021@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 07:36:09', '2026-12-09 07:36:09'),
(100, NULL, '2026-09', 13, '501876', '', 'Avanish Kumar', 'Balchandra Enterprises', 'manyadavk19@gmail.com', '9472979464', '10IDMPK4771D1ZM', 'Regular', 'manyadavk19@gmail.com', 'No', 'Avanish_20', 'Manish@2030', 'manyadavk19@gmail.com', '', '11-10-2026', '', '', '', 'Karunesh Kumar', '2026-12-09 07:36:09', '2026-12-09 07:36:09'),
(101, NULL, '2026-09', 14, '501875', '', 'New Akash Security Force', 'New Akash Security Force', 'nasfpatna@gmail.com', '7004216757', '10AAHCN0171F1Z3', 'Regular', 'nasfpatna@gmail.com', 'No', 'Nasf_001', 'Patna@2026', 'nasfpatna@gmail.com', '', '10-10-2026', '', '', '', 'Karunesh Kumar', '2026-12-09 07:36:09', '2026-12-09 07:36:09'),
(102, NULL, '2026-09', 15, '501874', '', 'Ajay Kumar Singh', 'Kanha Motors', 'neptune.gst@gmail.com', '9798753171', '10DYAPS1707P1ZD', 'Regular', 'neptune.gst@gmail.com', 'No', 'Kanha_71', 'Kanha@2045', 'neptune.gst@gmail.com', '03-11-2026', '03-11-2026', '', '', '', 'Karunesh Kumar', '2026-12-09 07:36:09', '2026-12-09 07:36:09'),
(103, NULL, '2026-09', 16, '501873', '', 'Bashishtha Prasad', 'Express Enterprises', 'bashishthaprasad2202@gmail.com', '9304499206', '10BUXPP0581K1Z7', 'Regular', 'bashishthaprasad2202@gmail.com', 'No', 'express_1920', 'Express@7890', 'bashishthaprasad2202@gmail.com', '20-10-2026', '11-10-2026', '', '', '', 'Karunesh Kumar', '2026-12-09 07:36:09', '2026-12-09 07:36:09'),
(104, NULL, '2026-09', 17, '501872', '', 'Harsh Hilarian Sah', 'Samridhi Engineering & Infratech', '', '8285830091', '10BLXPS6923B1ZZ', 'Regular', '', 'No', 'Blxps6923b.', 'Sachin@051', '', '27-10-2026', '27-10-2026', '', '', '', 'Karunesh Kumar', '2026-12-09 07:36:09', '2026-12-09 07:36:09'),
(105, NULL, '2026-09', 18, '501871', '', 'Navneet Kumar (Prop)', 'Manav Digital Enterprises', 'manavdigitalpatna@gmail.com', '8252261511', '10BKWPK7996Q1ZW', 'Regular', 'manavdigitalpatna@gmail.com', 'No', 'Manavdigital', 'Manav@1234', 'manavdigitalpatna@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 07:36:09', '2026-12-09 07:36:09'),
(106, NULL, '2026-09', 19, '501802', '', 'Pradyuman Kumar', 'Pradyuman Enterprises', 'pradyumankumar71061@gmail.com', '8340863175', '10GKPPK0161K1Z7', 'Regular', 'pradyumankumar71061@gmail.com', 'r', 'pradyuman_654', 'Sudha#2027', 'pradyumankumar71061@gmail.com', '29-10-2026', '11-10-2026', '', '', '', 'Karunesh Kumar', '2026-12-09 07:36:09', '2026-12-09 07:36:09'),
(107, NULL, '2026-09', 20, '501870', '', 'Mamta Devi', 'Hari Om Enterprises', 'maavaishnao2021@gmail.com', '9717293747', '06ESFPD5283M1ZE', 'Regular', 'maavaishnao2021@gmail.com', 'No', 'Omhari_007', 'Hari@12345', 'maavaishnao2021@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 07:36:09', '2026-12-09 07:36:09'),
(108, NULL, '2026-09', 21, '501869', '', 'Nikhil Kumar', 'Nirkaya Private Limited', 'nik.mittra@gmail.com', '9523778897', '10AAHCN6398Q1ZR', 'Regular', 'nik.mittra@gmail.com', 'No', 'NIRKAYA621', 'Hunter#890', 'nik.mittra@gmail.com', '20-10-2026', '20-10-2026', '', '', '', 'Karunesh Kumar', '2026-12-09 07:36:09', '2026-12-09 07:36:09'),
(109, NULL, '2026-09', 22, '501868', '', 'Uday Kumar', 'Shrishant Enterprises', 'udaykumar44asc@gmail.com', '7654455290', '10CPCPK9997P1Z2', 'Regular', 'udaykumar44asc@gmail.com', 'No', 'Shri_ent001', 'Hunk_2026', 'udaykumar44asc@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 07:36:09', '2026-12-09 07:36:09'),
(110, NULL, '2026-09', 23, '501867', '', 'Ajay Kumar', 'Patliputra Automobile', 'patliputraautomobile37@gmail.com', '9334135858', '10CBTPK7915A1ZV', 'Regular', 'patliputraautomobile37@gmail.com', 'No', 'Ajay_7915', 'Ajay@2025', 'patliputraautomobile37@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 07:36:09', '2026-12-09 07:36:09'),
(111, NULL, '2026-09', 24, '501866', '', 'Sunil Kumar Singh', 'Swadha Enterprises', 'sunilbhz@rediffmail.com', '9431045261', '10ATUPS6152N1Z1', 'Regular', 'sunilbhz@rediffmail.com', 'No', 'Dev_muni01', 'Anil@12345', 'sunilbhz@rediffmail.com', '26-10-2026', '13-10-2026', '', '', '', 'Karunesh Kumar', '2026-12-09 07:36:09', '2026-12-09 07:36:09'),
(112, NULL, '2026-09', 25, '501865', '', 'Pappu Yadav', 'Pappu Yadav', 'p.pappuyadav7832@gmail.com', '8541011734', '10ALVPY8925A1ZS', 'Regular', 'p.pappuyadav7832@gmail.com', 'No', 'PAPPUY2019', 'Pappu@89000', 'p.pappuyadav7832@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 07:36:09', '2026-12-09 07:36:09'),
(113, NULL, '2026-09', 26, '501864', '', 'Dharmendra Kumar', 'Maa Vaishnavi Enterprises', 'dharmendranchala@gmail.com', '9955863007', '10FOXPK4638L1ZC', 'Regular', 'dharmendranchala@gmail.com', 'No', 'Maa_dk01', 'Mve@1234567', 'dharmendranchala@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 07:36:09', '2026-12-09 07:36:09'),
(114, NULL, '2026-09', 27, 'xx', '', 'Menka Kumari', 'The Dreams', 'aaditienterprises147@gmail.com', '7542008745', '10BWMPK7099E1ZD', 'Regular', 'aaditienterprises147@gmail.com', 'No', 'Drms_2022', 'Dream@123', 'aaditienterprises147@gmail.com', '30-10-2026', '30-10-2026', '', '', '', 'Karunesh Kumar', '2026-12-09 07:36:09', '2026-12-09 07:36:09'),
(115, NULL, '2026-09', 28, '501807', '', 'Sanjeev Kumar', 'Shree Krishna Enterprises', 'sanjeevchaudhary488@gmail.com', '8002661186', '10CBGPK2675C1Z5', 'Regular', 'sanjeevchaudhary488@gmail.com', 'No', 'Neptunegst_2022', 'Sanjeev%2026', 'sanjeevchaudhary488@gmail.com', '', '13-10-2026', '', '', '', 'Karunesh Kumar', '2026-12-09 07:36:09', '2026-12-09 07:36:09'),
(116, NULL, '2026-09', 29, '501863', '', 'Arun Kumar', 'Greater Pradhan Sevices', 'arun27610@gmail.com', '9934909004', '10AUGPK9937N1Z6', 'Regular', 'arun27610@gmail.com', 'No', 'gps-2574', 'Arun#2027', 'arun27610@gmail.com', '28-10-2026', '28-10-2026', '', '', '', 'Karunesh Kumar', '2026-12-09 07:36:09', '2026-12-09 07:36:09'),
(117, NULL, '2026-09', 30, '501804', '', 'Dipti Kumari', 'Divisha Enterprises', 'deeptigupta9534@gmail.com', '8877577223', '10DYPPK3872N1ZW', 'Regular', 'deeptigupta9534@gmail.com', 'No', 'Divisha_99', 'Divi#2031', 'deeptigupta9534@gmail.com', '27-10-2026', '27-10-2026', '', '', '', 'Karunesh Kumar', '2026-12-09 07:36:09', '2026-12-09 07:36:09'),
(118, NULL, '2026-09', 31, '501817', '', 'Chhotelal Sahni', 'Chhotelal Sahni', 'chhotelalsahni5580@gmail.com', '9708241320', '10FPAPS1731E1ZG', 'Regular', 'chhotelalsahni5580@gmail.com', 'No', 'Chhotelal5580', 'Hareram@12345', 'chhotelalsahni5580@gmail.com', '', '11-10-2026', '', '', '', 'Karunesh Kumar', '2026-12-09 07:36:09', '2026-12-09 07:36:09'),
(119, NULL, '2026-09', 32, '501862', '', 'Siddhi Vinayak Enterprises', 'Siddhi Vinayak Enterprises', 'crazybablu87@gmail.com', '9123240896', '10AETFS2881J1ZM', 'Regular', 'crazybablu87@gmail.com', 'No', 'Siddhi_0896', 'Hunter#1234', 'crazybablu87@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 07:36:09', '2026-12-09 07:36:09'),
(120, NULL, '2026-09', 33, '501861', '', 'Renu Kumari', 'Deepak Narayan', 'pradhanpriyanshu03@gmail.com', 'RIWA', '10BSEPK3516J1Z4', 'Regular', 'pradhanpriyanshu03@gmail.com', 'No', 'EEPAK', 'Renu@2026', 'pradhanpriyanshu03@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 07:36:09', '2026-12-09 07:36:09'),
(121, NULL, '2026-09', 34, '501860', '', 'Ujjwal Kumar Gupta', 'Unniversal', 'universalsolution2022@gmail.com', '9934910832', '10APJPG9587Q2Z4', 'Regular', 'universalsolution2022@gmail.com', 'No', 'Univer_87', 'Ujjwal@123', 'universalsolution2022@gmail.com', '27-10-2026', '27-10-2026', '', '', '', 'Karunesh Kumar', '2026-12-09 07:36:09', '2026-12-09 07:36:09'),
(122, NULL, '2026-09', 35, '501821', '', 'Deepak Kumar Jha', 'Deepak Enterprises', 'deepak2022ent@gmail.com', '7004089090', '10BEXPJ0296K1Z6', 'Regular', 'deepak2022ent@gmail.com', 'No', 'Deep_ak23', 'Deepak@2026', 'deepak2022ent@gmail.com', '20-10-2026', '11-10-2026', '', '', '', 'Karunesh Kumar', '2026-12-09 07:36:09', '2026-12-09 07:36:09'),
(123, NULL, '2026-09', 36, '501859', '', 'Pradeep Kumar Chaudhary', 'Jaiswal Traders', 'pradeepchaudhary564@gmail.com', '7004370875', '10BSVPC0107Q1ZS', 'Comp.', 'pradeepchaudhary564@gmail.com', 'No', 'pradepjas_2023', 'Raman_2025', 'pradeepchaudhary564@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 07:36:09', '2026-12-09 07:36:09'),
(124, NULL, '2026-09', 37, '501858', '', 'Dharamraaz Construction', 'Raj Kumar Tiwari', '', '8298589171', '20AKNPT6419R1ZE', 'Regular', '', 'No', 'Tiwari.raj', 'Hunk@1991', '', '20-10-2026', '12-10-2026', '', '', '', 'Karunesh Kumar', '2026-12-09 07:36:09', '2026-12-09 07:36:09'),
(125, NULL, '2026-09', 38, '501857', '', 'Takshak Constructionservices Pvt Ltd', 'Takshak Constructionservices Pvt Ltd', 'vikashtripathi2007@gmail.com', '8188888048', '09AAKCT0443P1ZT', 'Regular', 'vikashtripathi2007@gmail.com', 'No', 'TAKSHAKJULY_23', 'Hari@#2014', 'vikashtripathi2007@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 07:36:09', '2026-12-09 07:36:09'),
(126, NULL, '2026-09', 39, '501856', '', 'Prabhat Kumar', 'Kap Swift', 'prabhat.kumar88855@gmail.com', '9955588863', '10AZRPK8957A1ZA', 'Regular', 'prabhat.kumar88855@gmail.com', 'No', 'Neptune_76', 'Kap#78900', 'prabhat.kumar88855@gmail.com', '20-10-2026', '11-10-2026', '', '', '', 'Karunesh Kumar', '2026-12-09 07:36:09', '2026-12-09 07:36:09'),
(127, NULL, '2026-09', 40, '501855', '', 'Pradyuman Kumar?', 'Yesh Group & Industries', 'amangstsuvidha@gmail.com', '8340363175', '10GKPPK0161K2Z6', 'Regular', 'amangstsuvidha@gmail.com', 'No', 'Yushgroup_indus', 'Raman@1993', 'amangstsuvidha@gmail.com', '29-10-2026', '11-10-2026', '', '', '', 'Karunesh Kumar', '2026-12-09 07:36:09', '2026-12-09 07:36:09'),
(128, NULL, '2026-09', 41, '501854', '', 'Lovely Kumari', 'Shiristi Architectural & Survey Solutions', 'amangstsuvidha@gmail.com', '8340363175', '10IVCPK1960C1Z4', 'Regular', 'amangstsuvidha@gmail.com', 'No', 'lovelypraduman_', 'Aman@2050', 'amangstsuvidha@gmail.com', '29-10-2026', '11-10-2026', '', '', '', 'Karunesh Kumar', '2026-12-09 07:36:09', '2026-12-09 07:36:09'),
(129, NULL, '2026-09', 42, '501811', '', 'Kamlendu Kumar', 'Sonu Medico', 'sonukamlendu72@gmail.com', '7294858886', '10FVGPK3346P1ZC', 'Regular', 'sonukamlendu72@gmail.com', 'No', 'Sonumedico_', 'Sonu#2026', 'sonukamlendu72@gmail.com', '27-10-2026', '27-10-2026', '', '', '', 'Karunesh Kumar', '2026-12-09 07:36:09', '2026-12-09 07:36:09'),
(130, NULL, '2026-09', 43, '501853', '', 'Bharat Bhushan Yadav', 'Mahaveer Construction', 'mahvirco@gmail.com', '9630092444', '23ADIPY6903D1ZJ', 'Regular', 'mahvirco@gmail.com', 'No', 'AA230924001134S', 'Bharat@2026', 'mahvirco@gmail.com', '24-10-2026', '24-10-2026', '', '', '', 'Karunesh Kumar', '2026-12-09 07:36:09', '2026-12-09 07:36:09'),
(131, NULL, '2026-09', 44, '501852', '', 'Lovely Kumari', 'Maa Manju Construction Group', 'mmcgroup731@gmail.com', '8340363175', '10IVCPK1960C2Z3', 'Regular', 'mmcgroup731@gmail.com', 'No', 'mmcgroup', 'Pradyu@12345678', 'mmcgroup731@gmail.com', '29-10-2026', '11-10-2026', '', '', '', 'Karunesh Kumar', '2026-12-09 07:36:09', '2026-12-09 07:36:09'),
(132, NULL, '2026-09', 45, '', '', 'Karunesh Kumar', 'Karunesh Kumar And Associatess', 'karunesh.cma@outlook.com', '9097047484', '10DJZPK5889N1Z3', 'Regular', 'karunesh.cma@outlook.com', 'No', 'pragyaan_170824', 'Kumar@123', 'karunesh.cma@outlook.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 07:36:09', '2026-12-09 07:36:09'),
(133, NULL, '2026-09', 46, '501851', '', 'Raj Kumar Tiwari', 'Dharamraaz Food Insustries Private Limited', 'dharamraazfoodindustries@gmail.com', '9031000514', '10AAJCD6692H1ZL', 'Regular', 'dharamraazfoodindustries@gmail.com', 'No', 'DFI_2022', 'Hunk#2026', 'dharamraazfoodindustries@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 07:36:09', '2026-12-09 07:36:09'),
(134, NULL, '2026-09', 47, '501850', '', 'Raj Kumar Tiwari', 'Dharamraaz Constructions Private Limited', 'dharamraazconstruction@gmail.com', '8298589171', '10AALCD3230F1ZB', 'Regular', 'dharamraazconstruction@gmail.com', 'No', 'Dharamraj_1989', 'Raj#2027', 'dharamraazconstruction@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 07:36:09', '2026-12-09 07:36:09'),
(135, NULL, '2026-09', 48, '501814', '', 'Shashank Shekhar', 'Agadhanimus Technologies Private Limited', 'agadhanimus108@gmail.com', '9168299013', '10AATCA9513G1ZQ', 'Regular', 'agadhanimus108@gmail.com', 'No', 'agadhanimus', 'Karira@123456', 'agadhanimus108@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 07:36:09', '2026-12-09 07:36:09'),
(136, NULL, '2026-09', 49, '501849', '', 'Anshraj Infraproject Private Limited', 'Anshraj Infraproject Private Limited', 'p.pappuyadav7832@gmail.com', '8541011734', '10ABCCA1118R1ZX', 'Regular', 'p.pappuyadav7832@gmail.com', 'No', 'Anshraj_1990', 'Pappu@2026', 'p.pappuyadav7832@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 07:36:09', '2026-12-09 07:36:09'),
(137, NULL, '2026-09', 50, '501848', '', 'Pushpraj Kumar', 'Kiran Travels And Services', 'pushprajkmr453@gmail.com', '9471891223', '10FNNPK5491Q1Z9', 'Regular', 'pushprajkmr453@gmail.com', 'No', 'Push_raj2025', 'Pushp@2026', 'pushprajkmr453@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 07:36:09', '2026-12-09 07:36:09'),
(138, NULL, '2026-09', 51, '501847', '', 'Arohi Enterprises', 'Arohi Enterprises', '', '9334678397', '10IWTPK6488R1Z9', 'Regular', '', 'No', 'Anjalinandu', 'Nandu#12345678', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 07:36:09', '2026-12-09 07:36:09'),
(139, NULL, '2026-09', 52, '501806', '', 'Nandu Sameer Hardware', 'Nandu Sameer Hardware', '', '9334678397', '10AMYPK4814C1Z9', 'Regular', '', 'No', 'Sameerhardware1', 'Nandu@123456', '', '20-10-2026', '11-10-2026', '', '', '', 'Karunesh Kumar', '2026-12-09 07:36:09', '2026-12-09 07:36:09'),
(140, NULL, '2026-09', 53, '501846', '', 'esh', 'Raw Engineering Works', '', '8340363175', '10PLTPK1608H1ZX', 'Regular', '', 'No', 'Kumarpradyu123', 'Pradyu@123456', '', '29-10-2026', '11-10-2026', '', '', '', 'Karunesh Kumar', '2026-12-09 07:36:09', '2026-12-09 07:36:09'),
(141, NULL, '2026-09', 54, '501845', '', 'Rajnish Ranjan Tiwari', 'Rajnish Ranjan Tiwari', '', '7250678997', '10AOIPT6390N1ZE', 'Regular', '', 'No', 'TIWARI-TRADER25', 'Raj#2027', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 07:36:09', '2026-12-09 07:36:09'),
(142, NULL, '2026-09', 55, '501808', '', 'Sandhya Mishra', 'Sandhya Hightech Private Limited', 'sandhyamishraa1989@gmail.com', '9608932890', '10ABQCS4894J1ZS', 'Regular', 'sandhyamishraa1989@gmail.com', 'Yes', 'Shvlkk_2025', 'Sandhya@2026', 'sandhyamishraa1989@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 07:36:09', '2026-12-09 07:36:09'),
(143, NULL, '2026-09', 56, '501809', '', 'Shankar Ray', 'Vishwakarma Alminium & Glass', 'shankarray150389@gmail.com', '8779543688', '10EYWPR0603C2ZO', 'Regular', 'shankarray150389@gmail.com', 'Yes', 'Shankar_Ray', 'Roy@1503', 'shankarray150389@gmail.com', '11/3/2026', '13-10-2026', '', '', '', 'Karunesh Kumar', '2026-12-09 07:36:09', '2026-12-09 07:36:09'),
(144, NULL, '2026-09', 57, '501810', '', 'Sanjeev kumar lal', 'Atulyaa Travels', 'sanjiiblall@gmail.com', '7079154555', '10ABEPL4842J1ZW', 'Regular', 'sanjiiblall@gmail.com', 'Yes', 'ATULYA_13122025', 'Ram@1947', 'sanjiiblall@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 07:36:09', '2026-12-09 07:36:09'),
(145, NULL, '2026-09', 58, '501844', '', 'Rani Devi', 'New Jaiswal Trading', 'ranijaisawal1987@gmail.com', '9341844869', '10ARHPD9080F1Z5', 'Comp.', 'ranijaisawal1987@gmail.com', 'Yes', 'Jaiswal_trd1', 'Tajpur@2050', 'ranijaisawal1987@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 07:36:09', '2026-12-09 07:36:09'),
(146, NULL, '2026-09', 59, '501812', '', 'Aditya Gupta', 'Aditya Enterprises', 'adityaenterprisespatna14@gmail.com', '7717723570', '10BDFPK7957K1ZB', 'Regular', 'adityaenterprisespatna14@gmail.com', 'No', 'additya.2005', 'Adit_2028', 'adityaenterprisespatna14@gmail.com', '28-10-2026', '28-10-2026', '', '', '', 'Karunesh Kumar', '2026-12-09 07:36:09', '2026-12-09 07:36:09'),
(147, NULL, '2026-09', 60, '501843', '', 'Baikunth Yadav', 'Baikunth Yadav', 'bk6126460@gmail.com', '8252123158', '10AFFPY6517A3ZR', 'Regular', 'bk6126460@gmail.com', 'No', 'baikunth-yadav', 'Modi@2048', 'bk6126460@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 07:36:09', '2026-12-09 07:36:09'),
(148, NULL, '2026-09', 61, '501842', '', 'Rahul Ranjan', 'Rahul Ranjan', '', '9709964147', '10CJFPR2412H1ZP', 'Regular', '', 'No', 'Ranjan_4636', 'Rahul@47', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 07:36:09', '2026-12-09 07:36:09'),
(149, NULL, '2026-09', 62, '501841', '', 'Navlesh kumar yadav', 'Jai mata di enterprises and Traders', 'jmdeat@yahoo.com', '9006783626', '10AKOPY1131G1ZD', 'Regular', 'jmdeat@yahoo.com', 'Yes', 'jmd_13122025', 'Mata@1234', 'jmdeat@yahoo.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 07:36:09', '2026-12-09 07:36:09');
INSERT INTO `gst_compliance_records` (`id`, `record_code`, `compliance_month`, `s_no`, `client_code`, `portal_password`, `client_name`, `trade_name`, `email_id`, `mobile_no`, `gstin`, `d_type`, `r_type`, `app_14a`, `portal_id_2`, `password_2`, `otp_mail`, `gstr3b_status`, `gstr1_status`, `tds_status`, `cmp08_status`, `bill_status`, `created_by`, `created_at`, `updated_at`) VALUES
(150, NULL, '2026-09', 63, '501840', '', 'UNIVERSUS CHEMISTRY PRIVATE LIMITED', 'UNIVERSUS CHEMISTRY PRIVATE LIMITED', 'universus.chemistry@yahoo.com', '8210080586', '10AADCU9992M1ZQ', 'Regular', 'universus.chemistry@yahoo.com', 'Yes', 'Krishnadeo_25', 'Neel@2026', 'universus.chemistry@yahoo.com', '20-10-2026', '11-10-2026', '', '', '', 'Karunesh Kumar', '2026-12-09 07:36:09', '2026-12-09 07:36:09'),
(151, NULL, '2026-09', 64, '501805', '', 'AJIT KUMAR YADAV', 'NEW RAJDHANI SANITARY EMPORIUM', 'ajitkumaryadav750@gmail.com', '9110940857', '10APQPY2150Q1ZB', 'Regular', 'ajitkumaryadav750@gmail.com', 'No', 'Neptunegst_75', '', 'ajitkumaryadav750@gmail.com', '27-10-2026', '11-10-2026', '', '', '', 'Karunesh Kumar', '2026-12-09 07:36:09', '2026-12-09 07:36:09'),
(152, NULL, '2026-09', 65, '501813', '', 'RACHITA KUMARI', 'DIVYAKANHA FASHI0N WORLD', 'cmatheuntoldstory@gmail.com', '9341711466', '10QGMPK5040J1Z7', 'Regular', 'cmatheuntoldstory@gmail.com', 'Yes', 'DIVYA_FASION', 'Divya@2026', 'cmatheuntoldstory@gmail.com', '15-10-2026', '15-10-2026', '', '', '', 'Karunesh Kumar', '2026-12-09 07:36:09', '2026-12-09 07:36:09'),
(153, NULL, '2026-09', 66, '501839', '', 'Deepak narayan', 'Narayana Services', 'dd686872@gmail.com', '8210503404', '10BFVPN9108M1ZX', 'Regular', 'dd686872@gmail.com', '', 'deepaknr2026', 'Deep@2026', 'dd686872@gmail.com', '28-10-2026', '28-10-2026', '', '', '', 'Karunesh Kumar', '2026-12-09 07:36:09', '2026-12-09 07:36:09'),
(154, NULL, '2026-09', 67, '501838', '', 'SONU KUMAR', 'M/S SHANVI TOUR AND TRAVELS', 'sk8926337@gmail.com', '7480088161', '10GHHPK6825F1ZI', 'Regular', 'sk8926337@gmail.com', 'Yes', 'Neptune.71', 'Game@2026', 'sk8926337@gmail.com', '27-10-2026', '27-10-2026', '', '', '', 'Karunesh Kumar', '2026-12-09 07:36:09', '2026-12-09 07:36:09'),
(155, NULL, '2026-09', 68, '501837', '', 'Arvind Kumar', 'M/S As Energy Service', 'erarvind23@gmail.com', '9131128272', '10FJTPK3098H1ZV', 'Regular', 'erarvind23@gmail.com', 'Yes', 'Arvin_1205', 'Arvind@1205', 'erarvind23@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 07:36:09', '2026-12-09 07:36:09'),
(156, NULL, '2026-09', 69, '501820', '', 'Aman Kumar', 'M/S Aman Kumar', 'aman.yadavk1998@gmail.com', '8709356739', '10GZTPK9863H1ZP', 'Regular', 'aman.yadavk1998@gmail.com', 'Yes', 'dinesh_9863', 'Hunk@2026', 'aman.yadavk1998@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 07:36:09', '2026-12-09 07:36:09'),
(157, NULL, '2026-09', 70, '501836', '', 'ABDUL KARIM', 'Modern Electronica', 'abdulkarim887733@gmail.com', '7986674398', '10DOHPK3393Q1ZI', 'Regular', 'abdulkarim887733@gmail.com', 'Yes', 'Karim.887733', 'K@rim1569', 'abdulkarim887733@gmail.com', '20-10-2026', '20-10-2026', '', '', '', 'Karunesh Kumar', '2026-12-09 07:36:09', '2026-12-09 07:36:09'),
(158, NULL, '2026-09', 71, '501835', '', 'DOLLY SINHA', 'Neelvi', 'neelvi.theblingvows@gmail.com', '9279772828', '10DHCPS5898Q1ZG', 'Regular', 'neelvi.theblingvows@gmail.com', 'Yes', 'Neel_060725', 'Neelvi@2026', 'neelvi.theblingvows@gmail.com', '11-10-2026', '11-10-2026', '', '', '', 'Karunesh Kumar', '2026-12-09 07:36:09', '2026-12-09 07:36:09'),
(159, NULL, '2026-09', 72, '501834', '', 'DOLLY SINHA', 'NEELVI', 'neelvi.theblingvows@gmail.com', '9279772828', '09DHCPS5898Q1ZZ', 'Regular', 'neelvi.theblingvows@gmail.com', 'Yes', 'Neelvi_09', 'Neelvi@09', 'neelvi.theblingvows@gmail.com', 'Closed', 'Closed', '', '', '', 'Karunesh Kumar', '2026-12-09 07:36:09', '2026-12-09 07:36:09'),
(160, NULL, '2026-09', 73, '501833', '', 'Sushant Kumar', 'HeliWind Energy Solution', 'sushantmail198@gmail.com', '8544247902', '10CICPK9758H2Z5', 'Regular', 'sushantmail198@gmail.com', 'Yes', 'Heliwind_2026', 'Sushant@123', 'sushantmail198@gmail.com', '20-10-2026', '11-10-2026', '', '', '', 'Karunesh Kumar', '2026-12-09 07:36:09', '2026-12-09 07:36:09'),
(161, NULL, '2026-09', 74, '501832', '', 'MANOJ KUMAR', 'MANOJ KUMAR', 'manojkumarsingh1960@gmail.com', '9431877758', '10ALMPK2578A1ZI', 'Regular', 'manojkumarsingh1960@gmail.com', 'Yes', 'ManoJ_Eng01', 'Manoj@00111950', 'manojkumarsingh1960@gmail.com', '20-10-2026', '10-01-1900', '', '', '', 'Karunesh Kumar', '2026-12-09 07:36:09', '2026-12-09 07:36:09'),
(162, NULL, '2026-09', 75, '501831', '', 'ATULYAA TRAVELS PRIVATE LIMITED', 'ATULYAA TRAVELS PRIVATE LIMITED', 'atulyaatravels@yahoo.com', '7079154555', '', 'Regular', 'atulyaatravels@yahoo.com', 'Yes', 'Atulya_1416', 'Atulya@1416', 'atulyaatravels@yahoo.com', '27-10-2026', '27-10-2026', '', '', '', 'Karunesh Kumar', '2026-12-09 07:36:09', '2026-12-09 07:36:09'),
(163, NULL, '2026-09', 76, '501830', '', 'ABHISHEK KUMAR', 'ABHISHEK ENTERPRISES', 'abhishekgst10@gmail.com', '9470265052', '10DPBPK1183K2Z5', 'Regular', 'abhishekgst10@gmail.com', 'No', 'abhishekrupas', 'Patna@2026', 'abhishekgst10@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 07:36:09', '2026-12-09 07:36:09'),
(164, NULL, '2026-09', 77, '501829', '', 'MUKUL KUMAR PANDEY', 'MUKUL KUMAR PANDEY', '', '9304698005', '10DAVPP9004D1ZR', 'Regular', '', 'No', 'Mukul-7000', 'Pandey@2005', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 07:36:09', '2026-12-09 07:36:09'),
(165, NULL, '2026-09', 78, 'XX', '', 'Sumit Kumar Sah', 'NISHA TRENDS & COLLECTION', 'sumitsah2056@gmail.com', '8825149866', '10OVVPS5424N1ZL', 'Regular', 'sumitsah2056@gmail.com', 'Yes', 'Nisha_5424N', 'Nisha@5424', 'sumitsah2056@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 07:36:09', '2026-12-09 07:36:09'),
(166, NULL, '2026-09', 79, '501828', '', 'NITU KUMARI MISHRA', 'SHIVNIT', 'shivamtiwari.79846@gmail.com', '8210774726', '10AKCPT1005A1Z9', 'Regular', 'shivamtiwari.79846@gmail.com', 'Yes', 'Shivnit_2026', 'Shivnit@2026', 'shivamtiwari.79846@gmail.com', '22-10-2026', '11-10-2026', '', '', '', 'Karunesh Kumar', '2026-12-09 07:36:09', '2026-12-09 07:36:09'),
(167, NULL, '2026-09', 80, '501827', '', 'GRIN METAUX INDUSTRIES PRIVATE LIMITED', 'GRIN METAUX INDUSTRIES PRIVATE LIMITED', 'grinmetaux@gmail.com', '7004401261', '20AANCG2375G1ZR', 'Regular', 'grinmetaux@gmail.com', 'No', 'grin2406', 'Grin@25082026', 'grinmetaux@gmail.com', '27-10-2026', '26-10-2026', '', '', '', 'Karunesh Kumar', '2026-12-09 07:36:09', '2026-12-09 07:36:09'),
(168, NULL, '2026-09', 81, '501826', '', 'PUJA KUMARI', 'P-TRUST SOLUTIONS', 'ptrustsolutions01@gmail.com', '8004894402', '10MVFPK0901E1Z6', 'Regular', 'ptrustsolutions01@gmail.com', 'Yes', 'PTRUST_0901E', 'Ptrust@0901', 'ptrustsolutions01@gmail.com', '20-10-2026', '11-10-2026', '', '', '', 'Karunesh Kumar', '2026-12-09 07:36:09', '2026-12-09 07:36:09'),
(169, NULL, '2026-09', 82, '', '', 'Neelvi', '', '', '', '', 'Regular', '', 'No', 'Neelvi_8875', 'Neelvi@890', '', '24-10-2026', '11-10-2026', '', '', '', 'Karunesh Kumar', '2026-12-09 07:36:09', '2026-12-09 07:36:09'),
(170, NULL, '2026-09', 83, '', '', 'GRIN METAUX INDUSTRIES PRIVATE LIMITED', 'GRIN METAUX INDUSTRIES PRIVATE LIMITED', 'grinmetaux@gmail.com', '9110032612', '20AANCG2375G1ZR', 'Regular', 'grinmetaux@gmail.com', 'No', 'Green_JH20', 'Green@jh20', 'grinmetaux@gmail.com', '27-10-2026', '27-10-2026', '', '', '', 'Karunesh Kumar', '2026-12-09 07:36:09', '2026-12-09 07:36:09'),
(171, NULL, '2026-09', 84, '', '', 'JITENDRA KUMAR', 'JITENDRA KUMAR', 'jitendrak04021973@gmail.com', '9470641179', '10AHAPK7851Q2Z3', '', 'jitendrak04021973@gmail.com', '', 'KUMAR.JITENDAR', 'Jitendra@890', 'jitendrak04021973@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 07:36:09', '2026-12-09 07:36:09'),
(172, NULL, '2026-10', 88, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 08:52:50', '2026-12-09 08:52:50'),
(173, NULL, '2026-12', 1, '501884', '', 'Raj Kumar Tiwari', 'Dharamraaz Construction', 'raj.archon@gmail.com', '8298589171', '10AKNPT6419R1ZF', 'Regular', 'raj.archon@gmail.com', 'No', 'Dharamraaz_cons', 'Raj@12345', 'raj.archon@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 11:10:25', '2026-12-09 11:10:25'),
(174, NULL, '2026-12', 2, '501801', '', 'Pramod Kumar Tiwari', 'Aakash Security Force', 'pktiwary1@gmail.com', '9835671007', '10AFYPT2643D1ZE', 'Regular', 'pktiwary1@gmail.com', 'No', 'akash1_00', 'Patna_2026', 'pktiwary1@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 11:10:25', '2026-12-09 11:10:25'),
(175, NULL, '2026-12', 3, '501883', '', 'Pramod Kumar Tiwari', 'Laxmi Travel Agency', 'pktiwary1@gmail.com', '9835671007', '10AFYPT2643D2ZD', 'Regular', 'pktiwary1@gmail.com', 'No', 'laxmi1_001', 'Patna_2026', 'pktiwary1@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 11:10:25', '2026-12-09 11:10:25'),
(176, NULL, '2026-12', 4, '501803', '', 'Digvijay Kumar', 'R.D Enterprises', 'digvijaykumar40@gmail.com', '7903099304', '10AGYPC4309E1ZS', 'Regular', 'digvijaykumar40@gmail.com', 'No', 'R.D_enterprises', 'Diggi@890', 'digvijaykumar40@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 11:10:25', '2026-12-09 11:10:25'),
(177, NULL, '2026-12', 5, '501815', '', 'Ajit Kumar', 'Adbiocare', 'neptune.gst@gmail.com', '9431074324', '10AODPK4943F1ZE', 'Regular', 'neptune.gst@gmail.com', 'No', 'CMAPHARMA_2018', 'Ajit@2031', 'neptune.gst@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 11:10:25', '2026-12-09 11:10:25'),
(178, NULL, '2026-12', 6, '501816', '', 'Abhay Kumar', 'Sai Medico', 'abhaykr260@gmail.com', '9431002643', '10AVIPK1698K1ZE', 'Regular', 'abhaykr260@gmail.com', 'No', 'Neptunegst_34', 'Gst@2026', 'abhaykr260@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 11:10:25', '2026-12-09 11:10:25'),
(179, NULL, '2026-12', 7, '501882', '', 'Reshma Kumari', 'Bhagyamani Traders', 'tradersbhagyamani@gmail.com', '7061054034', '10FVYPK3224E1ZO', 'Regular', 'tradersbhagyamani@gmail.com', 'No', 'Neptunegst_38', 'Reshma@890', 'tradersbhagyamani@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 11:10:25', '2026-12-09 11:10:25'),
(180, NULL, '2026-12', 8, '501881', '', 'Pyzer Medijourney Private Limited', 'Pyzer Medijourney Private Limited', 'priyanka2624@gmail.com', '9334836433', '10AAKCP1728M1ZE', 'Regular', 'priyanka2624@gmail.com', 'No', 'Pyzer_123', 'Pyzer@345', 'priyanka2624@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 11:10:25', '2026-12-09 11:10:25'),
(181, NULL, '2026-12', 9, '501880', '', 'Tnn Infrastructure Private Limited', 'Tnn Infrastructure Private Limited', '', '8210236004', '10AAHCT2277L1Z9', 'Regular', '', 'No', 'tnn_ifrast', 'Mishra@2026', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 11:10:25', '2026-12-09 11:10:25'),
(182, NULL, '2026-12', 10, '501879', '', 'Vandana Kumari', 'Jai Sai Enterprises', 'neptune.gst@gmail.com', '7091386186', '10FSTPK1302M1ZR', 'Regular', 'neptune.gst@gmail.com', 'No', 'Neptune_60', 'Hunk#2026', 'neptune.gst@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 11:10:25', '2026-12-09 11:10:25'),
(183, NULL, '2026-12', 11, '501878', '', 'Preeti Tripathi', 'Takshak Enterprises', 'vikashtripathi2007@gmail.com', '8188888048', '10AMLPM0456F2ZF', 'Regular', 'vikashtripathi2007@gmail.com', 'No', 'Takshak.1', 'Gst@2026', 'vikashtripathi2007@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 11:10:25', '2026-12-09 11:10:25'),
(184, NULL, '2026-12', 12, '501877', '', 'Prabhakar Kumar', 'Maa Vaishno Traders', 'maavaishnao2021@gmail.com', '8409146332', '10BMVPK9154P1Z9', 'Regular', 'maavaishnao2021@gmail.com', 'No', 'gtspkumar', 'Ram@123456789', 'maavaishnao2021@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 11:10:25', '2026-12-09 11:10:25'),
(185, NULL, '2026-12', 13, '501876', '', 'Avanish Kumar', 'Balchandra Enterprises', 'manyadavk19@gmail.com', '9472979464', '10IDMPK4771D1ZM', 'Regular', 'manyadavk19@gmail.com', 'No', 'Avanish_20', 'Manish@2030', 'manyadavk19@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 11:10:25', '2026-12-09 11:10:25'),
(186, NULL, '2026-12', 14, '501875', '', 'New Akash Security Force', 'New Akash Security Force', 'nasfpatna@gmail.com', '7004216757', '10AAHCN0171F1Z3', 'Regular', 'nasfpatna@gmail.com', 'No', 'Nasf_001', 'Gst@2026', 'nasfpatna@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 11:10:25', '2026-12-09 11:10:25'),
(187, NULL, '2026-12', 15, '501874', '', 'Ajay Kumar Singh', 'Kanha Motors', 'neptune.gst@gmail.com', '9798753171', '10DYAPS1707P1ZD', 'Regular', 'neptune.gst@gmail.com', 'No', 'Kanha_71', 'Kanha@2045', 'neptune.gst@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 11:10:25', '2026-12-09 11:10:25'),
(188, NULL, '2026-12', 16, '501873', '', 'Bashishtha Prasad', 'Express Enterprises', 'bashishthaprasad2202@gmail.com', '9304499206', '10BUXPP0581K1Z7', 'Regular', 'bashishthaprasad2202@gmail.com', 'No', 'express_1920', 'Gst@2026', 'bashishthaprasad2202@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 11:10:25', '2026-12-09 11:10:25'),
(189, NULL, '2026-12', 17, '501872', '', 'Harsh Hilarian Sah', 'Samridhi Engineering & Infratech', '', '8285830091', '10BLXPS6923B1ZZ', 'Regular', '', 'No', 'Blxps6923b.', 'Sachin@051', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 11:10:25', '2026-12-09 11:10:25'),
(190, NULL, '2026-12', 18, '501871', '', 'Navneet Kumar (Prop)', 'Manav Digital Enterprises', 'manavdigitalpatna@gmail.com', '8252261511', '', 'Regular', 'manavdigitalpatna@gmail.com', 'No', 'Manavdigital', 'Manav@2026', 'manavdigitalpatna@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 11:10:25', '2026-12-09 11:10:25'),
(191, NULL, '2026-12', 19, '501802', '', 'Pradyuman Kumar', 'Pradyuman Enterprises', 'pradyumankumar71061@gmail.com', '8340863175', '10GKPPK0161K1Z7', 'Regular', 'pradyumankumar71061@gmail.com', 'r', 'pradyuman_654', 'Sudha#2027', 'pradyumankumar71061@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 11:10:25', '2026-12-09 11:10:25'),
(192, NULL, '2026-12', 20, '501870', '', 'Mamta Devi', 'Hari Om Enterprises', 'maavaishnao2021@gmail.com', '9717293747', '06ESFPD5283M1ZE', 'Regular', 'maavaishnao2021@gmail.com', 'No', 'Omhari_007', 'Hari@12345', 'maavaishnao2021@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 11:10:25', '2026-12-09 11:10:25'),
(193, NULL, '2026-12', 21, '501869', '', 'Nikhil Kumar', 'Nirkaya Private Limited', 'nik.mittra@gmail.com', '9523778897', '10AAHCN6398Q1ZR', 'Regular', 'nik.mittra@gmail.com', 'No', 'NIRKAYA621', 'Gst@2026', 'nik.mittra@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 11:10:25', '2026-12-09 11:10:25'),
(194, NULL, '2026-12', 22, '501868', '', 'Uday Kumar', 'Shrishant Enterprises', 'udaykumar44asc@gmail.com', '7654455290', '10CPCPK9997P1Z2', 'Regular', 'udaykumar44asc@gmail.com', 'No', 'Shri_ent001', 'Hunk_2026', 'udaykumar44asc@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 11:10:25', '2026-12-09 11:10:25'),
(195, NULL, '2026-12', 23, '501867', '', 'Ajay Kumar', 'Patliputra Automobile', 'patliputraautomobile37@gmail.com', '9334135858', '10CBTPK7915A1ZV', 'Regular', 'patliputraautomobile37@gmail.com', 'No', 'Ajay_7915', 'Ajay@2025', 'patliputraautomobile37@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 11:10:25', '2026-12-09 11:10:25'),
(196, NULL, '2026-12', 24, '501866', '', 'Sunil Kumar Singh', 'Swadha Enterprises', 'sunilbhz@rediffmail.com', '9431045261', '10ATUPS6152N1Z1', 'Regular', 'sunilbhz@rediffmail.com', 'No', 'Dev_muni01', 'Anil@12345', 'sunilbhz@rediffmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 11:10:25', '2026-12-09 11:10:25'),
(197, NULL, '2026-12', 25, '501865', '', 'Pappu Yadav', 'Pappu Yadav', 'p.pappuyadav7832@gmail.com', '8541011734', '10ALVPY8925A1ZS', 'Regular', 'p.pappuyadav7832@gmail.com', 'No', 'PAPPUY2019', 'Pappu@89000', 'p.pappuyadav7832@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 11:10:25', '2026-12-09 11:10:25'),
(198, NULL, '2026-12', 26, '501864', '', 'Dharmendra Kumar', 'Maa Vaishnavi Enterprises', 'dharmendranchala@gmail.com', '9955863007', '10FOXPK4638L1ZC', 'Regular', 'dharmendranchala@gmail.com', 'No', 'Maa_dk01', 'Mve@12345678', 'dharmendranchala@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 11:10:25', '2026-12-09 11:10:25'),
(199, NULL, '2026-12', 27, 'xx', '', 'Menka Kumari', 'The Dreams', 'aaditienterprises147@gmail.com', '7542008745', '10BWMPK7099E1ZD', 'Regular', 'aaditienterprises147@gmail.com', 'No', 'Drms_2022', 'Dream@123', 'aaditienterprises147@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 11:10:25', '2026-12-09 11:10:25'),
(200, NULL, '2026-12', 28, '501807', '', 'Sanjeev Kumar', 'Shree Krishna Enterprises', 'sanjeevchaudhary488@gmail.com', '8002661186', '10CBGPK2675C1Z5', 'Regular', 'sanjeevchaudhary488@gmail.com', 'No', 'Neptunegst_2022', 'Sanjeev%2026', 'sanjeevchaudhary488@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 11:10:25', '2026-12-09 11:10:25'),
(201, NULL, '2026-12', 29, '501863', '', 'Arun Kumar', 'Greater Pradhan Sevices', 'arun27610@gmail.com', '9934909004', '10AUGPK9937N1Z6', 'Regular', 'arun27610@gmail.com', 'No', 'gps-2574', 'Arun#2027', 'arun27610@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 11:10:25', '2026-12-09 11:10:25'),
(202, NULL, '2026-12', 30, '501804', '', 'Dipti Kumari', 'Divisha Enterprises', 'deeptigupta9534@gmail.com', '8877577223', '10DYPPK3872N1ZW', 'Regular', 'deeptigupta9534@gmail.com', 'No', 'Divisha_99', 'Divi#2031', 'deeptigupta9534@gmail.com', '', '', '', '', 'Bill Sent', 'Karunesh Kumar', '2026-12-09 11:10:25', '2026-12-09 11:10:25'),
(203, NULL, '2026-12', 31, '501817', '', 'Chhotelal Sahni', 'Chhotelal Sahni', 'chhotelalsahni5580@gmail.com', '9708241320', '10FPAPS1731E1ZG', 'Regular', 'chhotelalsahni5580@gmail.com', 'No', 'Chhotelal5580', 'Hareram@12345', 'chhotelalsahni5580@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 11:10:25', '2026-12-09 11:10:25'),
(204, NULL, '2026-12', 32, '501862', '', 'Siddhi Vinayak Enterprises', 'Siddhi Vinayak Enterprises', 'crazybablu87@gmail.com', '9123240896', '10AETFS2881J1ZM', 'Regular', 'crazybablu87@gmail.com', 'No', 'Siddhi_0896', 'Hunter#1234', 'crazybablu87@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 11:10:25', '2026-12-09 11:10:25'),
(205, NULL, '2026-12', 33, '501861', '', 'Renu Kumari', 'Deepak Narayan', 'pradhanpriyanshu03@gmail.com', 'RIWA', '10BSEPK3516J1Z4', 'Regular', 'pradhanpriyanshu03@gmail.com', 'No', 'Deepak_3516', 'Renu@2026', 'pradhanpriyanshu03@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 11:10:25', '2026-12-09 11:10:25'),
(206, NULL, '2026-12', 34, '501860', '', 'Ujjwal Kumar Gupta', 'Unniversal', 'universalsolution2022@gmail.com', '9934910832', '10APJPG9587Q2Z4', 'Regular', 'universalsolution2022@gmail.com', 'No', 'Univer_87', 'Ujjwal@123', 'universalsolution2022@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 11:10:25', '2026-12-09 11:10:25'),
(207, NULL, '2026-12', 35, '501821', '', 'Deepak Kumar Jha', 'Deepak Enterprises', 'deepak2022ent@gmail.com', '7004089090', '10BEXPJ0296K1Z6', 'Regular', 'deepak2022ent@gmail.com', 'No', 'Deep_ak23', 'Deep@2026', 'deepak2022ent@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 11:10:25', '2026-12-09 11:10:25'),
(208, NULL, '2026-12', 36, '501859', '', 'Pradeep Kumar Chaudhary', 'Jaiswal Traders', 'pradeepchaudhary564@gmail.com', '7004370875', '10BSVPC0107Q1ZS', 'Comp.', 'pradeepchaudhary564@gmail.com', 'No', 'pradepjas_2023', 'Raman_2025', 'pradeepchaudhary564@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 11:10:25', '2026-12-09 11:10:25'),
(209, NULL, '2026-12', 37, '501858', '', 'Dharamraaz Construction', 'Raj Kumar Tiwari', '', '8298589171', '20AKNPT6419R1ZE', 'Regular', '', 'No', 'Tiwari.raj', 'Hunk@1991', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 11:10:25', '2026-12-09 11:10:25'),
(210, NULL, '2026-12', 38, '501857', '', 'Takshak Constructionservices Pvt Ltd', 'Takshak Constructionservices Pvt Ltd', 'vikashtripathi2007@gmail.com', '8188888048', '09AAKCT0443P1ZT', 'Regular', '', 'No', 'TAKSHAKJULY_23', 'Hari@#2014', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 11:10:25', '2026-12-09 11:10:25'),
(211, NULL, '2026-12', 39, '501856', '', 'Prabhat Kumar', 'Kap Swift', 'prabhat.kumar88855@gmail.com', '9955588863', '10AZRPK8957A1ZA', 'Regular', 'prabhat.kumar88855@gmail.com', 'No', 'Neptune_76', 'Kap#78900', 'prabhat.kumar88855@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 11:10:25', '2026-12-09 11:10:25'),
(212, NULL, '2026-12', 40, '501855', '', 'Pradyuman Kumar?', 'Yesh Group & Industries', 'amangstsuvidha@gmail.com', '8340363175', '10GKPPK0161K2Z6', 'Regular', 'amangstsuvidha@gmail.com', 'No', 'Yushgroup_indus', 'Yash@123', 'amangstsuvidha@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 11:10:25', '2026-12-09 11:10:25'),
(213, NULL, '2026-12', 41, '501854', '', 'Lovely Kumari', 'Shiristi Architectural & Survey Solutions', 'amangstsuvidha@gmail.com', '8340363175', '10IVCPK1960C1Z4', 'Regular', 'amangstsuvidha@gmail.com', 'No', 'lovelypraduman_', 'Aman@2050', 'amangstsuvidha@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 11:10:25', '2026-12-09 11:10:25'),
(214, NULL, '2026-12', 42, '501811', '', 'Kamlendu Kumar', 'Sonu Medico', 'sonukamlendu72@gmail.com', '7294858886', '10FVGPK3346P1ZC', 'Regular', 'sonukamlendu72@gmail.com', 'No', 'Sonumedico_', 'Sonu#2026', 'sonukamlendu72@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 11:10:25', '2026-12-09 11:10:25'),
(215, NULL, '2026-12', 43, '501853', '', 'Bharat Bhushan Yadav', 'Mahaveer Construction', 'mahvirco@gmail.com', '9630092444', '23ADIPY6903D1ZJ', 'Regular', 'mahvirco@gmail.com', 'No', 'AA230924001134S', 'Bharat@2026', 'mahvirco@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 11:10:25', '2026-12-09 11:10:25'),
(216, NULL, '2026-12', 44, '501852', '', 'Lovely Kumari', 'Maa Manju Construction Group', 'mmcgroup731@gmail.com', '8340363175', '10IVCPK1960C2Z3', 'Regular', 'mmcgroup731@gmail.com', 'No', 'mmcgroup', 'Pradyu@12345678', 'mmcgroup731@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 11:10:25', '2026-12-09 11:10:25'),
(217, NULL, '2026-12', 45, '', '', 'Karunesh Kumar', 'Karunesh Kumar And Associatess', 'karunesh.cma@outlook.com', '9097047484', '10DJZPK5889N1Z3', 'Regular', 'karunesh.cma@outlook.com', 'No', 'pragyaan_170824', 'Kumar@123', 'karunesh.cma@outlook.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 11:10:25', '2026-12-09 11:10:25'),
(218, NULL, '2026-12', 46, '501851', '', 'Raj Kumar Tiwari', 'Dharamraaz Food Insustries Private Limited', 'dharamraazfoodindustries@gmail.com', '9031000514', '10AAJCD6692H1ZL', 'Regular', 'dharamraazfoodindustries@gmail.com', 'No', 'DFI_2022', 'Hunk#2026', 'dharamraazfoodindustries@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 11:10:25', '2026-12-09 11:10:25'),
(219, NULL, '2026-12', 47, '501850', '', 'Raj Kumar Tiwari', 'Dharamraaz Constructions Private Limited', 'dharamraazconstruction@gmail.com', '8298589171', '10AALCD3230F1ZB', 'Regular', 'dharamraazconstruction@gmail.com', 'No', 'Dharamraj_1989', 'Raj#2027', 'dharamraazconstruction@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 11:10:25', '2026-12-09 11:10:25'),
(220, NULL, '2026-12', 48, '501814', '', 'Shashank Shekhar', 'Agadhanimus Technologies Private Limited', 'agadhanimus108@gmail.com', '9168299013', '10AATCA9513G1ZQ', 'Regular', 'agadhanimus108@gmail.com', 'No', 'agadhanimus', 'Karira@123456', 'agadhanimus108@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 11:10:25', '2026-12-09 11:10:25'),
(221, NULL, '2026-12', 49, '501849', '', 'Anshraj Infraproject Private Limited', 'Anshraj Infraproject Private Limited', 'p.pappuyadav7832@gmail.com', '8541011734', '10ABCCA1118R1ZX', 'Regular', 'p.pappuyadav7832@gmail.com', 'No', 'Anshraj_1990', 'Pappu@2026', 'p.pappuyadav7832@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 11:10:25', '2026-12-09 11:10:25'),
(222, NULL, '2026-12', 50, '501848', '', 'Pushpraj Kumar', 'Kiran Travels And Services', 'pushprajkmr453@gmail.com', '9471891223', '10FNNPK5491Q1Z9', 'Regular', 'pushprajkmr453@gmail.com', 'No', 'Push_raj2025', 'Pushp@2026', 'pushprajkmr453@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 11:10:25', '2026-12-09 11:10:25'),
(223, NULL, '2026-12', 51, '501847', '', 'Arohi Enterprises', 'Arohi Enterprises', '', '9334678397', '10IWTPK6488R1Z9', 'Regular', '', 'No', 'Anjalinandu', 'Nandu#12345678', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 11:10:25', '2026-12-09 11:10:25'),
(224, NULL, '2026-12', 52, '501806', '', 'Nandu Sameer Hardware', 'Nandu Sameer Hardware', '', '9334678397', '10AMYPK4814C1Z9', 'Regular', '', 'No', 'Sameerhardware1', 'Nandu@1234567', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 11:10:25', '2026-12-09 11:10:25'),
(225, NULL, '2026-12', 53, '501846', '', 'esh', 'Raw Engineering Works', '', '8340363175', '10PLTPK1608H1ZX', 'Regular', '', 'No', 'Kumarpradyu123', 'Pradyu@123456', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 11:10:25', '2026-12-09 11:10:25'),
(226, NULL, '2026-12', 54, '501845', '', 'Rajnish Ranjan Tiwari', 'Rajnish Ranjan Tiwari', '', '7250678997', '10AOIPT6390N1ZE', 'Regular', '', 'No', 'TIWARI-TRADER25', 'Raj#2027', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 11:10:25', '2026-12-09 11:10:25'),
(227, NULL, '2026-12', 55, '501808', '', 'Sandhya Mishra', 'Sandhya Hightech Private Limited', 'sandhyamishraa1989@gmail.com', '9608932890', '10ABQCS4894J1ZS', 'Regular', 'sandhyamishraa1989@gmail.com', 'Yes', 'Shvlkk_2025', 'Sandhya@2026', 'sandhyamishraa1989@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 11:10:25', '2026-12-09 11:10:25'),
(228, NULL, '2026-12', 56, '501809', '', 'Shankar Ray', 'Vishwakarma Alminium & Glass', 'shankarray150389@gmail.com', '8779543688', '10EYWPR0603C2ZO', 'Regular', 'shankarray150389@gmail.com', 'Yes', 'Shankar_Ray', 'Roy@1503', 'shankarray150389@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 11:10:25', '2026-12-09 11:10:25'),
(229, NULL, '2026-12', 57, '501810', '', 'Sanjeev kumar lal', 'Atulyaa Travels', 'sanjiiblall@gmail.com', '7079154555', '10ABEPL4842J1ZW', 'Regular', 'sanjiiblall@gmail.com', 'Yes', 'ATULYA_13122025', 'Ram@1947', 'sanjiiblall@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 11:10:25', '2026-12-09 11:10:25'),
(230, NULL, '2026-12', 58, '501844', '', 'Rani Devi', 'New Jaiswal Trading', 'ranijaisawal1987@gmail.com', '9341844869', '10ARHPD9080F1Z5', 'Comp.', 'ranijaisawal1987@gmail.com', 'Yes', 'Jaiswal_trd1', 'Tajpur@2050', 'ranijaisawal1987@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 11:10:25', '2026-12-09 11:10:25'),
(231, NULL, '2026-12', 59, '501812', '', 'Aditya Gupta', 'Aditya Enterprises', 'adityaenterprisespatna14@gmail.com', '7717723570', '10BDFPK7957K1ZB', 'Regular', 'adityaenterprisespatna14@gmail.com', 'No', 'additya.2005', 'Adit_2028', 'adityaenterprisespatna14@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 11:10:25', '2026-12-09 11:10:25'),
(232, NULL, '2026-12', 60, '501843', '', 'Baikunth Yadav', 'Baikunth Yadav', 'bk6126460@gmail.com', '8252123158', '10AFFPY6517A3ZR', 'Regular', 'bk6126460@gmail.com', 'No', 'baikunth-yadav', 'Modi@2048', 'bk6126460@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 11:10:25', '2026-12-09 11:10:25'),
(233, NULL, '2026-12', 61, '501842', '', 'Rahul Ranjan', 'Rahul Ranjan', '', '9709964147', '10CJFPR2412H1ZP', 'Regular', '', 'No', 'Ranjan_4636', 'Rahul@47', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 11:10:25', '2026-12-09 11:10:25'),
(234, NULL, '2026-12', 62, '501841', '', 'Navlesh kumar yadav', 'Jai mata di enterprises and Traders', 'jmdeat@yahoo.com', '9006783626', '10AKOPY1131G1ZD', 'Regular', 'jmdeat@yahoo.com', 'Yes', 'jmd_13122025', 'Mata@1234', 'jmdeat@yahoo.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 11:10:25', '2026-12-09 11:10:25'),
(235, NULL, '2026-12', 63, '501840', '', 'UNIVERSUS CHEMISTRY PRIVATE LIMITED', 'UNIVERSUS CHEMISTRY PRIVATE LIMITED', 'universus.chemistry@yahoo.com', '8210080586', '10AADCU9992M1ZQ', 'Regular', 'universus.chemistry@yahoo.com', 'Yes', 'Krishnadeo_25', 'Neel@2026', 'universus.chemistry@yahoo.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 11:10:25', '2026-12-09 11:10:25'),
(236, NULL, '2026-12', 64, '501805', '', 'AJIT KUMAR YADAV', 'NEW RAJDHANI SANITARY EMPORIUM', 'ajitkumaryadav750@gmail.com', '9110940857', '10APQPY2150Q1ZB', 'Regular', 'ajitkumaryadav750@gmail.com', 'No', 'Neptunegst_75', '', 'ajitkumaryadav750@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 11:10:25', '2026-12-09 11:10:25'),
(237, NULL, '2026-12', 65, '501813', '', 'RACHITA KUMARI', 'DIVYAKANHA FASHI0N WORLD', 'cmatheuntoldstory@gmail.com', '9341711466', '10QGMPK5040J1Z7', 'Regular', 'cmatheuntoldstory@gmail.com', 'Yes', 'DIVYA_FASION', 'Divya@2026', 'cmatheuntoldstory@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 11:10:25', '2026-12-09 11:10:25'),
(238, NULL, '2026-12', 66, '501839', '', 'Deepak narayan', 'Narayana Services', 'dd686872@gmail.com', '8210503404', '10BFVPN9108M1ZX', 'Regular', 'dd686872@gmail.com', '', 'deepaknr2026', 'Deep@2026', 'dd686872@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 11:10:25', '2026-12-09 11:10:25'),
(239, NULL, '2026-12', 67, '501838', '', 'SONU KUMAR', 'M/S SHANVI TOUR AND TRAVELS', 'sk8926337@gmail.com', '7480088161', '10GHHPK6825F1ZI', 'Regular', 'sk8926337@gmail.com', 'Yes', 'Neptune.71', 'Game@2026', 'sk8926337@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 11:10:25', '2026-12-09 11:10:25'),
(240, NULL, '2026-12', 68, '501837', '', 'Arvind Kumar', 'M/S As Energy Service', 'erarvind23@gmail.com', '9131128272', '10FJTPK3098H1ZV', 'Regular', 'erarvind23@gmail.com', 'Yes', 'Arvin_1205', 'Arvind@1205', 'erarvind23@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 11:10:25', '2026-12-09 11:10:25'),
(241, NULL, '2026-12', 69, '501820', '', 'Aman Kumar', 'M/S Aman Kumar', 'aman.yadavk1998@gmail.com', '8709356739', '10GZTPK9863H1ZP', 'Regular', 'aman.yadavk1998@gmail.com', 'Yes', 'dinesh_9863', 'Hunk@2026', 'aman.yadavk1998@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 11:10:25', '2026-12-09 11:10:25'),
(242, NULL, '2026-12', 70, '501836', '', 'ABDUL KARIM', 'Modern Electronica', 'abdulkarim887733@gmail.com', '7986674398', '10DOHPK3393Q1ZI', 'Regular', 'abdulkarim887733@gmail.com', 'Yes', 'Karim.887733', 'K@rim1569', 'abdulkarim887733@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 11:10:25', '2026-12-09 11:10:25'),
(243, NULL, '2026-12', 72, '501834', '', 'DOLLY SINHA', 'NEELVI', 'neelvi.theblingvows@gmail.com', '9279772828', '09DHCPS5898Q1ZZ', 'Regular', 'neelvi.theblingvows@gmail.com', 'Yes', 'Neelvi_09', 'Neelvi@09', 'neelvi.theblingvows@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 11:10:25', '2026-12-09 11:10:25'),
(244, NULL, '2026-12', 73, '501833', '', 'Sushant Kumar', 'HeliWind Energy Solution', 'sushantmail198@gmail.com', '8544247902', '10CICPK9758H2Z5', 'Regular', 'sushantmail198@gmail.com', 'Yes', 'Heliwind_2026', 'Sushant@123', 'sushantmail198@gmail.com', '', '', '', '', 'Bill Sent Sept', 'Karunesh Kumar', '2026-12-09 11:10:25', '2026-12-09 11:10:25'),
(245, NULL, '2026-12', 74, '501832', '', 'MANOJ KUMAR', 'MANOJ KUMAR', 'manojkumarsingh1960@gmail.com', '9431877758', '10ALMPK2578A1ZI', 'Regular', 'manojkumarsingh1960@gmail.com', 'Yes', 'ManoJ_Eng01', 'Manoj@00111950', 'manojkumarsingh1960@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 11:10:25', '2026-12-09 11:10:25'),
(246, NULL, '2026-12', 75, '501831', '', 'ATULYAA TRAVELS PRIVATE LIMITED', 'ATULYAA TRAVELS PRIVATE LIMITED', 'atulyaatravels@yahoo.com', '7079154555', '', 'Regular', 'atulyaatravels@yahoo.com', 'Yes', 'Atulya_1416', 'Atulya@1416', 'atulyaatravels@yahoo.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 11:10:25', '2026-12-09 11:10:25'),
(247, NULL, '2026-12', 76, '501830', '', 'ABHISHEK KUMAR', 'ABHISHEK ENTERPRISES', 'abhishekgst10@gmail.com', '9470265052', '10DPBPK1183K2Z5', 'Regular', 'abhishekgst10@gmail.com', 'No', 'abhishekrupas', 'Patna@2026', 'abhishekgst10@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 11:10:25', '2026-12-09 11:10:25'),
(248, NULL, '2026-12', 77, '501829', '', 'MUKUL KUMAR PANDEY', 'MUKUL KUMAR PANDEY', '', '9304698005', '10DAVPP9004D1ZR', 'Regular', '', 'No', 'Mukul-7000', 'Pandey@2005', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 11:10:25', '2026-12-09 11:10:25'),
(249, NULL, '2026-12', 78, 'XX', '', 'Sumit Kumar Sah', 'NISHA TRENDS & COLLECTION', 'sumitsah2056@gmail.com', '8825149866', '10OVVPS5424N1ZL', 'Regular', 'sumitsah2056@gmail.com', 'Yes', 'Nisha_5424N', 'Nisha@5424', 'sumitsah2056@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 11:10:25', '2026-12-09 11:10:25'),
(250, NULL, '2026-12', 79, '501828', '', 'NITU KUMARI MISHRA', 'SHIVNIT', 'shivamtiwari.79846@gmail.com', '8210774726', '10AKCPT1005A1Z9', 'Regular', 'shivamtiwari.79846@gmail.com', 'Yes', 'Shivnit_2026', 'Shivnit@2026', 'shivamtiwari.79846@gmail.com', '', '', '', '', 'Bill Sent sept', 'Karunesh Kumar', '2026-12-09 11:10:25', '2026-12-09 11:10:25'),
(251, NULL, '2026-12', 80, '501827', '', 'GRIN METAUX INDUSTRIES PRIVATE LIMITED', 'GRIN METAUX INDUSTRIES PRIVATE LIMITED', 'grinmetaux@gmail.com', '7004401261', '20AANCG2375G1ZR', 'Regular', 'grinmetaux@gmail.com', 'No', 'grin2406', 'Grin@25082026', 'grinmetaux@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 11:10:25', '2026-12-09 11:10:25'),
(252, NULL, '2026-12', 81, '501826', '', 'PUJA KUMARI', 'P-TRUST SOLUTIONS', 'ptrustsolutions01@gmail.com', '8004894402', '10MVFPK0901E1Z6', 'Regular', 'ptrustsolutions01@gmail.com', 'Yes', 'PTRUST_0901E', 'Ptrust@0901', 'ptrustsolutions01@gmail.com', '', '', '', '', 'Bill Sent', 'Karunesh Kumar', '2026-12-09 11:10:25', '2026-12-09 11:10:25'),
(253, NULL, '2026-12', 82, '', '', 'Neelvi', '', '', '', '', 'Regular', '', 'No', 'Neelvi_8875', 'Neelvi@890', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 11:10:25', '2026-12-09 11:10:25'),
(254, NULL, '2026-12', 83, '', '', 'GRIN METAUX INDUSTRIES PRIVATE LIMITED', 'GRIN METAUX INDUSTRIES PRIVATE LIMITED', 'grinmetaux@gmail.com', '9110032612', '20AANCG2375G1ZR', 'Regular', 'grinmetaux@gmail.com', 'No', 'Green_JH20', 'Green@jh20', 'grinmetaux@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 11:10:25', '2026-12-09 11:10:25'),
(255, NULL, '2026-12', 84, '', '', 'JITENDRA KUMAR', 'JITENDRA KUMAR', 'jitendrak04021973@gmail.com', '9470641179', '10AHAPK7851Q2Z3', '', 'jitendrak04021973@gmail.com', '', 'KUMAR.JITENDAR', 'Kumar@2026', 'jitendrak04021973@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 11:10:25', '2026-12-09 11:10:25'),
(256, NULL, '2026-12', 85, '', '', 'NEWS PARK MEDIA PRIVATE LIMITED', 'NEWS PARK MEDIA PRIVATE LIMITED', 'newsparkmedia.news@gmail.com', '9189338844', '10AAMCN2502K1ZS', 'Regular', 'newsparkmedia.news@gmail.com', '', 'News.Park', 'News@2026', 'newsparkmedia.news@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 11:10:25', '2026-12-09 11:10:25'),
(257, NULL, '2026-12', 86, '501835', '', 'DOLLY SINHA', 'Neelvi', 'neelvi.theblingvows@gmail.com', '9279772828', '10DHCPS5898Q1ZG', 'Regular', 'neelvi.theblingvows@gmail.com', 'Yes', 'Neel_060725', 'Neelvi@2026', 'neelvi.theblingvows@gmail.com', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 11:10:25', '2026-12-09 11:10:25'),
(258, NULL, '2026-12', 88, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-09 11:10:25', '2026-12-09 11:10:25'),
(259, NULL, '2026-12', NULL, 'Client ID', 'Password', 'NAME', 'TRADE NAME', 'EMAIL ID', 'MOBILE NO.', 'GSTIN', 'D. TYPE', 'OTP Mail', '14A App.', 'ID', 'PASSWORD2', 'OTP Mail', '', '', 'TDS', 'CMP08', 'Bill Status', 'Karunesh Kumar', '2026-12-09 11:10:25', '2026-12-09 11:10:25');

-- --------------------------------------------------------

--
-- Table structure for table `invoices`
--

CREATE TABLE `invoices` (
  `id` int(11) NOT NULL,
  `invoice_no` varchar(50) NOT NULL,
  `client_id` varchar(50) NOT NULL,
  `invoice_date` date DEFAULT NULL,
  `service_name` varchar(255) NOT NULL,
  `description` text DEFAULT NULL,
  `amount` decimal(10,2) NOT NULL,
  `tax_rate` decimal(10,2) DEFAULT 0.00,
  `paid_amount` decimal(10,2) DEFAULT 0.00,
  `tax_type` varchar(20) DEFAULT 'CGST+SGST',
  `cgst_amount` decimal(10,2) DEFAULT 0.00,
  `sgst_amount` decimal(10,2) DEFAULT 0.00,
  `igst_amount` decimal(10,2) DEFAULT 0.00,
  `due_date` date NOT NULL,
  `status` enum('Unpaid','Paid','Partially Paid') DEFAULT 'Unpaid',
  `method` varchar(50) DEFAULT 'Not Specified',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `remarks` text DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `invoices`
--

INSERT INTO `invoices` (`id`, `invoice_no`, `client_id`, `invoice_date`, `service_name`, `description`, `amount`, `tax_rate`, `paid_amount`, `tax_type`, `cgst_amount`, `sgst_amount`, `igst_amount`, `due_date`, `status`, `method`, `created_at`, `remarks`) VALUES
(186, 'INV-2026-001', '501801', '2026-11-25', '', NULL, 1000.00, NULL, 3540.00, 'CGST+SGST', 90.00, 90.00, 0.00, '2026-12-02', 'Paid', 'Not Specified', '2026-11-25 13:38:03', '\n[27-11-2026]:  (UPI)\n[27-11-2026]:  (UPI)\n[27-11-2026]:  (UPI)'),
(187, 'INV-2026-002', '501802', '2026-11-25', '', NULL, 7000.00, NULL, 8260.00, 'IGST', 0.00, 0.00, 1260.00, '2026-12-02', 'Paid', 'Not Specified', '2026-11-25 14:59:23', '\n[26-11-2026]:  (Bank Transfer)'),
(188, 'INV-2026-003', '501801', '2026-11-27', '', NULL, 2000.00, NULL, 2360.00, 'CGST+SGST', 180.00, 180.00, 0.00, '2026-12-04', 'Paid', 'Not Specified', '2026-11-27 04:26:29', '\n[28-11-2026]:  (UPI)'),
(189, 'INV-2026-004', '501802', '2026-11-27', 'Multiple Services', NULL, 500.00, NULL, 590.00, 'CGST+SGST', 45.00, 45.00, 0.00, '2026-12-04', 'Paid', 'Not Specified', '2026-11-27 12:45:17', '\n[28-11-2026]:  (UPI)');

--
-- Triggers `invoices`
--
DELIMITER $$
CREATE TRIGGER `before_invoice_insert` BEFORE INSERT ON `invoices` FOR EACH ROW BEGIN
    -- This looks up the tax_rate from quotations and assigns it to the new invoice
    SET NEW.tax_rate = (
        SELECT tax_rate 
        FROM quotations 
        WHERE quote_no = NEW.invoice_no 
        LIMIT 1
    );
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `invoice_items`
--

CREATE TABLE `invoice_items` (
  `id` int(11) NOT NULL,
  `invoice_id` int(11) DEFAULT NULL,
  `service_name` varchar(255) DEFAULT NULL,
  `description` text DEFAULT NULL,
  `amount` decimal(10,2) DEFAULT NULL,
  `tax_rate` decimal(5,2) DEFAULT NULL,
  `tax_value` decimal(10,2) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `invoice_items`
--

INSERT INTO `invoice_items` (`id`, `invoice_id`, `service_name`, `description`, `amount`, `tax_rate`, `tax_value`) VALUES
(130, 186, 'tax filling', 'h', 1000.00, 18.00, 180.00),
(131, 187, 'tax filling', 'hj', 7000.00, 18.00, 1260.00),
(132, 188, 'audit service', 'services', 2000.00, 18.00, 360.00),
(133, 189, 'gst filling', '', 500.00, 18.00, 90.00);

-- --------------------------------------------------------

--
-- Table structure for table `itr_compliance_records`
--

CREATE TABLE `itr_compliance_records` (
  `id` int(11) NOT NULL,
  `record_code` varchar(32) DEFAULT NULL,
  `return_ay` varchar(20) NOT NULL DEFAULT '2026-27',
  `s_no` varchar(32) DEFAULT NULL,
  `entity_name` varchar(255) NOT NULL DEFAULT '',
  `entity_type` varchar(100) NOT NULL DEFAULT '',
  `origin_date` varchar(100) NOT NULL DEFAULT '',
  `pan` varchar(32) NOT NULL DEFAULT '',
  `portal_password` varchar(255) NOT NULL DEFAULT '',
  `remark` varchar(255) NOT NULL DEFAULT '',
  `verification_status` varchar(100) NOT NULL DEFAULT '',
  `verification_date` varchar(100) NOT NULL DEFAULT '',
  `filed_by` varchar(150) NOT NULL DEFAULT '',
  `mobile_no` varchar(50) NOT NULL DEFAULT '',
  `amount` varchar(64) NOT NULL DEFAULT '',
  `notes_remarks` text DEFAULT NULL,
  `created_by` varchar(255) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `itr_compliance_records`
--

INSERT INTO `itr_compliance_records` (`id`, `record_code`, `return_ay`, `s_no`, `entity_name`, `entity_type`, `origin_date`, `pan`, `portal_password`, `remark`, `verification_status`, `verification_date`, `filed_by`, `mobile_no`, `amount`, `notes_remarks`, `created_by`, `created_at`, `updated_at`) VALUES
(1, NULL, '2026-27', '1', 'SUNNY KUMAR', 'Individual', '19-04-1994', 'DFOPK1612E', 'Sunny@12345', 'dfopk1612e19041994', 'Verified', '29-Jul-26', 'karunesh', '789561621', '', 'vidya ji', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(2, NULL, '2026-27', '2', 'MANI BHUSHAN KUMAR', 'Individual', '15-01-1986', 'BFNPK3919R', 'BHUSHAN@2017', 'bfnpk3919r15011986', '', '', '', '8083815054', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(3, NULL, '2026-27', '3', 'SARITA', 'Individual', '06-09-1983', 'CSUPD4925M', 'SARITA@2017', 'csupd4925m06091983', 'Verified', '29-Jul-26', 'SUKESH', '8797462336', '', 'vidya ji', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(4, NULL, '2026-27', '4', 'SHIVENDRA KUMAR', 'Individual', '06-01-1974', 'BFYPK5566H', 'SHIVENDRA@2017', 'bfypk5566h06011974', 'Verified', '', 'SUKESH', '8002099260', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(5, NULL, '2026-27', '5', 'HIMANSHU BISHT', 'Individual', '15-05-1995', 'CENPB7673F', 'HIMANSHU@2017', 'cenpb7673f15051995', 'NOT', '', 'SUKESH', '7979094272', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(6, NULL, '2026-27', '6', 'R- MONI', 'Individual', '13-12-1983', 'AUZPM6358A', 'MONI@2017', 'auzpm6358a13121983', 'Verified', '23-Jul-26', 'karunesh', '7209087143', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(7, NULL, '2026-27', '7', 'MANOJ KUMAR', 'Individual', '20-01-1983', 'AYSPK7082Q', 'MANOJ@123', 'ayspk7082q20011983', '', '', '', '9234645618', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(8, NULL, '2026-27', '8', 'SHARDA DEVI', 'Individual', '27784', 'AHVPD6053G', 'ravi@1234', 'ahvpd6053g25011976', 'Verified', '26-Jul-26', 'SUKESH', '9334203922', '', 'vidya ji', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(9, NULL, '2026-27', '9', 'ABHISHEK KUMAR', 'Individual', '14-03-1993', 'DBOPK7885M', 'Abhi@123', 'dbopk7885m14031993', 'Verified', '16-Aug-26', 'SUKESH', '9155433776', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(10, NULL, '2026-27', '10', 'KARUNESH KUMAR', 'Individual', '33970', 'DJZPK5889N', 'aaa', 'djzpk5889n03021993', 'Verified', '2-Jul-26', 'karunesh', '9097047484', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(11, NULL, '2026-27', '11', 'RAJ KUMAR TIWARI', 'Individual', '32696', 'AKNPT6419R', 'Kumarraj@123', 'aknpt6419r07071989', '', '', '', '9031000514', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(12, NULL, '2026-27', '12', 'ANUPI KUMARI', 'Individual', '30377', 'BAPPK0686L', 'ANUPI@2017', 'bappk0686l02031983', 'Verified', '30-Jul-26', 'SUKESH', '9122526226', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(13, NULL, '2026-27', '13', 'AJAY KUMAR', 'Individual', '23690', 'CBTPK7915A', 'AJAY@2017', 'cbtpk7915a09111964', 'Verified', '31-Aug-26', 'karunesh', '9334135858', '', 'patliputra auto', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(14, NULL, '2026-27', '14', 'VISHVANATH TIVARI', 'Individual', '20-05-1955', 'BFLPT8047R', 'Neptune@2017', 'bflpt8047r20051955', '', '28-Jul-26', 'SUKESH', '9835671007', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(15, NULL, '2026-27', '15', 'RAVI SHANKAR KUMAR', 'Individual', '25724', 'AJVPK3460E', 'Ravi@1234$', 'ajvpk3460e05061970', 'verified', '26-Jul-26', 'SUKESH', '9334203922', '', 'vidya ji', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(16, NULL, '2026-27', '16', 'UMESH KUMAR JHA', 'Individual', '23529', 'AKAPJ4629E', 'UMESH@2017', 'akapj4629e01061964', 'Verified', '4-Jul-26', 'karunesh', '7739469023', '500', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(17, NULL, '2026-27', '17', 'MANOJ KUMAR TIWARI', 'Individual', '31110', 'ANZPT6450D', 'Neptune@2017', 'anzpt6450d04031985', '', '', '', '8298508424', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(18, NULL, '2026-27', '18', 'PRAMOD KUMAR TIWARI', 'Individual', '15-02-1985', 'AFYPT2643D', 'Neptune@2643', 'afypt2643d15021985', '', '', '', '9835671007', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(19, NULL, '2026-27', '19', 'RAM RAJ DIWAKAR', 'Individual', '26-04-1971', 'AKSPD3506A', 'diwakar@2017', 'akspd3506a26041971', 'Verified', '', '', '9122526226', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(20, NULL, '2026-27', '20', 'SANTOSH KUMAR', 'Individual', '16-01-1987', 'ENZPK1433B', 'SANTOSH@2017', 'enzpk1433b16011987', 'Verified', '16-Jul-26', 'karunesh', '9308263035', '500', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(21, NULL, '2026-27', '21', 'RAJEEV KUMAR', 'Individual', '31635', 'CRVPK7971A', 'rajiv@2017', 'crvpk7971a11081986', 'verified', '29-Jun-26', 'karunesh', '7307953888', '1500', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(22, NULL, '2026-27', '22', 'VIKESH NARAYAN THAKUR', 'Individual', '33248', 'AMCPT4494M', 'Neptune#2025', 'amcpt4494m10011991', 'Verified', '', 'SUKESH', '8898502331', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(23, NULL, '2026-27', '23', 'HARENDRA PRASAD SINHA', 'Individual', '20-10-1962', 'AXWPS3935M', 'HARENDRA@2017', 'axwps3935m20101962', 'verified', '9-Jun-26', 'karunesh', '9386869325', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(24, NULL, '2026-27', '24', 'BINDAN KUMAR', 'Individual', '33854', 'DVXPK2927K', 'NEPTUNE@2017', 'dvxpk2927k07091992', 'Verified', '', 'karunesh', '9576383380', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(25, NULL, '2026-27', '25', 'SUKESH KUMAR', 'Individual', '20-07-1984', 'BAOPK3569B', 'KCW@2017', 'baopk3569b20071984', 'Verified', '', 'karunesh', '9934674010', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(26, NULL, '2026-27', '26', 'CHHOTELAL SAHNI', 'Individual', '30352', 'FPAPS1731E', 'Neptune@2018', 'fpaps1731e05021983', 'Verified', '16-Jul-26', 'karunesh', '9708241320', '1000', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(27, NULL, '2026-27', '27', 'BABLU KUMAR', 'Individual', '16-04-1987', 'BYTPK3284J', 'Neptune@2017', 'bytpk3284j16041987', 'Verified', '28-Jul-26', 'SUKESH', '9199341312', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(28, NULL, '2026-27', '28', 'BHARAT BHUSAN KUMAR YADAV', 'Individual', '17-01-1974', 'ADIPY6903D', 'CMAKP@2018', 'adipy6903d17011974', '', '', '', '9589889388', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(29, NULL, '2026-27', '29', 'DILIP KUMAR', 'Individual', '15-02-1990', '', 'CMAKP@2018', '', 'Verified', '', 'karunesh', '9123183692', '700', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(30, NULL, '2026-27', '30', 'UDAY KUMAR', 'Individual', '33179', 'CPCPK9997P', 'Neptune@2023', 'cpcpk9997p02111990', '', '', '', '7654455290', '', 'mama', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(31, NULL, '2026-27', '31', 'REENA KUMARI', 'Individual', '23-02-1992', 'ERIPK8324N', 'REENA@2018', 'eripk8324n23021992', 'Verified', '21-Jul-26', 'karunesh', '9631020583', '1000', 'IGIMS', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(32, NULL, '2026-27', '32', 'RUHI KUMARI', 'Individual', '24-06-1994', 'HHSPK5128P', 'Neptune@2018', 'hhspk5128p24061994', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(33, NULL, '2026-27', '33', 'KESHAV KUMAR NIRWAN', 'Individual', '33028', 'BILPN1360C', 'Keshav@2018', 'bilpn1360c04061990', 'Verified', '27-Jun-26', 'karunesh', '9784256754', '1200', 'IGIMS', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(34, NULL, '2026-27', '34', 'AKHILESH KUMAR', 'Individual', '35069', 'GFWPK7823C', 'CMAKP@2018', 'gfwpk7823c05011996', 'Verified', '31-Jul-26', 'SUKESH', '9852719386', '', 'bro', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(35, NULL, '2026-27', '35', 'MANTU KUMAR', 'Individual', '31870', 'CROPK3476M', 'Mantu@1987', 'CROPK3476M03041987', '', '', '', '9608447839', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(36, NULL, '2026-27', '36', 'DIGVIJAY KUMAR CHAUDHARY', 'Individual', '29281', 'AGYPC4309E', 'Diggi@2018', 'agypc4309e01031980', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(37, NULL, '2026-27', '37', 'KUMARI DIVYA', 'Individual', '28646', 'CLOPD9038A', 'CMAKP@2018', 'clopd9038a05061978', '', '', '', '9431074324', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(38, NULL, '2026-27', '38', 'AJIT KUMAR', 'Individual', '27339', 'AODPK4943F', 'CMAKP@2018', 'aodpk4943f06111974', '', '', '', '9431074324', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(39, NULL, '2026-27', '39', 'RAJEEV RANJAN KUMAR', 'Individual', '31052', 'CRVPK7924F', 'rAJIV@051985', 'crvpk7924f05011985', '', '', '', '7696590222', '', 'SBI', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(40, NULL, '2026-27', '40', 'DHARMENDRA NATH DWIVEDI', 'Individual', '25152', 'CPDPD4944J', 'Dwivedi@2018', 'cpdpd4944j10111968', 'Verified', '6-Jul-26', 'karunesh', '9835183625', '750', 'xray', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(41, NULL, '2026-27', '41', 'SABITA KUMARI', 'Individual', '15-06-1977', 'ERZPK0047M', 'Dwivedi@2018', 'erzpk0047m15061977', 'Verified', '12-Aug-26', 'karunesh', '9835183625', '750', 'DHARMENDRA NATH DWIVEDI', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(42, NULL, '2026-27', '42', 'ANAND PRAKASH', 'Individual', '31362', 'AYHPP9861F', 'Kumar@123', 'ayhpp9861f11111985', 'Verified', '31-Aug-26', 'karunesh', '9386280956', '', 'PAYMENT DUES FOR 2YRS', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(43, NULL, '2026-27', '43', 'PRABHAT KUMAR', 'Individual', '21-09-1984', 'AZRPK8957A', 'Prabhat@123', 'azrpk8957a21091984', 'VERIFIED', '31-Aug-26', 'karunesh', '9955588863', '', 'KAP SWIFT', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(44, NULL, '2026-27', '44', 'AMIT KUMAR PANDEY', 'Individual', '17-02-1983', 'AVNPP3507F', 'Amit#1983', 'avnpp3507f17021980', 'Verified', '28-Aug-26', 'karunesh', '9308702722', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(45, NULL, '2026-27', '45', 'RAJNISH RANJAN TIWARI', 'Individual', '32179', 'AOIPT6390N', 'cspnavihi@1988', 'aoipt6390n06021988', 'Verified', '31-Aug-26', 'karunesh', '9304795856', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(46, NULL, '2026-27', '46', 'HARBANSH NARAYAN PANDEY', 'Individual', '31-07-1948', 'ADNPP2282P', 'Neptune@1993', 'adnpp2282p31071948', 'Verified', '16-Jul-26', 'karunesh', '7739739587', '1000', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(47, NULL, '2026-27', '47', 'ARJUN CHOUDHARY', 'Individual', '21916', 'AMXPC8704E', 'Jmsm@2019', 'amxpc8704e01011960', 'Verified', '27-Jun-26', 'Karunesh', '6204001895', '700', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(48, NULL, '2026-27', '48', 'ANIL KUMAR', 'Individual', '14-01-1985', 'APFPK4196M', 'Anil@1993', 'apfpk4196m14011985', 'Verified', '27-Jun-26', 'Karunesh', '9546163971', '1000', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(49, NULL, '2026-27', '49', 'KASHISH BHARATI', 'Individual', '34732', 'CRXPB9914N', 'Bharati@890', 'crxpb9914n02021995', 'Verified', '22-Jun-26', 'Karunesh', '7903953810', '1000', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(50, NULL, '2026-27', '50', 'DEEPAK KUMAR MAHTO', 'Individual', '25968', 'BAKPM1248K', 'Neptune@2021', 'bakpm1248k04021971', '', '', '', '9931202078', '', 'IGIMS', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(51, NULL, '2026-27', '51', 'PRANNAY RAJ', 'Individual', '29351', 'APVPR9138Q', 'Patna@123', 'apvpr9138q05101980', '', '', '', '8207697232', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(52, NULL, '2026-27', '52', 'SUMAN KUMAR SUMAN', 'Individual', '29444', 'BDJPS2129F', 'Raman@123', 'bdjps2129f08111980', 'Verified', '10-Aug-26', 'karunesh', '9473087546', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(53, NULL, '2026-27', '53', 'RAM BILASH CHOUDHARY', 'Individual', '28-12-1957', 'AFIPC4123K', 'Chappo@01', 'afipc4123k28121957', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(54, NULL, '2026-27', '54', 'RAJEEV ANAND', 'Individual', '31382', 'AMAPA9752B', 'Anand@2020', 'amapa9752b12011985', '', '', '', '8809333390', '', 'NEED TO PAY TAX RS 1310', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(55, NULL, '2026-27', '55', 'RAVI ANAND', 'Individual', '25-02-1986', 'AOWPA9241F', 'Ravi@1989', 'aowpa9241f25021986', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(56, NULL, '2026-27', '56', 'GEETA MISHRA', 'Individual', '24810', '', 'Geeta@1993', '', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(57, NULL, '2026-27', '57', 'TEJ NARAYAN MISHRA', 'Individual', '', '', 'Narayan^1963', '', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(58, NULL, '2026-27', '58', 'ARVIND KUMAR MISHRA', 'Individual', '', '', 'Kumar%^1963', '', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(59, NULL, '2026-27', '59', 'SHUBHRA MISHRA', 'Individual', '32610', '', 'Sharma@1985', '', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(60, NULL, '2026-27', '60', 'PINKY MISHRA', 'Individual', '32455', '', 'Kymi@1944', '', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(61, NULL, '2026-27', '61', 'VIKASH KUMAR MISHRA', 'Individual', '33945', '', 'Kumar@*0650', '', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(62, NULL, '2026-27', '62', 'PREETI MISHRA', 'Individual', '30779', 'AMLPM0456F', 'Preeti@2023', 'amlpm0456f07041984', 'Verified', '31-Aug-26', 'karunesh', '8188888048', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(63, NULL, '2026-27', '63', 'MANTU PRASAD', 'Individual', '24108', '', 'Neptune@4056', '', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(64, NULL, '2026-27', '64', 'SUNIL KUMAR SINGH', 'Individual', '26847', 'ATUPS6152N', 'Neptune@6152', 'atups6152n07021973', 'Verified', '29-Aug-26', 'karunesh', '9431045261', '', 'swadha', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(65, NULL, '2026-27', '65', 'SHRI GANESH ENTERPRISES', 'FIRM', '16-08-2017', '', 'Shree@1641', '', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(66, NULL, '2026-27', '66', 'NAVNEET KUMAR', 'Individual', '15-01-1984', 'BKWPK7996Q', 'Navneet@2019', 'bkwpk7996q15011984', 'Verified', '31-Aug-26', 'karunesh', '8252261511', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(67, NULL, '2026-27', '67', 'AJAY KUMAR SINGH', 'Individual', '26209', 'DYAPS1707P', 'Ajay@2026', 'dyaps1707p10031971', '', '', '', '', '', 'data prepaired', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(68, NULL, '2026-27', '68', 'AVANISH KUMAR', 'Individual', '36682', 'IDMPK4771D', 'Manish#2000@', 'idmpk4771d06052000', '', '', '', '7352863694', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(69, NULL, '2026-27', '69', 'RAMDHAN KUMAR KAMAT', 'Individual', '15-07-1981', 'ASAPK1133C', 'Kamat@2019', 'asapk1133c15071981', '', '', '', '7739301047', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(70, NULL, '2026-27', '70', 'RAHUL KUMAR', 'Individual', '15-11-1994', 'BXNPK3426M', 'Rahul#$1994', 'bxnpk3426m15111994', '', '', '', '8553969118', '', 'swastik', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(71, NULL, '2026-27', '71', 'TNN INFRASTRUCTURE PRIVATE LIMITED', 'company', '19-03-2019', 'AAHCT2277L', 'Tnninfra@2020', 'aahct2277l19032019', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(72, NULL, '2026-27', '72', 'PIYUSH KUMAR', 'Individual', 's', 'DLHPK5963F', 'Piyush@1989', 'dlhpk5963f14021989', '', '', '', '6202195055', '', 'DR PIYUSH', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(73, NULL, '2026-27', '73', 'AKHILESH SINGH', 'Individual', '26706', 'AWQPS4408L', 'Sakshi@17', 'awqps4408l11021973', 'verified', '29-Jul-26', 'karunesh', '7781008110', '1000', 'AS ELECTRO', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(74, NULL, '2026-27', '74', 'MANAV DIGITAL ENTERPRISES', 'FIRM', '23-09-2019', 'BKWPK7996Q', 'Navneet@2019', '', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(75, NULL, '2026-27', '75', 'KUMARI PUJA SHARMA', 'Individual', '34983', 'GTGPS8034H', 'Puja@1995', 'gtgps8034h10111995', 'Verified', '23-Jul-26', 'karunesh', '9570164924', '850', 'IGIMS', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(76, NULL, '2026-27', '76', 'MANAV DIGITAL SECURITY ENT', 'FIRM', '43384', '', 'Manav@2018', '', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(77, NULL, '2026-27', '77', 'VIJAY PRASAD', 'Individual', '', 'ANNPP7780J', 'Prasad#7780j', 'annpp7780j15101962', '', '', '', '9334973235', '', 'dues', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(78, NULL, '2026-27', '78', 'VIKASH TRIPATHI', 'individual', '31230', 'AIFPT0702K', 'Tripathi@2023', 'aifpt0702k02071985', 'Verified', '31-Aug-26', 'karunesh', '8188888048', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(79, NULL, '2026-27', '79', 'AJAY KUMAR', 'individual', '25843', '', 'Kumar@1970', '', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(80, NULL, '2026-27', '80', 'KUMAR ANIKET', 'individual', '20-12-1983', 'AITPA5324J', 'Aniket@2020', 'aitpa5324j20121983', 'Verified', '30-Jul-26', 'karunesh', '+91 9334836433', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(81, NULL, '2026-27', '81', 'PYZER MEDIJOURNEY', 'COMPANY', '', 'AAKCP1728M', 'Pyzer@2020', 'aakcp1728m30102018', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(82, NULL, '2026-27', '82', 'SHOBHA PANDEY', 'individual', '', 'ASPPP1419B', 'Shobha@1419', 'asppp1419b07071951', 'Verified', '13-Jul-26', 'karunesh', '7739739587', '1000', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(83, NULL, '2026-27', '83', 'SNEHA KUMARI', 'individual', '', 'DWRPK8655R', 'Sneha@2020', 'dwrpk8655r10011995', 'Verified', '', 'karunesh', '6202195055', '', 'DR PIYUSH', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(84, NULL, '2026-27', '84', 'RESHMA KUMARI', 'individual', '31780', 'FVYPK3224E', 'Modi@2030', 'fvypk3224e01031987', 'Verified', '', 'karunesh', '7003241836', '', 'bank update', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(85, NULL, '2026-27', '85', 'PRABHAKAR KUMAR', 'individual', '14-01-1988', 'BMVPK9154P', 'Prav@2020', 'bmvpk9154p14011988', 'Verified', '', 'karunesh', '7003241836', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(86, NULL, '2026-27', '86', 'VANDANA KUMARI', 'individual', '30262', 'FSTPK1302M', 'Kumari@1982', 'fstpk1302m11071982', 'Verified', '', 'karunesh', '7003241836', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(87, NULL, '2026-27', '87', 'NAVIN KUMAR', 'individual', '28-01-1980', 'CTIPK7140Q', 'Navin@1985', 'ctipk7140q28011980', 'Verified', '30-Jul-26', 'karunesh', '8210442195', '1250', 'DR KURJI', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(88, NULL, '2026-27', '88', 'RAM DARASH RAI', 'individual', '', 'AFJPR0654R', 'RAM1957@@', 'afjpr0654r06061957', 'Verified', '', 'karunesh', '', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(89, NULL, '2026-27', '89', 'ABHAY KUMAR', 'individual', '', '', 'Kumar@2020', '', '', '', '', '7321808273', '', '9431002643', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(90, NULL, '2026-27', '90', 'RAJIVA KAMAL', 'individual', '25912', '', 'Rajiv@1970', '', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(91, NULL, '2026-27', '91', 'SUMAN KUMARI', 'Individual', '35065', 'JWIPK0912A', 'Kumari@1996', 'jwipk0912a01011996', 'not', '', 'karunesh', '', '', 'RAJKUMAR BHAI', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(92, NULL, '2026-27', '92', 'BITTU KUMAR', '', '15-05-1999', 'GXHPK6951G', 'Kumar@1999', 'gxhpk6951g15051999', '', '', '', '9523807928', '', 'RAJKUMAR BHAI', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(93, NULL, '2026-27', '93', 'A S ELECTRONICS APPLIANCES SERVICES', 'FIRM', '15-04-2019', '', 'Aselec@2021#', '', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(94, NULL, '2026-27', '94', 'BASHISHTHA PRASAD', 'INDIVIDUAL', '26765', 'BUXPP0581K', 'Bashisth@2025', 'buxpp0581k04111973', 'Verified', '', 'karunesh', '9304499206', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(95, NULL, '2026-27', '95', 'PRADYUMAN', 'individual', '16-07-1999', 'GKPPK0161K', 'Pradyuman@890', 'gkppk0161k16071999', '', '', '', '', '', 'TAR', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(96, NULL, '2026-27', '96', 'DEEPAK KUMAR JHA', 'individual', '33700', 'BEXPJ0296K', 'Deepak@4321', 'bexpj0296k06041992', 'Verified', '31-Aug-26', 'karunesh', '7004089090', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(97, NULL, '2026-27', '97', 'Shiva Kant Singh', 'individual', '30377', 'BLWPS3321J', 'pa04*059', 'blwps3321j03021983', 'Verified', '15-Jul-26', 'karunesh', '9125890407', '1000', 'BANK', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(98, NULL, '2026-27', '98', 'SHANKAR PRASAD', 'individual', '24353', 'ANVPP1155H', 'Prasad#2022', 'anvpp1155h09031966', '', '', '', '', '', 'NIkhil ji', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(99, NULL, '2026-27', '99', 'SUSHILA DEVI', 'individual', '24838', 'AYMPD5335K', 'Devi@2023', 'aympd5335k01011968', '', '', '', '9472002804', '', 'NIkhil ji', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(100, NULL, '2026-27', '100', 'NIKHIL KUMAR', 'individual', '31-03-1997', 'EEXPK2980A', 'Game#2049', 'eexpk2980a31031997', '', '', '', '9523778897', '', 'NIkhil ji', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(101, NULL, '2026-27', '101', 'DHEERAJ KUMAR', 'individual', '21-05-1975', 'AIXPK0921H', 'AIXPK0921h@', 'aixpk0921h21051975', 'verified', '19-Jun-26', 'karunesh', '9472260881', '1000', 'IOCL', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(102, NULL, '2026-27', '102', 'RAMASHANKER PRASAD', 'individual', '15-01-1969', 'BYIPP1855R', 'Prasad@1588r', 'byipp1855r15011969', '', '', '', '8709765898', '', 'IOCL', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(103, NULL, '2026-27', '103', 'NAWAL KISHORE SINGH', 'individual', '23448', 'FCGPS8606R', 'Nawal@8606r', 'fcgps8606r12031964', 'NOT', '', 'SUKESH', '9733443777', '', 'IOCL', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(104, NULL, '2026-27', '104', 'SANJEEV KUMAR', 'individual', '27-07-1970', 'COCPK4545N', 'Sanjeev@4545n', 'cocpk4545n27071970', 'Verified', '31-Jul-26', 'karunesh', '9835416334', '', 'IOCL', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(105, NULL, '2026-27', '105', 'SUNIL KUMAR', 'individual', '26094', 'ADOPK1451G', 'Sunil@1453g', 'adopk1451g10061971', 'Verified', '14-Jul-26', 'karunesh', '', '2500', 'IOCL', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(106, NULL, '2026-27', '106', 'BAIRENDRA KUMAR RANJAN', 'individual', '31018', 'BEAPR3942D', 'Beapr3942@d', 'beapr3942d02121984', 'Verified', '28-Jul-26', 'SUKESH', '9433010197', '', 'IOCL', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(107, NULL, '2026-27', '107', 'SHWETA KUMARI', 'INDIVIDUAL', '34190', 'EHSPK1117F', 'Shweta@2023', 'ehspk1117f08091993', 'Verified', '29-Jul-26', 'karunesh', '9070302255', '', 'IOCL', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(108, NULL, '2026-27', '108', 'MANOJ KUMAR SAH', 'INDIVIDUAL', '27093', 'ASFPS8307R', 'Manoj@1989', 'asfps8307r03051974', 'Verified', '25-Jul-26', 'karunesh', '9431624270', '2500', 'IOCL', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(109, NULL, '2026-27', '109', 'MUKESH KUMAR', 'INDIVIDUAL', '31203', 'ALTPK1832C', 'Sitaram@945', 'altpk1832c05061985', 'verified', '18-Jun-26', 'karunesh', '9431882658', '2500', 'IOCL', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(110, NULL, '2026-27', '110', 'CHANDRA BHUSHAN KUMAR MADHU', 'individual', '15-01-1981', 'CARPM0674B', 'Madhu@0674b', 'carpm0674b15011981', 'verified', '18-Jun-26', 'karunesh', '9504763436', '1500', 'DR RAJABAZAR', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(111, NULL, '2026-27', '111', 'SWATI PRIYA', 'individual', '33514', 'ELOPP9483D', 'Priya@9483d', 'elopp9483d10031991', 'Verified', '27-Aug-26', 'karunesh', '9504763436', '1500', 'DR RAJABAZAR', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(112, NULL, '2026-27', '112', 'YUGAL PRASAD', 'individual', '21618', 'ASDPP9115A', 'Yugal@9115a', 'asdpp9115a03091959', '', '', '', '9304768572', '', 'High Court', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(113, NULL, '2026-27', '113', 'KUMARI HEMA', 'individual', '23023', 'ARCPH3452Q', 'Password@11', 'arcph3452q01121963', 'Verified', '22-Jul-26', 'karunesh', '8210529996', '350', 'Pani Bhushan', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(114, NULL, '2026-27', '114', 'SHARAD PRAKASH VERMA', 'individual', '', 'ABTPV4427C', 'Shre_shiv2510', 'ABTPV4427C25041973', 'Verified', '31-Aug-26', 'karunesh', '9334487125', '', 'BIOVLIN', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(115, NULL, '2026-27', '115', 'AMIT KUMAR', 'individual', '20-08-1993', 'CFOPK3625L', 'Amit@3625L', 'cfopk3625l20081993', 'verified', '27-Aug-26', 'karunesh', '7979095126', '750', 'shushil ji', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(116, NULL, '2026-27', '116', 'SANJAY KUMAR', 'individual', '32143', 'IGIMS', 'Sanjay@220938', 'IGIMS', '', '', '', '8804709874', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(117, NULL, '2026-27', '117', 'SWATI NIRALA', 'individual', '28-08-1992', 'AZQPN6392K', 'Nirala@1992', 'azqpn6392k28081992', 'Verified', '30-Jul-26', 'karunesh', '9931388415', '1250', 'dr Navin', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(118, NULL, '2026-27', '118', 'PAPPU YADAV', 'individual', '31324', 'ALVPY8925A', 'Pappu@8925A', 'alvpy8925a10041985', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(119, NULL, '2026-27', '119', 'JAYBIND KUMAR', 'individual', '25-09-1982', 'BZBPK1636F', 'Jay@1636F', 'bzbpk1636f25091982', 'Verified', '15-Jul-26', 'karunesh', '9199191069', '1000', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(120, NULL, '2026-27', '120', 'ARTI DEVI', 'individual', '29353', 'CFAPD4311N', 'Golu2002$', 'cfapd4311n05121980', 'verified', '10-Jul-26', 'karunesh', '7488036228', '750', 'punpun', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(121, NULL, '2026-27', '121', 'KUMARI ANURADHA', 'individual', '28-04-1983', 'BXAPA5256N', 'Kumari@1983', 'bxapa5256n28041983', 'verified', '30-Aug-26', 'karunesh', '', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(122, NULL, '2026-27', '122', 'NEW AKASH SECURITY FORCE PRIVATE LIMITED', '', '', 'AAHCN0171F', 'Akash@2020#', 'aahcn0171f09072020', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(123, NULL, '2026-27', '123', 'RINKU TIVARI', 'individual', '25-05-1988', 'BWJPT1171K', 'Tivari@1988', 'bwjpt1171k25051988', 'Verified', '', 'karunesh', '9835671007', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(124, NULL, '2026-27', '124', '', '', '', '', 'Pritrivi@2025L', '', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(125, NULL, '2026-27', '125', 'BAIKUNTH YADAV', 'individual', '', 'AFFPY6517A', 'AF6789@abc', 'affpy6517a05021978', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(126, NULL, '2026-27', '126', 'RINKI DEVI', 'individual', '33970', 'GIKPD6790N', 'Rinki@2022', 'gikpd6790n', 'Verified', '', 'karunesh', '8541011734', '', 'Papu yadav', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(127, NULL, '2026-27', '127', 'DHARMENDRA KUMAR RAWANI', 'individual', '14-06-1990', 'CTVPR9078M', 'Rawani@2025', 'ctvpr9078m14061990', 'Verified', '31-Aug-26', 'karunesh', '7870131585', '1000', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(128, NULL, '2026-27', '128', 'PHANI BHUSAN PRASAD', 'individual', '21921', 'DWRPP0447L', 'Phani@1960', 'dwrpp0447l06011960', 'Verified', '22-Jul-26', 'karunesh', '8210529996', '350', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(129, NULL, '2026-27', '129', 'NIKITA SHRIVATAVA', 'individual', '29-10-1967', 'BAZPS9070C', 'Nikita@1967', 'bazps9070c29101967', 'Verified', '7-Jul-26', 'karunesh', '9470070029', '1000', 'HIGH COURT', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(130, NULL, '2026-27', '130', 'RENUKA KUMARI', 'individual', '24-02-1992', 'FVGPK3762M', 'Renuka#2022', 'fvgpk3762m24021992', '', '', '', '9334241722', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(131, NULL, '2026-27', '131', 'BALRAM SHRI KRISHNA', 'individual', '17-10-1990', 'CQWPK4587J', 'Balramsri@2022', 'cqwpk4587j17101990', '', '', '', '9431023849', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(132, NULL, '2026-27', '132', 'SHALINI KUMARI', 'individual', '25-12-1999', 'KOYPK9194B', 'Shalinii@2022', 'koypk9194b25121999', 'Verified', '31-Jul-26', 'SUKESH', '9334203922', '', 'vidya ji', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(133, NULL, '2026-27', '133', 'HARSH HILARIAN SAH', 'individual', '30075', 'BLXPS6923B', 'Harsh@2026', 'blxps6923b04051982', 'Verified', '25-Jul-26', 'karunesh', '8285830091', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(134, NULL, '2026-27', '134', 'RAJA RAM', 'individual', '', 'ATGPR3744P', 'Raja@1986', 'atgpr3744p15051963', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(135, NULL, '2026-27', '135', 'RITA DEVI', 'individual', '23501', 'ATMPD0119L', 'Rita#@1968', 'atmpd0119l05041964', '', '', '', '9006219464', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(136, NULL, '2026-27', '136', 'RAHUL RANJAN', 'individual', '15-09-1998', 'CJFPR2412H', 'Rahul@2520', 'cjfpr2412h15091998', '', '', '', '9709964147', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(137, NULL, '2026-27', '137', 'DHARMENDRA KUMAR', 'individual', '33767', 'FOXPK4638L', 'kUMAR#1992', 'foxpk4638l12061992', '', '', '', '8789299869', '', 'maa vaisno', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(138, NULL, '2026-27', '138', 'MUKESH KUMAR MADHUKAR', 'individual', '21-01-1984', '', 'Mukesh@2013', '', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(139, NULL, '2026-27', '139', 'NEHA KUMARI', 'individual', '35525', 'GJCPK7970J', 'Kumari#1997', 'gjcpk7970j05041997', '', '', '', '7780066160', '', 'GREATER PARDHAN', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(140, NULL, '2026-27', '140', 'RENU KUMARI', 'individual', '26666', 'BSEPK3516J', 'Kumari#2024', 'bsepk3516j02011973', 'Verified', '', 'SUKESH', '9934909004', '', 'GREATER PARDHAN', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(141, NULL, '2026-27', '141', 'ARUN KUMAR', 'individual', '27151', 'AUGPK9937N', 'kUMAR#1974', 'augpk9937n02051974', 'Verified', '', 'SUKESH', '9934909004', '', 'GREATER PARDHAN', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(142, NULL, '2026-27', '142', 'MAMTA DEVI', 'individual', '29684', 'ESFPD5283M', 'Mamtad@#1981', 'esfpd5283m08041981', '', '', '', '9717293747', '', 'hariom ent', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(143, NULL, '2026-27', '143', 'SUJAY', 'individual', '36161', 'FDEPK8666L', 'Sujayk@#1999', 'fdepk8666l01011999', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(144, NULL, '2026-27', '144', 'VINIT KUMAR', 'individual', '21-07-1989', 'BWHPK1902K', 'Vineet@8569!', 'bwhpk1902k21071989', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(145, NULL, '2026-27', '145', 'VIKKY KUMAR', '', '', 'DSBPK3080E', 'Ykkiv@1986!', 'dsbpk3080e09101994', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(146, NULL, '2026-27', '146', 'VISHAL RAJ', 'individual', '15-08-1989', 'AXMPR9614E', 'Vishalraj@1989', 'axmpr9614e15081989', 'Verified', '26-Jul-26', 'karunesh', '7411814709', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(147, NULL, '2026-27', '147', 'AYUSHI KASHYAP', 'individual', '21-03-2001', 'HFNPK2379B', 'Kashyap#2021', 'hfnpk2379b21032001', '', '', '', '9934135378', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(148, NULL, '2026-27', '148', 'BABITA DEVI', 'individual', '33239', 'DQQPD4975L', 'Babita@1991', 'dqqpd4975l23011987', '', '', '', '7631812214', '', 'punpun', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(149, NULL, '2026-27', '149', 'SONI PATEL', 'individual', '31533', 'BNOPP7731H', 'Soni@2023', 'bnopp7731h05011986', 'verified', '4-Jun-26', 'karunesh', '', '1000', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(150, NULL, '2026-27', '150', 'AZFAR SULTAN', '', '21-09-1987', 'DUYPS8111K', 'Azfar@20267', 'duyps8111k21091987', 'verified', '21-Jul-26', 'karunesh', '7008228399', '1000', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(151, NULL, '2026-27', '151', 'Syed Sultan Ahmad', 'individual', '', 'ABQPA1535R', 'Syed@2023', 'abqpa1535r27021954', '', '', '', '8936057124', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(152, NULL, '2026-27', '152', 'PARVEZ AZAM', 'individual', '', 'AKAPA3568M', 'Samad@1212', 'akapa3568m25011982', 'Verified', '21-Jul-26', 'karunesh', '8969759995', '2000', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(153, NULL, '2026-27', '153', 'Binod Kumar Sinha', 'individual', '', 'CICPS4115C', 'Ram@2023', 'cicps4115c20091973', 'Verified', '10-Jul-26', 'karunesh', '7488036228', '750', 'Punpun', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(154, NULL, '2026-27', '154', 'ANAND MOHAN', 'individual', '25-01-1986', 'CZTPM4067R', 'Modiji@1947', 'cztpm4067r25011986', 'Verified', '15-Jul-26', 'karunesh', '9308245168', '1000', 'Pankaj Sir', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(155, NULL, '2026-27', '155', 'LEENA kUMARI', 'individual', '', 'AROPK7180L', 'Leena#7180', 'aropk7180l05121970', 'Verified', '12-Aug-26', 'karunesh', '8210718819', '1000', 'Pankaj Sir', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(156, NULL, '2026-27', '156', 'VIKANT KUMAR', 'individual', '29016', 'AKBPK1398N', 'Tnakiv@1978', 'akbpk1398n10061979', 'Verified', '31-Aug-26', 'karunesh', '8676066839', '', 'divisha', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(157, NULL, '2026-27', '157', 'UJJAWAL KUMAR', 'INDIVIDUAL', '', 'APJPG9587Q', 'Ujjawal@2024', 'apjpg9587q10111987', 'Verified', '', 'karunesh', '9934910832', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(158, NULL, '2026-27', '158', 'Vikash Kumar', 'INDIVIDUAL', '32875', 'CGCPK4386F', 'Visha@0991', 'PK4505D', 'verified', '16-Jul-26', 'karunesh', '8252687262', '1000', 'bank employee', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(159, NULL, '2026-27', '159', 'Rahul Ranjan', 'INDIVIDUAL', '12-02-1985', 'ANAPR1515L', 'Drrahul@123', 'anapr1515l12021985', 'verified', '27-Jul-26', 'karunesh', '7782982385', '', 'Doctor', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(160, NULL, '2026-27', '160', 'ir', 'INDIVIDUAL', '19-07-2003', 'HAPPP1774N', 'Priya@2003', 'happp1774n19072003', '', '', '', '9934909004', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(161, NULL, '2026-27', '161', 'DIPTI KUMARI', 'INDIVIDUAL', '34882', 'DYPPK3872N', 'Dipti@1995', 'dyppk3872n07021995', 'Verified', '31-Aug-26', 'karunesh', '8676066839', '', 'VIKANT JI divisha', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(162, NULL, '2026-27', '162', 'Pankaj Kumar', 'INDIVIDUAL', '34737', 'DJRPK3685N', 'Pank6789@', 'djrpk3685n15021988', 'Verified', '16-Jul-26', 'karunesh', '7352613277', '700', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(163, NULL, '2026-27', '163', 'KISHORI SINGH', 'INDIVIDUAL', '15985', 'EVBPS1089F', 'Kishori@1943', 'evbps1089f10061943', '', '', '', '', '', 'High Court', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(164, NULL, '2026-27', '164', 'AMIT KUMAR', 'INDIVIDUAL', '30-10-1967', 'ADZPK8427H', 'Amitk@8375', 'adzpk8427h30101967', 'Verified', '31-Jul-26', 'karunesh', '9334116969', '', 'High Court', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(165, NULL, '2026-27', '165', 'MANJU DEVI', 'INDIVIDUAL', '26817', 'FBMPD3566C', 'Manju@1973', '', 'Verified', '', 'SUKESH', '7992404071', '', 'Shivendra', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(166, NULL, '2026-27', '166', 'SHASHANK KUMAR', 'INDIVIDUAL', '16-04-2001', 'KJUPK0479Q', 'Shashank@2001', 'kjupk0479q16042001', 'Verified', '', 'SUKESH', '', '', 'Shivendra', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(167, NULL, '2026-27', '167', 'RAM NARESH PASWAN', 'INDIVIDUAL', '', 'AFYPP2894Q', 'Ram@9880', 'afypp2894q01011962', '', '', '', '7677061028', '', 'rajib ji father', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(168, NULL, '2026-27', '168', 'NITU SINGH', 'INDIVIDUAL', '19-01-1987', 'GOFPS9516L', 'Nitu@1987', 'gofps9516l19011987', 'Verified', '27-Jul-26', 'karunesh', '8210596588', '1000', 'Dr Rahul', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(169, NULL, '2026-27', '169', 'CHANDAN KUMAR', 'INDIVIDUAL', '30-04-1998', '', 'Kumar@1998', '', '', '', '', '9576693565', '', 'sujay', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(170, NULL, '2026-27', '170', 'SHIV DUTT PATHAK', 'INDIVIDUAL', '34975', 'FERPP1460R', 'Dutt@Sunil1', 'ferpp1460r10031995', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(171, NULL, '2026-27', '171', 'MOHD TAUSIF MALICK', 'INDIVIDUAL', '29954', 'ATSPM2488F', 'Hunk@1999', 'atspm2488f01031982', '', '', '', '9816049783', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(172, NULL, '2026-27', '172', 'ASIF AKHTER', 'INDIVIDUAL', '14-02-1990', 'AOHPA6859A', 'Hunk@2000', 'aohpa6859a14021990', 'Verified', '29-Jul-26', 'karunesh', '99346 91247', '1000', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(173, NULL, '2026-27', '173', 'NIrakay Pvt Ltd', 'Company', '44506', '', 'Nirkaya@110620', '', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(174, NULL, '2026-27', '174', 'Nilanshu Kumar', 'INDIVIDUAL', '27-10-1980', 'ATEPK8224B', 'Nil27@1980', 'atepk8224b27101980', 'Verified', '15-Jul-26', 'karunesh', '7250387659', '1500', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(175, NULL, '2026-27', '175', 'GURUDEV FOUNDATION', 'TRUST', '23-10-2021', 'AAETG4131A', 'Guru@4131', '', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(176, NULL, '2026-27', '176', 'SIDDHI VINAYAK ENTERPRISES', '', '', 'AETFS2881J', 'Vikesh@2023', '', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(177, NULL, '2026-27', '177', 'Ravi Kumar', '', '', 'DGPPK1442C', 'Rravi4709@123', 'dgppk1442c31081995', '', '', '', '', '', 'vikky friend', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(178, NULL, '2026-27', '178', 'VISHWAJIT KUMAR SHARMA', 'INDIVIDUAL', '', 'EYPPS3896P', 'Patna@1234', 'eypps3896p15011989', 'Verified', '', 'SUKESH', '9507561346', '', '3yeras prepared', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(179, NULL, '2026-27', '179', 'Anil Kumar Singh', 'Anil Kumar Singh', '', 'ERLPS5208E', 'Anil@1947', 'erlps5208e21021986', 'Verified', '13-Oct-26', 'karunesh', '', '', 'dr piyush', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(180, NULL, '2026-27', '180', 'AVINASH KUMAR', 'INDIVIDUAL', '', 'BJXPK9901M', 'Avinash@1975', 'bjxpk9901m01101975', '', '', '', '', '', 'LOVE SINGH', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(181, NULL, '2026-27', '181', 'ABHILASHA VERMA', 'INDIVIDUAL', '20-01-1976', '', 'Verma@123', '', '', '', '', '', '', 'BIOVILIN', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(182, NULL, '2026-27', '182', 'MANISH KUMAR', '', '', 'AOAPK3080Q', 'Manish#83', 'aoapk3080q15021983', '', '', '', '', '', 'SBI-RAJIV', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(183, NULL, '2026-27', '183', 'Arati Kumari', '', '', 'ERVPK9384R', 'Arti@567', 'ervpk9384r19101990', '', '', '', '', '', 'LOVE SINGH', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(184, NULL, '2026-27', '184', 'RAVI RANJAN', 'INDIVIDUAL', '', '', 'Ravi@1992', '', '', '', '', '9510531375', '', 'SBI-RAJIV', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(185, NULL, '2026-27', '185', 'ABHINAV SINHA', '', '', 'BMSPP2198F', 'Abhinav@123', 'bmspp2198f20011990', '', '', '', '', '', 'HARENDRA JI', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(186, NULL, '2026-27', '186', 'SUDHIR KUMAR', 'INDIVIDUAL', '15-05-1968', 'ANOPK4154A', 'Sudhir@1968', 'anopk4154a15051968', 'Verified', '3-Jun-26', 'karunesh', '7294140485', '1000', 'ENGINEER', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(187, NULL, '2026-27', '187', 'AKHILESH KUMAR', 'INDIVIDUAL', '15-08-1984', 'ANDPK5713A', 'July@2023', 'andpk5713a15081984', 'Verified', '7-Jul-26', 'Karunesh', '9531950104', '', 'SBI-MANISH', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(188, NULL, '2026-27', '188', 'SATYANANDAN KUMAR', 'INDIVIDUAL', '17-12-1991', 'BMDPK0659R', 'Utsav@1991', 'bmdpk0659r17121991', 'Verified', '7-Jul-26', 'Karunesh', '8968917708', '1000', 'SBI-RAJIV', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(189, NULL, '2026-27', '189', 'RINKI KUMARI', 'INDIVIDUAL', '34040', 'GAKPK2517L', 'Rinki@1993', 'gakpk2517l12031993', 'Verified', '22-Jun-26', 'Karunesh', '9110923406', '1000', 'DR NIRANJAN', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(190, NULL, '2026-27', '190', 'Jyoti Kumari Rajak', 'INDIVIDUAL', '33981', 'DDSPR4278F', 'Jyoti@123', 'ddspr4278f12011993', 'Verified', '26-Jul-26', 'Karunesh', '7488591853', '1500', 'IGIMS', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(191, NULL, '2026-27', '191', 'MANGAL CHAND LAMBA', 'INDIVIDUAL', '21-01-1990', 'AMTPL5138M', 'Mangal@123', '', 'Verified', '26-Jul-26', 'Karunesh', '7014842183', '850', 'IGIMS', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(192, NULL, '2026-27', '192', 'VISHAL KUMAR', 'INDIVIDUAL', '33970', '', 'Sunday@mon1', '', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(193, NULL, '2026-27', '193', 'NIRANJAN KUMAR', 'INDIVIDUAL', '33420', 'BVHPK2568N', 'Jay@123amit', 'bvhpk2568n01071991', 'Verified', '22-Jun-26', 'Karunesh', '8709017819', '1000', 'DR NIRANJAN', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(194, NULL, '2026-27', '194', 'Dharmendra Kumar Jha', 'INDIVIDUAL', '26888', 'AIFPJ4742H', 'Jha@89@dk', 'aifpj4724h08121973', 'Verified', '31-Aug-26', 'karunesh', '9835408526', '', 'DK JHA SYS', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(195, NULL, '2026-27', '195', 'KAPILDEO PRASAD SINHA', 'INDIVIDUAL', '18056', 'AHGPS2616F', 'Prasad@2024', 'ahgps2616f06071949', '', '', '', '', '', 'SUMAN JI', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(196, NULL, '2026-27', '196', 'Kumari Mridula Sharan', 'INDIVIDUAL', '', 'AIMPS8627H', 'Kumari@2024', 'aimps8627h16081959', 'Verified', '9-Jun-26', 'Karunesh', '9431078387', '1000', 'SUMAN JI', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(197, NULL, '2026-27', '197', '', 'INDIVIDUAL', '', 'AFAPK0324C', 'Narendra@1964', 'afapk0324c01011964', 'Verified', '21-Jul-26', 'Karunesh', '', '3500', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(198, NULL, '2026-27', '198', 'ARUN PRAKASH RAJAK', 'INDIVIDUAL', '28130', '', 'aprakash@77', '', '', '', '', '', '', 'pankaj sir', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(199, NULL, '2026-27', '199', 'PANKAJ KUMAR', 'INDIVIDUAL', '', '', 'Swati@123', '', '', '', '', '', '', 'VICKY RAVI FRND', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(200, NULL, '2026-27', '200', 'AJEET PRATAP SINGH', 'INDIVIDUAL', '20-09-1987', 'BGIPS2652F', 'Ajeet@1234', 'bgips2652f20091987', 'Verified', '', 'karunesh', '7905973137', '', 'AKHILESH SBI FRND', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(201, NULL, '2026-27', '201', 'DEEPAK  KUMAR', 'INDIVIDUAL', '19-02-1990', 'DWSPK2103K', 'r anike', 'dwspk2103k19021990', '', '', '', '', '', 'pankaj sir hc', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(202, NULL, '2026-27', '202', 'Raju Kumar', 'INDIVIDUAL', '32509', 'CUEPK7542M', 'Swaraj@1989', 'cuepk7542m01011989', '', '', '', '7838260292', '', 'sbi bank', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(203, NULL, '2026-27', '203', 'RAJEEV KUMAR', 'INDIVIDUAL', '45453', 'CKQPK2844C', 'Sitaram@1999', 'ckqpk2844c10061984', 'Verified', '13-Oct-26', 'karunesh', '', '', 'dr navin ke through', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(204, NULL, '2026-27', '204', 'NUSRAT PARWEEN', 'INDIVIDUAL', '32874', 'BVRPP4334B', 'samad@1215', 'bvrpp4334b01011990', 'Verified', '21-Jul-26', 'karunesh', '8969759995', '1500', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(205, NULL, '2026-27', '205', 'SARITA KUMARI', 'INDIVIDUAL', '27030', 'AGQPK8330F', 'Mitthi@15', 'agqpk8330f01011974', '', '', '', '', '', 'Akhauri akhilesh mf', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(206, NULL, '2026-27', '206', 'ANJANI MADHUKAR', 'INDIVIDUAL', '15-02-1988', 'KZGPK0291E', 'Anjani@1988', 'kzgpk0291e15021988', 'Verified', '31-Jul-26', 'karunesh', '9507813555', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(207, NULL, '2026-27', '207', 'RASHMI SINHA', 'INDIVIDUAL', '27-05-1986', 'CHDPS2867K', 'Aug@2018', 'chdps2867k27051986', '', '', '', '9693532979', '', 'SBI GHANDI MAIDAN', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(208, NULL, '2026-27', '208', 'PRADEEP KUMAR CHAUDHARY', 'INDIVIDUAL', '36476', 'BSVPC0107Q', 'Tajpur@2026', 'bsvpc0107q12111999', 'Verified', '31-Aug-26', 'karunesh', '', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(209, NULL, '2026-27', '209', 'SHEO KUMAR', 'INDIVIDUAL', '23805', 'AGZPK5501H', 'kumar@1965', 'agzpk5501h04031965', 'Verified', '31-Jul-26', 'karunesh', '8651359999', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(210, NULL, '2026-27', '210', 'DURGESH KUMAR', 'INDIVIDUAL', '14-12-1987', 'DVDPK0157B', 'Durgesh@1987', 'dvdpk0157b14121987', '', '', '', '', '', 'VICKY RAVI FRND', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(211, NULL, '2026-27', '211', 'SUDHIR SAGAR', 'INDIVIDUAL', '31636', 'DBSPS3906K', 'Sagar@2024', 'dbsps3906k12081986', '', '', '', '8540875507', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(212, NULL, '2026-27', '212', 'AVINASH KUMAR', 'INDIVIDUAL', '36926', 'JBAPK1322P', 'Avanish@2024', 'jbapk1322p04022001', '', '', '', '9631474818', '', 'DR KAMAT', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(213, NULL, '2026-27', '213', 'POONAM KUMARI', 'INDIVIDUAL', '31419', 'ESLPK3603J', 'Poonam@2024', 'eslpk3603j01071986', '', '', '', '7870806674', '', 'DR KAMAT', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(214, NULL, '2026-27', '214', 'MIRTUNJAY PANDAY', 'INDIVIDUAL', '30-10-1993', 'CDXPP5604F', 'Panday@2025', 'cdxpp5604f30091993', '', '', '', '8109560285', '', 'DR NIRANJAN', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(215, NULL, '2026-27', '215', 'RAMBABU RAY', 'INDIVIDUAL', '', 'BABPR8097L', '\"@Babpr8097l', 'babpr8097l09101975', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(216, NULL, '2026-27', '216', 'ASHUTOSH NANDAN', 'INDIVIDUAL', '36165', 'BCTPN7132A', 'Nandan@2024', 'bctpn7132a05011999', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47');
INSERT INTO `itr_compliance_records` (`id`, `record_code`, `return_ay`, `s_no`, `entity_name`, `entity_type`, `origin_date`, `pan`, `portal_password`, `remark`, `verification_status`, `verification_date`, `filed_by`, `mobile_no`, `amount`, `notes_remarks`, `created_by`, `created_at`, `updated_at`) VALUES
(217, NULL, '2026-27', '217', 'SUCHITA KUMARI', 'INDIVIDUAL', '27134', '', 'Suchi*1974#', '', '', '', '', '7004735001', '', 'RAJIV SBI', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(218, NULL, '2026-27', '218', 'RAUSHAN KUMAR YADAV', 'individual', '33984', 'CQCPK5767Q', 'Kumar@5767q', 'cqcpk5767q15011993', '', '', '', '9304794337', '', 'audit shares', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(219, NULL, '2026-27', '219', 'SUMAN SAURABH', 'individual', '31-12-1973', 'ARAPS7708L', 'Suman@770p', 'araps7708l31121973', 'Verified', '27-Jul-26', 'Karunesh', '7979081825', '2000', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(220, NULL, '2026-27', '220', 'POONAM KUMARI', 'individual', '27517', 'AMCPK0471F', 'Mahadev@2025', 'amcpk0471f05031975', 'Verified', '29-Jul-26', 'Karunesh', '7781008110', '', 'akhilesh ji MF', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(221, NULL, '2026-27', '221', 'SAURAV KUMAR', 'individual', '33520', 'DEUPK1467Q', 'Kumar@2024', 'deupk1467q10091991', 'Verified', '31-Aug-26', 'SUKESH', '9733443777', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(222, NULL, '2026-27', '222', 'NEHA KUMARI', 'individual', '22/12/1992', 'JZOPK6380R', 'Kumari@2024', 'jzopk6380r22121992', 'verified', '31-Aug-26', 'SUKESH', '9507051593', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(223, NULL, '2026-27', '223', 'RAJEEV RANJAN', 'individual', '25-11-1985', 'BDKPR3346G', 'Rajiv@987', 'bdkpr3346g25111985', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(224, NULL, '2026-27', '224', 'BIJAY PRAKASH SINGH', 'individual', '25235', 'BDHPS2834R', 'Singh@2030', 'bdhps2834r02011969', 'VERIIFED', '29-Aug-26', 'SUKESH', '9473237074', '1000', 'suman ji madhu physio', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(225, NULL, '2026-27', '225', 'MITHILESH KUMAR', 'individual', '35343', 'EPUPK1592G', 'Kumar@2024', 'epupk1592g10051996', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(226, NULL, '2026-27', '226', 'LOVELY KUMARI', 'individual', '35922', 'IVCPK1960C', 'Lovely@2026', 'ivcpk1960c05071998', '', '', '', '8340363175', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(227, NULL, '2026-27', '227', 'PRIYA KUMARI', 'individual', '35012', 'DXIPK1103C', 'Prity@8765', 'dxipk1103c11091995', '', '', '', '', '', 'i do nail', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(228, NULL, '2026-27', '228', 'DEONARAYAN PRASAD YADAV', 'individual', '20519', 'AAIPY3880A', 'Takeme@2high', 'aaipy3880a03051956', '', '', '', '', '', 'DEfective rtrn corrected', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(229, NULL, '2026-27', '229', 'KAMLENDU KUMAR', 'individual', '32782', 'FVGPK3346P', 'Sonu@12345', 'fvgpk3346p10011989', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(230, NULL, '2026-27', '230', 'SATYA SAI EDUCATIONAL AND CHARITABLE', 'TRUST', '', 'ABDTS0739C', 'San@123*', '', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(231, NULL, '2026-27', '231', 'MANTOSH KUMAR', 'individual', '', 'IRAPK3049C', 'Mantoshk357@', '', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(232, NULL, '2026-27', '232', 'VIRENDRA TIWARI', 'individual', '', 'APTPT6638K', 'Tiwari@viren66', '', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(233, NULL, '2026-27', '233', 'SANJEEV KUMAR', 'individual', '', 'CBGPK2675C', '', '', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(234, NULL, '2026-27', '234', 'AGADHANIMUS PVT LTD', 'Co', '', 'AATCA9513G', 'Sunny@890', '', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(235, NULL, '2026-27', '235', 'UDAY RANA', 'individual', '', 'ANIPR6425K', '', '', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(236, NULL, '2026-27', '236', 'NIDHIR RANJAN', 'individual', '', 'BURPR6864F', 'Ranjan@1982', '', '', '', '', '7979085344', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(237, NULL, '2026-27', '237', 'ANISHA KUMARI', 'individual', '', 'DHZPK7842D', 'DHZPK7842D', 'DHZPK7842D', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(238, NULL, '2026-27', '238', 'VISHAL KUMAR SRIVASTAVA', 'individual', '31-10-1985', 'BLKPS0604N', 'Vishal-@0604', '', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(239, NULL, '2026-27', '239', 'DHIRAJ KUMAR', 'individual', '18-12-1998', 'GGOPK6633M', 'Tajpur@2025', '', 'Verified', '31-Aug-26', 'karunesh', 'GGOPK6633M', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(240, NULL, '2026-27', '240', 'ANIL KUMAR', 'individual', '23-10-1997', 'FNYPK3488N', 'Kumar@2025', '', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(241, NULL, '2026-27', '241', 'ABHINAV SINHA', 'individual', '31-10-2001', 'MNHPS5017F', '8210@Abhi', 'mnhps5017f31102001', 'Verified', '26-Jun-26', 'Karunesh', '', '1500', 'Harendra', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(242, NULL, '2026-27', '242', 'SUNIL KUMAR', 'individual', '27469', 'CBUPK0735M', 'Mahadev@2025', 'cbupk0735m16031975', 'Verified', '2-Jul-26', 'Karunesh', '9709556030', '2000', 'Suman Jee', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(243, NULL, '2026-27', '243', 'GAURAV KUMAR SINHA', 'individual', '33953', 'DEVPS0118M', 'Kumar@1992', 'devps0118m15121992', 'verified', '', 'Karunesh', '', '1000', 'Mridual sharan', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(244, NULL, '2026-27', '244', 'MALTI DEVI', 'individual', '22561', 'BSKPD8057R', 'Malti@1691', 'bskpd8057r10071961', 'verified', '17-Jun-26', 'Karunesh', '8002232147', '1000', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(245, NULL, '2026-27', '245', 'KUNDAN KUMAR', 'individual', '21-10-1988', 'BPKPK2065M', 'Chandan@123', 'bpkpk2065m21101988', 'verified', '20-Jul-26', 'Karunesh', '9798844088', '1000', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(246, NULL, '2026-27', '246', 'JAGANNATH PRASAD', 'Individual', '15-02-1965', 'AHUPP5943J', 'Ahupp5943@12#', 'ahupp5943j15021965', 'Verified', '2-Jul-26', 'Karunesh', '9334409959', '1000', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(247, NULL, '2026-27', '247', 'ARJUN KUMAR', 'Individual', '26054', 'DZGPK0342R', 'Arjun@123#', 'dzgpk0342r05011971', '', '', '', '7319882639', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(248, NULL, '2026-27', '248', 'NITU KUMARI', 'Individual', '32253', 'BEDPK3114H', 'Nitu@123456', 'bedpk3114h20041988', 'Verified', '23-Jun-26', 'Karunesh', '8123471854', '1500', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(249, NULL, '2026-27', '249', 'MUKESH KUMAR', 'Individual', '', 'BHCPK3710M', 'Sbin@12345', '', 'Verified', '15-Jul-26', 'Karunesh', '8725045814', '1000', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(250, NULL, '2026-27', '250', 'LAL BABU PANDIT', 'Individual', '02-01-1960', 'AHVPP3742L', 'Pandit@123#', 'ahvpp3742l02011960', 'Verified', '7-Jul-26', 'Karunesh', '9504047222', '1000', 'eLECTRICITY', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(251, NULL, '2026-27', '251', 'SANJAY KUMAR MISHRA', 'Individual', '26299', 'BGNPM0036L', 'Bgnpm0036l@', 'bgnpm0036l01011972', '', '', '', '', '', 'eLECTRICITY', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(252, NULL, '2026-27', '252', 'INDRADEO SINGH', 'Individual', '45849', 'AIBPS0843A', 'Raman@2025', 'aibps0843a06061960', 'Verified', '14-Jul-26', 'Karunesh', '9973064329', '1000', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(253, NULL, '2026-27', '253', 'RANJEET KUMAR', 'Individual', '26054', 'CZQPK3474F', 'Ranjit@123#', 'czqpk3474f05011973', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(254, NULL, '2026-27', '254', 'RUBY KUMARI', 'Individual', '22/07/2025', 'DDYPK9108P', 'Rubyk#2026', 'ddypk9108p04021985', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(255, NULL, '2026-27', '255', 'TAKSHAK CONSTRUCTIONSERVICES PVT', 'company', '', 'AAKCT0443P', 'Takshak@2025', 'aakct0443p12042023', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(256, NULL, '2026-27', '256', 'ARUN KUMAR RAI', 'Individual', '25934', 'ADUPR9117N', 'Adup@123', 'adupr9117n01011971', 'Verified', '12-Aug-26', 'karunesh', '9931532420', '', 'iocl', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(257, NULL, '2026-27', '257', 'ANUJA KUMARI', 'Individual', '25/07/2025', 'ESVPK4802B', 'Annu#2026', 'esvpk4802b30121990', 'VERIFIED', '31-Jul-26', 'karunesh', '9473087546', '', 'suman ji suman', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(258, NULL, '2026-27', '258', '', '', '', '', '', '', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(259, NULL, '2026-27', '259', 'REENA KUMARI', 'Individual', '34004', 'GQWPK4718P', 'Rina@7890', 'gqwpk4718p02041993', '', '', '', '', '', 'IGIMS', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(260, NULL, '2026-27', '260', 'DEEPSHIKHA KUMARI', 'Individual', '34244', 'DMGPK1884M', 'Game@2025', 'dmgpk1884m10021993', '', '', '', '8340408320', '', 'IGIMS', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(261, NULL, '2026-27', '261', 'Arvind Kumar', 'Individual', '14/01/1964', 'AJIPK7321H', 'Arvind@1234', 'ajipk7321h14011964', 'Verified', '1-Jun-26', 'Karunesh', '', '1000', 'LABOUR DEP', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(262, NULL, '2026-27', '262', 'Bina KUmari', 'Individual', '', 'DUBPK0428J', 'Bina@098', 'dubpk0428j12021994', '', '', '', '6204355854', '', 'igims', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(263, NULL, '2026-27', '263', 'SATISH KUMAR', 'Individual', '16-05-1985', 'AMDPK3256D', 'Khushi@123', 'amdpk3256d16051985', 'verified', '15-Jul-26', 'Karunesh', '9531932841', '1000', 'SATISH', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(264, NULL, '2026-27', '264', 'PRAVEEN KUMAR SINGH', 'Individual', '22/08/2025', 'HGPPS4665M', 'Praveen#4665', 'hgpps4665m03121998', '', '', '', '7903072900', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(265, NULL, '2026-27', '265', 'SUNIL KUMAR', 'Individual', '23/03/1986', 'FUEPK5873E', 'Sunil@321', 'fuepk5873e23031986', 'Verified', '26-Jul-26', 'karunesh', '9610972264', '1500', 'igims', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(266, NULL, '2026-27', '266', 'AMIT KUMAR', 'Individual', '', 'BGAPK3218D', 'Amitkumar@1', 'bcdpk4858e15061983', '', '', '', '', '', 'JIVIKA', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(267, NULL, '2026-27', '267', 'PANKAJ KUMAR', 'Individual', '15-06-1983', 'BCDPK4858E', 'Jeevika@123', 'bgapk3218d22051979', '', '', '', '', '', 'JIVIKA', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(268, NULL, '2026-27', '268', 'TRILOKINATH', 'Individual', '', 'ABYPT7242A', 'Abypt7242a#', '', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(269, NULL, '2026-27', '269', 'RAMESH KUMAR', 'Individual', '', 'ANIPK0928N', 'Jaihind@0621', 'anipk0928n01031983', 'verified', '15-Jul-26', '', '', '2000', 'SATISH', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(270, NULL, '2026-27', '270', 'CHITRANJAN KUMAR', 'Individual', '', 'AMDPK3255A', 'chitranjan@133', 'amdpk3255a19041984', 'verified', '15-Jul-26', 'Karunesh', '7977910576', '2000', 'SATISH', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(271, NULL, '2026-27', '271', 'NAND KISHORE', 'Individual', '', 'ALPPP2764E', 'bOND@133643', 'alppp2764e12091983', 'Verified', '', 'Karunesh', '8281817748', '1000', 'SATISH', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(272, NULL, '2026-27', '272', 'CHANDESHWAR PRASAD', 'Individual', '', 'BRSPP4657A', 'Prasad@1986', 'brspp4657a20101986', 'Verified', '', 'karunesh', '9449504205', '1000', 'SATISH', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(273, NULL, '2026-27', '273', 'AJAGAIBI NATH', 'Individual', '', 'AEDPN6475P', 'Sheetal@73', 'aedpn6475p05011973', 'Verified', '', 'karunesh', '7589492275', '2000', 'SATISH', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(274, NULL, '2026-27', '274', 'PUJA KUMARI', 'individual', '', 'DEXPK8815K', 'Puja#8815', 'dexpk8815k25121988', 'Verified', '28-Jul-26', 'karunesh', '9852023784', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(275, NULL, '2026-27', '275', 'ASHISH KUMAR PANCHAL', 'Individual', '33669', 'CSTPP1761Q', 'Ashis@12309', 'cstpp1761q06031992', '', '', '', '9529439618', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(276, NULL, '2026-27', '276', 'SOURABH KUMAR', 'Individual', '33202', 'DTBPK0362J', 'Abcd@1234', 'dtbpk0362j25111990', 'Verified', '', 'Karunesh', '7004877004', '2000', 'SATISH', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(277, NULL, '2026-27', '277', 'AMIT KUMAR', 'Individual', '22/05/1979', 'BGAPK3218D', 'Amitkumar@1', 'bgapk3218d22051979', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(278, NULL, '2026-27', '278', 'ANUPAMA', 'Individual', '16-10-1986', 'BBJPA0604F', 'Ramsita@123', 'bbjpa0604f16101986', 'Verified', '27-Jul-26', 'Karunesh', '', '1000', 'DR RAJEEV', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(279, NULL, '2026-27', '279', 'VINAY KUMAR', 'Individual', '45785', 'AAKPY7712M', 'Sujeet@1234', 'aakpy7712m05081962', '', '', '', '8804409574', '', 'MADUMALTI', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(280, NULL, '2026-27', '280', 'RUSHAN KUMAR', 'Individual', '32629', 'DKLPK3463H', 'Raushan@25', 'dklpk3463h05011989', 'Verified', '26-Jul-26', 'karunesh', '9831299486', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(281, NULL, '2026-27', '281', 'JYOTI KUMAR DINKAR', '', '', 'ATUPD3326P', '@ALNPR8630H', 'atupd3326p16071983', '', '', '', '', '', 'igims doctor', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(282, NULL, '2026-27', '282', 'RAMESH JHA', 'Individual', '25-04-1993', 'AVDPJ9486H', 'Ramesh@1950', 'avdpj9486h25041993', 'verified', '16-Jun-26', 'karunesh', '7566201720', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(283, NULL, '2026-27', '283', 'ANKUR SINHA', 'Individual', '', 'BMYPS1202B', 'Ankur@1202', 'bmyps1202b19111982', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(284, NULL, '2026-27', '284', 'HARESHWAR PRASAD SINGH', '', '', 'ALLPS8870L', 'HARESh@2025', 'allps8870l06021942', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(285, NULL, '2026-27', '285', 'YOGENDRA NATH JHA', '', '', 'ACSPJ5483A', 'Ynjha@1953', 'acspj5483a08071953', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(286, NULL, '2026-27', '286', 'ROSHANI ARYA', 'Individual', '13-07-2005', 'GCJPA1952A', 'Roshni@1952', 'gcjpa1952a13072005', 'Verifed', '', 'SUKESH', '6200040990', '', 'vidya ji', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(287, NULL, '2026-27', '287', 'KANTI SINGH', 'Individual', '15-11-1966', 'BPEPS4813M', 'GAMe@2025', 'bpeps4813m15111966', 'Verified', '20-Aug-26', 'karunesh', '8757882168', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(288, NULL, '2026-27', '288', 'SUDHIR KUMAR', 'Individual', '21551', 'ABVPK0660L', 'sudhir@1959', 'abvpk0660l01011959', '', '', '', '8809004253', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(289, NULL, '2026-27', '289', 'SWATI KUMARI', 'Individual', '34308', 'CXUPK7369H', 'Swati@123', 'cxupk7369h05121993', '', '', '', '9801881729', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(290, NULL, '2026-27', '290', 'DRISHTY KUMARI', 'Individual', '35370', 'DVAPK8612L', 'Drishty@1996', 'dvapk8612l11011996', '', '', '', '7970895783', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(291, NULL, '2026-27', '291', 'MALTI KUMARI', 'INDIVIDUAL', '15-04-1987', 'CMRPK1855N', 'Pmmodiji@1947', 'cmrpk1855n15041987', 'Verified', '23-Jun-26', 'karunes', '9472087441', '2000', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(292, NULL, '2026-27', '292', 'ROUSHAN BANBARIY', 'INDIVIDUAL', '33670', 'CQVPB7604N', 'Banbariya@123', 'cqvpb7604n03071992', '', '', '', '7382523557', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(293, NULL, '2026-27', '293', 'RITESH KUMAR SAH', 'INDIVIDUAL', '21-12-1988', 'CFGPS9762A', 'rks576468@', 'cfgps9762a21121988', '', '', '', '9699088407', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(294, NULL, '2026-27', '294', 'Aditya Kumar', 'INDIVIDUAL', '32813', 'BDFPK7957K', 'Game@2029', 'bdfpk7957K11011989', 'Not', '', 'karunesh', '7717723570', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(295, NULL, '2026-27', '295', 'VIMLESH KUMAR', 'INDIVIDUAL', '28859', 'AQZPK8860H', 'Sona@7890', 'aqzpk8860h01041979', 'Verified', '13-Aug-26', 'karunesh', '9835027269', '1500', 'vimlesh', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(296, NULL, '2026-27', '296', 'SUNITA KUMARI', 'INDIVIDUAL', '33154', 'GXIPK2277J', 'Radha@123', 'gxipk2277j10081990', 'Verified', '13-Aug-26', 'karunesh', '8409106393', '1500', 'vimlesh', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(297, NULL, '2026-27', '297', 'BALKRISHAN', 'INDIVIDUAL', '31-12-1982', 'AONPB5129C', 'Modi@1947', 'aonpb5129c31121982', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(298, NULL, '2026-27', '298', 'SANJAY PRAKASH VERMA', 'INDIVIDUAL', '20-11-1968', 'ADLPV0120G', 'Bhavya@20023', 'adlpv0120g20111968', '', '', '', '9334118556', '', 'SARAD VERMA', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(299, NULL, '2026-27', '299', 'MOUSAMI BHARATI', 'INDIVIDUAL', '30077', 'EIOPB6807G', 'Bharti@2025', 'eiopb6807g05061982', '', '', '', '6201865738', '', 'DIGVIJAY', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(300, NULL, '2026-27', '300', 'VIOLET MICHAEL', 'INDIVIDUAL', '21159', 'ATVPM1988K', 'Reshma@2809', 'atvpm1988k05121957', 'Verified', '25-Jul-26', 'Karunesh', '8285830091', '', 'Samriddhi', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(301, NULL, '2026-27', '301', '', '', '', 'EPGPK2246H', 'Nehanilesh@12', '', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(302, NULL, '2026-27', '302', 'RATAN KUMAR', 'Individual', '35648', 'KMTPK4505D', 'Ratan@1990', 'kmtpk4505d08061997', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(303, NULL, '2026-27', '303', 'KAMLENDU KUMAR', 'Individual', '32782', 'FVGPK3346P', 'Sonu#3446', 'fvgpk3346p10011989', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(304, NULL, '2026-27', '304', 'MITHILESH KUMAR', 'Individual', '29-05-1999', 'GZJPK3873F', 'Kumar#2026', 'gzjpk3873f29051999', 'Verified', '31-Jul-26', 'karunesh', '8294386384', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(305, NULL, '2026-27', '305', '', '', '28788', 'AMYPK4814C', 'Nandu@123', 'amypk4814c25101978', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(306, NULL, '2026-27', '306', 'RIYA KUMARI', 'Individual', '34752', 'FXFPK4930L', 'Kumari@2025', 'fxfpk4930l22021995', 'Verified', '4-Jul-26', 'karunesh', '8709901308', '1500', 'dr anil', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(307, NULL, '2026-27', '307', 'AJAY KUMAR SINHA', 'Individual', '23229', 'DYAPS1861N', 'Vinay@2026', 'dyaps1861n06081963', 'Verified', '22-Jul-26', 'Karunesh', '9304794722', '500', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(308, NULL, '2026-27', '308', 'REKHA SINHA', 'Individual', '25934', 'LVQPS2298E', 'Rekha@2026', 'lvqps2298e01011971', 'Verified', '22-Jul-26', 'Karunesh', '9798658900', '500', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(309, NULL, '2026-27', '309', 'KUNAL MANISH', 'Individual', '35875', 'DZZPM0322L', 'Manish@1990', 'dzzpm0322l21031998', 'Verifed', '', 'karunesh', '8434632414', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(310, NULL, '2026-27', '310', 'ASHUTOSH', 'Individual', '35956', 'CHXPA8080N', 'Aman@1980', 'chxpa8080n06101998', 'Verified', '1-Jun-26', 'karunesh', '8229894996', '1000', 'LABOUR DEPT', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(311, NULL, '2026-27', '311', 'Bela Devi', 'Individual', '23743', 'EGOPD3127H', 'Bela@1965', 'egopd3127h01011965', 'Verified', '9-Jun-26', 'karunesh', '', '1000', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(312, NULL, '2026-27', '312', 'Sonu Kumar', 'Individual', '35776', 'GHHPK6825F', 'Sonu@1947', 'ghhpk6825f12121997', 'Verified', '26-Jun-26', 'karunesh', '7480088161', '1000', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(313, NULL, '2026-27', '313', 'SUBHAM RAJ', 'Individual', '35316', 'CITPR4742M', 'Subh@909Raj', 'citpr4742m08091996', 'Verified', '30-Jun-26', 'karunesh', '7992256326', '2000', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(314, NULL, '2026-27', '314', '', '', '', 'JGPPK8701L', '', 'jgppk8701l', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(315, NULL, '2026-27', '315', 'ABHILASHA VERMA', 'Individual', '20-01-1976', 'BNYPV0273L', 'Sharad@123', 'bnypv0273l20011976', 'Verified', '7-Jul-26', 'karunesh', '7992231262', '2000', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(316, NULL, '2026-27', '316', 'MITHILESH KUMAR', 'Individual', '02-12-1954', 'AGSPK8974F', 'Sitaram@1950', 'agspk8974f02121954', 'Verified', '8-Jul-26', 'karunesh', '9820962423', '2500', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(317, NULL, '2026-27', '317', '', 'Individual', '15-09-1985', 'BDCPK3897F', 'Ramji@1950', 'bdcpk3897f15091985', 'Verified', '8-Jul-26', 'karunesh', '9820962423', '3000', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(318, NULL, '2026-27', '318', 'Kanhaiya Kumar', 'Individual', '18-08-1998', 'JGPPK8701L', 'Kanhaiya@2026*', 'jgppk8701l18081998', 'Verified', '10-Jul-26', 'karunesh', '9934249057', '1000', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(319, NULL, '2026-27', '319', 'CHANDAN KUMAR', 'Individual', '15-02-1981', 'DOSPK1674D', 'Chandan@123', 'dospk1674d15021981', 'VERIFIED', '20-Jul-26', 'karunesh', '8757127527', '1000', 'satish', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(320, NULL, '2026-27', '320', 'KUMAR VIKRAM', 'Individual', '14-08-1975', 'AEBPV1345Q', 'Patna@123', 'aebpv1345q14081975', 'Verified', '14-Jul-26', 'karunesh', '9934305175', '2500', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(321, NULL, '2026-27', '321', 'KUMAR VIKRAM', 'Individual', '10-07-1970', 'ACFPR7437P', 'Chandrama@123#', 'acfpr7437p10071970', 'Verified', '14-Jul-26', 'karunesh', '8757714980', '1000', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(322, NULL, '2026-27', '322', 'MUNNI GUPTA', 'Individual', '', 'BRXPG7256H', 'Khushi@12', 'brxpg7256h', 'Verified', '21-Jul-26', 'Karunesh', '', '1000', 'Satish', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(323, NULL, '2026-27', '323', 'KUMAR SAURABH', 'Individual', '14-10-1988', 'ESXPS4698F', 'Saurabh@123', 'esxps4698f14101988', 'Verified', '20-Jul-26', 'Karunesh', '9007130252', '1500', 'Dr Saurabh', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(324, NULL, '2026-27', '324', 'NANCY', 'Individual', '14-06-1995', 'ATYPN5254E', 'Nancy@856', 'atypn5254e14061995', 'Verified', '20-Jul-26', 'Karunesh', '9007130252', '1500', 'Dr Saurabh', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(325, NULL, '2026-27', '325', 'SUNIL KUMAR', 'Individual', '01-01-1984', 'CLDPK0384H', 'Sunil@8998', 'cldpk0384h01011984', 'Verifed', '16-Jul-26', 'Karunesh', '7908305361', '1000', 'Satish', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(326, NULL, '2026-27', '326', '', 'Individual', '', 'AIUPS6821P', 'Mahesh@1954', 'aiups6821p', 'Verifed', '20-Jul-26', 'Karunesh', '9430890136', '1000', 'Dean VC', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(327, NULL, '2026-27', '327', 'AMAN KUMAR GUPTA', 'Individual', '30-03-2000', 'CSYPG2302K', 'Akshay@1234567', 'csypg2302k30032000', 'Verified', '28-Jul-26', 'karunesh', '7004358829', '4000', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(328, NULL, '2026-27', '328', 'BIJENDRA KUMAR BHARTI', 'Individual', '15-05-1985', 'BKAPB5788F', 'Bharti@12345', 'bkapb5788f15051985', 'Verified', '21-Jul-26', 'karunesh', '8427296580', '1000', 'satish', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(329, NULL, '2026-27', '329', 'Mangal Hansda', 'Individual', '12-04-1999', 'ATUPH0185J', 'Mangal@2026', 'atuph0185j12041999', 'Verified', '25-Jul-26', 'karunesh', '7319706895', '1000', 'IOCL', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(330, NULL, '2026-27', '330', 'AKHILESH KUMAR SINGH', 'Individual', '01-02-1964', 'ADFPS1191J', 'Akhilesh@1964', 'adfps1191j01021964', 'Verified', '21-Jul-26', 'Karunesh', '9431860625', '2000', 'Vimlesh Bhaiya', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(331, NULL, '2026-27', '331', 'VIDYA KUMARI', 'Individual', '05-07-1990', 'EBJPK2648A', 'Ramji@1950', 'ebjpk2648a05071990', 'Verified', '23-Jul-26', 'karunesh', '7979723281', '1500', 'IGIMS', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(332, NULL, '2026-27', '332', 'Pranati', 'Individual', '', 'EBCPP7237R', 'Pranati@2026', 'ebcpp7237r', 'Verified', '25-Jul-26', 'karunesh', '', '0', 'RAM DARASH BABU', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(333, NULL, '2026-27', '333', 'Sanjeev Kumar Lal', 'Individual', '01/01/1967', 'ABEPL4842J', 'Sanjeev@1950', 'abepl4842j01011967', 'Verified', '25-Jul-26', 'karunesh', '', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(334, NULL, '2026-27', '334', 'POONAM LAL', 'Individual', '95-05-1973', 'ABRPL3107B', 'Poonam@123', 'abrpl3107b95051973', 'Verified', '29-Jul-26', 'karunesh', '7631174111', '', 'ADPS', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(335, NULL, '2026-27', '335', 'Abhay Kumar', 'Individual', '', 'AVIPK1698K', 'Avipk1698@k', 'avipk1698k', '', '', '', '9431002643', '', 'SAI MEDICO', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(336, NULL, '2026-27', '336', 'NEHA KUMARI', 'Individual', '15-10-1994', 'IGWPK3858J', 'Neha@2026#', 'igwpk3858j15101994', 'NOT', '30-Jul-26', 'SUKESH', '9308237188', '1000', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(337, NULL, '2026-27', '337', 'ASHOK KUMAR', 'Individual', '16-12-1994', 'DKDPK0532F', 'Raman@6787', 'dkdpk0532f16121994', 'Verified', '26-Jul-26', 'karunesh', '9308237188', '1000', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(338, NULL, '2026-27', '338', 'ASIF KARIM', 'Individual', '', 'FTLPK8667N', 'Asif@FTLPK8667', 'ftlpk8667n', 'Verified', '26-Jul-26', 'karunesh', '7986674398', '1200', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(339, NULL, '2026-27', '339', 'MANAUWER KARIM', 'Individual', '25-12-1996', 'GJSPK9460B', 'Mnr@GJSPK9460', 'gjspk9460b25121996', 'Verified', '26-Jul-26', 'karunesh', '7986674398', '1100', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(340, NULL, '2026-27', '340', 'HASINA KHATOON', 'Individual', '02-03-1971', 'AFSPK7147P', 'Hasina@1569', 'afspk7147p02031971', 'Verified', '30-Jul-26', 'karunesh', '7986674398', '1200', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(341, NULL, '2026-27', '341', 'MADHWENDRA NARAYAN', 'Individual', '31-12-1973', 'AOEPN6072K', 'Narayan@2026', 'aoepn6072k31121973', 'Verified', '28-Jul-26', 'karunesh', '9122716485', '1000', 'Saurausbh Suman', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(342, NULL, '2026-27', '342', 'Shashi', 'Individual', '19-09-2000', 'JEGPK9399R', 'Shashi@2026', 'jegpk9399r19092000', 'Verified', '28-Jul-26', 'karunesh', '7488546744', '1500', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(343, NULL, '2026-27', '343', 'MANO DEVI', 'Individual', '01-01-1974', 'BQZPD4605C', 'Kumar@2026', 'bqzpd4605c01011974', 'Verified', '27-Jul-26', 'karunesh', '', '3500', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(344, NULL, '2026-27', '344', 'SHANTI KUMARI', 'Individual', '25-05-1996', 'GMQPK4981N', 'Shanti@123', 'gmqpk4981n25051996', 'Verified', '27-Jul-26', 'karunesh', '9546362009', '1000', 'IGIM LAMBA', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(345, NULL, '2026-27', '345', 'PRIYA RANJAN', 'Individual', '', 'BFBPR6415M', 'Ranjan^1560', 'bfbpr6415m', 'Verified', '29-Jul-26', 'karunesh', '', '2000', 'Dr Rahul', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(346, NULL, '2026-27', '346', 'RITU SINGH', 'Individual', '24-02-1987', 'EXIPS4706Q', 'Ritu&7890', 'exips4706q24021987', 'Verified', '29-Jul-26', 'karunesh', '9798585449', '1000', 'Dr Rahul', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(347, NULL, '2026-27', '347', 'Raushan Kumar', 'Individual', '', 'DAQPK5854M', 'Raushan@2026', 'daqpk5854m', 'Verified', '29-Jul-26', 'karunesh', '9123476492', '', 'Gaya', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(348, NULL, '2026-27', '348', 'ABHISHEK KUMAR', 'Individual', '03-10-1996', 'EZZPK9839M', 'Abhi#2026', 'ezzpk9839m03101996', 'Verified', '31-Jul-26', 'karunesh', '7903279665', '', 'ADPS', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(349, NULL, '2026-27', '349', 'DEVENDRA SHARMA', 'Individual', '01-01-1973', 'OPHPS6452C', 'Admin&123', 'ophps6452c01011973', 'Verified', '31-Jul-26', 'karunesh', '7070576750', '', 'gaya raushan', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(350, NULL, '2026-27', '350', 'VIR VIKRAM KUMAR', 'Individual', '10-08-1977', 'AKEPK2498J', 'Kumar@&89089', 'akepk2498j10081977', 'Verified', '29-Jul-26', 'karunesh', '9031063477', '2500', 'IOCL', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(351, NULL, '2026-27', '351', 'MALA KUMAR', 'Individual', '02-01-1982', 'AXCPD5743L', 'Kumarmala@6798', 'axcpd5743l02011982', 'Verified', '29-Jul-26', 'karunesh', '', '1000', 'IOCL', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(352, NULL, '2026-27', '352', 'SHARDA CHANDRA KATYAYAN', 'Individual', '', 'CVIPK3326C', 'Cvipk3326@c', 'cvipk3326c', 'Verified', '30-Jul-26', 'SUKESH', '8102427913', '500', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(353, NULL, '2026-27', '353', 'RAKESH KUMAR DIKSHIT', 'Individual', '17-06-1998', 'DALPD6573F', 'Rakesh@2026', 'dalpd6573f17061998', 'Verified', '31-Jul-26', 'karunesh', '', '', 'VIKASH TRIPATHI', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(354, NULL, '2026-27', '354', 'KUMAR RAHUL', 'Individual', '11-02-1987', 'AKKPR9302C', 'Shiva@6410', 'akkpr9302c11021987', 'Verified', '31-Jul-26', 'karunesh', '8010462290', '1000', 'Luv Singh', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(355, NULL, '2026-27', '355', 'NANDAN KUMAR', 'Individual', '15-04-1997', 'FAFPK0370F', 'Nandan@0375', 'fafpk0370f15041997', 'Verified', '20-Aug-26', 'karunesh', '8298540524', '3000', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(356, NULL, '2026-27', '356', 'SUSHIL SINGH', 'individual', '15-01-1974', 'CPBPS0018A', 'Singh@18a', 'cpbps0018a15011974', 'Verified', '27-Aug-26', 'karunesh', '9334268649', '750', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(357, NULL, '2026-27', '357', 'NEHA KUMARI', 'Individual', '14-10-1997', 'FSXPK5477B', 'Neha@1997', 'fsxpk5477b14101997', 'verified', '30-Aug-26', 'sukesh', '9102737758', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(358, NULL, '2026-27', '358', 'RACHITA KUMARI', 'Individual', '', 'QGMPK5040J', '', 'qgmpk5040j', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(359, NULL, '2026-27', '359', 'BHRAMITA ROY', 'Individual', '07-01-1988', 'BITPR6138Q', 'Kumari@1234', 'bitpr6138q07011988', 'verified', '8-Sep-26', 'karunesh', '7903774808', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(360, NULL, '2026-27', '360', 'KUMARI KAUSHKI', 'Individual', '10-06-2004', 'PDEPK9097P', 'Kaushki@123', 'pdepk9097p10062004', 'verified', '21-Sep-26', 'karunesh', '7004358829', '3500', 'gaming', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(361, NULL, '2026-27', '361', 'SURAJ KUMAR', 'Individual', '', 'EJTPK1375L', 'Suraj@2026', '', '', '', '', '9905435983', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(362, NULL, '2026-27', '362', 'MAMTA KUMARI', 'Individual', '', 'OPJPK5351E', 'Mamta@2026', '', '', '', '', '9572606390', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(363, NULL, '2026-27', '363', 'AJIT KUMAR YADAV', 'Individual', '', 'APOPK2142Q', 'Raj@2026', '', '', '', '', '9110940857', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:12:47'),
(364, NULL, '2026-27', '364', '', '', '', 'AHAPK7851Q', 'Income@2026', '', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:19:38'),
(365, NULL, '2026-27', '365', '', '', '', 'FBNPK8055A', 'Ranjeet@890', '', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:12:47', '2026-12-11 11:19:55'),
(369, NULL, '2026-27', '366', 'pulkit krishna', 'individual', '01-07-2026', 'AHAPK7851Q', '12344', 'Added', 'Verifier', '01-08-2026', 'Karunesh', '07209749002', '1200', '', 'Karunesh Kumar', '2026-12-11 11:28:54', '2026-12-11 12:01:31'),
(370, NULL, '2025-26', '1', 'SUNNY KUMAR', 'Individual', '19-04-1994', 'DFOPK1612E', 'Sunny@12345', 'dfopk1612e19041994', 'Verified', '9/17/2025', '', '789561621', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(371, NULL, '2025-26', '2', 'MANI BHUSHAN KUMAR', 'Individual', '15-01-1986', 'BFNPK3919R', 'BHUSHAN@2017', 'bfnpk3919r15011986', '', '', '', '8083815054', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(372, NULL, '2025-26', '3', 'SARITA', 'Individual', '9/6/1983', 'CSUPD4925M', 'SARITA@2017', 'csupd4925m06091983', 'Verified', '29-08-2025', 'Karunesh', '8797462336', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(373, NULL, '2025-26', '4', 'SHIVENDRA KUMAR', 'Individual', '1/6/1974', 'BFYPK5566H', 'SHIVENDRA@2017', 'bfypk5566h06011974', 'Verified', '14-09-2025', 'SHYAM', '8002099260', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(374, NULL, '2025-26', '5', 'HIMANSHU BISHT', 'Individual', '15-05-1995', 'CENPB7673F', 'HIMANSHU@2017', 'cenpb7673f15051995', 'Verified', '17-Sep-2025', 'Karunesh', '7979094272', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(375, NULL, '2025-26', '6', 'R- MONI', 'Individual', '13-12-1983', 'AUZPM6358A', 'MONI@2017', 'auzpm6358a13121983', 'Verified', '17-Sep-2025', 'Karunesh', '7209087143', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(376, NULL, '2025-26', '7', 'MANOJ KUMAR', 'Individual', '20-01-1983', 'AYSPK7082Q', 'MANOJ@123', 'ayspk7082q20011983', 'Verified', '15-10-2025', 'luccky', '9234645618', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(377, NULL, '2025-26', '8', 'SHARDA DEVI', 'Individual', '1/25/1976', 'AHVPD6053G', 'ravi@1234', 'ahvpd6053g25011976', 'Verified', '13-09-2025', 'Manish', '9334203922', '', 'vidya ji', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(378, NULL, '2025-26', '9', 'ABHISHEK KUMAR', 'Individual', '14-03-1993', 'DBOPK7885M', 'Abhi@123', 'dbopk7885m14031993', 'Verified', '10/4/2025', '', '9155433776', '500', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(379, NULL, '2025-26', '10', 'KARUNESH KUMAR', 'Individual', '1/1/1993', 'DJZPK5889N', '', 'djzpk5889n03021993', 'verified', '16-Sep-2025', 'Karunesh', '9097047484', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(380, NULL, '2025-26', '11', 'RAJ KUMAR TIWARI', 'Individual', '7/7/1989', 'AKNPT6419R', 'Kumarraj@123', 'aknpt6419r07071989', '', '', '', '9031000514', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(381, NULL, '2025-26', '12', 'ANUPI KUMARI', 'Individual', '3/2/1983', 'BAPPK0686L', 'ANUPI@2017', 'bappk0686l02031983', 'Verified', '7-Aug-2025', 'Manish', '9122526226', '750', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(382, NULL, '2025-26', '13', 'AJAY KUMAR', 'Individual', '11/9/1964', 'CBTPK7915A', 'AJAY@2017', 'cbtpk7915a09111964', 'Verified', '', 'Karunesh', '9334135858', '', 'patliputra auto', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(383, NULL, '2025-26', '14', 'VISHVANATH TIVARI', 'Individual', '20-05-1955', 'BFLPT8047R', 'Neptune@2017', 'bflpt8047r20051955', 'Verified', '29-08-2025', '', '9835671007', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(384, NULL, '2025-26', '15', 'RAVI SHANKAR KUMAR', 'Individual', '6/5/1970', 'AJVPK3460E', 'Ravi@1234$', 'ajvpk3460e05061970', 'Verified', '30-08-2025', 'Karunesh', '9334203922', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(385, NULL, '2025-26', '16', 'UMESH KUMAR JHA', 'Individual', '6/1/1964', 'AKAPJ4629E', 'UMESH@2017', 'akapj4629e01061964', 'Verified', '06-08-2025', 'Karunesh', '7739469023', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(386, NULL, '2025-26', '17', 'MANOJ KUMAR TIWARI', 'Individual', '3/4/1985', 'ANZPT6450D', 'Neptune@2017', 'anzpt6450d04031985', '', '', '', '8298508424', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(387, NULL, '2025-26', '18', 'PRAMOD KUMAR TIWARI', 'Individual', '15-02-1985', 'AFYPT2643D', 'Neptune@2643', 'afypt2643d15021985', 'Verified', '17-Sep-2025', 'Filed By', '9835671007', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(388, NULL, '2025-26', '19', 'RAM RAJ DIWAKAR', 'Individual', '26-04-1971', 'AKSPD3506A', 'diwakar@2017', 'akspd3506a26041971', 'Verified', '7-Aug-2025', 'Karunesh', '9122526226', '750', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(389, NULL, '2025-26', '20', 'SANTOSH KUMAR', 'Individual', '16-01-1987', 'ENZPK1433B', 'MUK', 'enzpk1433b16011987', 'Verified', '6-Aug-2025', 'Karunesh', '9308263035', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(390, NULL, '2025-26', '21', 'RAJEEV KUMAR', 'Individual', '8/11/1986', 'CRVPK7971A', 'rajiv@2017', 'crvpk7971a11081986', 'Verified', '22-Jul-2025', 'Karunesh', '7307953888', '1000', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(391, NULL, '2025-26', '22', 'VIKESH NARAYAN THAKUR', 'MEGHA', '1/10/1991', 'AMCPT4494M', 'Neptune#2025', 'amcpt4494m10011991', 'Verified', '17-Sep-2025', '', '8898502331', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(392, NULL, '2025-26', '23', 'HARENDRA PRASAD SINHA', 'Individual', '20-10-1962', 'AXWPS3935M', 'HARENDRA@2017', 'axwps3935m20101962', 'Verified', '6-Jun-2025', 'Karunesh', '9386869325', '1000', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(393, NULL, '2025-26', '24', 'BINDAN KUMAR', 'Individual', '9/7/1992', 'DVXPK2927K', 'NEPTUNE@2017', 'dvxpk2927k07091992', '', '', '', '9576383380', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(394, NULL, '2025-26', '25', 'SUKESH KUMAR', 'Individual', '20-07-1984', 'BAOPK3569B', 'KCW@2017', 'baopk3569b20071984', 'Verified', '18-Sep-2025', 'karunesh', '9934674010', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(395, NULL, '2024-25', '26', 'CHHOTELAL SAHNI', 'Individual', '2/5/1983', 'FPAPS1731E', 'Neptune@2018', 'fpaps1731e05021983', 'Verified', '4-Jul-2025', 'Lucky', '9708241320', '1000', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(396, NULL, '2025-26', '27', 'BABLU KUMAR', 'Individual', '16-04-1987', 'BYTPK3284J', 'Neptune@2017', 'bytpk3284j16041987', 'Verified', '17-Sep-2025', 'Karunesh', '9199341312', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(397, NULL, '2025-26', '28', 'BHARAT BHUSAN KUMAR YADAV', 'Individual', '17-01-1974', 'ADIPY6903D', 'CMAKP@2018', 'adipy6903d17011974', '', '', '', '9589889388', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(398, NULL, '2025-26', '29', 'DILIP KUMAR', 'Individual', '15-02-1990', 'FPAPS1731E', 'CMAKP@2018', '', 'VERIFIED', '', 'Karunesh', '9123183692', '700', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(399, NULL, '2025-26', '30', 'UDAY KUMAR', 'Individual', '11/2/1990', 'CPCPK9997P', 'Neptune@2023', 'cpcpk9997p02111990', '', '', '', '7654455290', '', 'mama', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(400, NULL, '2025-26', '31', 'REENA KUMARI', 'Individual', '23-02-1992', 'ERIPK8324N', 'REENA@2018', 'eripk8324n23021992', 'VERIFIED', '28-Aug-2025', 'Karunesh', '9631020583', '1000', 'IGIMS', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(401, NULL, '2025-26', '32', 'RUHI KUMARI', 'Individual', '24-06-1994', 'HHSPK5128P', 'Neptune@2018', 'hhspk5128p24061994', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(402, NULL, '2025-26', '33', 'KESHAV KUMAR NIRWAN', 'Individual', '6/4/1990', 'BILPN1360C', 'Keshav@2018', 'bilpn1360c04061990', 'Verified', '', 'Karunesh', '9784256754', '700', 'IGIMS', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(403, NULL, '2025-26', '34', 'AKHILESH KUMAR', 'Individual', '1/5/1996', 'GFWPK7823C', 'CMAKP@2018', 'gfwpk7823c05011996', 'Verified', '16-Sep-2025', 'MANISH', '9852719386', '', 'bro', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(404, NULL, '2025-26', '35', 'MANTU KUMAR', 'Individual', '4/3/1987', 'CROPK3476M', 'Mantu@1987', 'CROPK3476M03041987', '', '', '', '9608447839', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(405, NULL, '2025-26', '36', 'DIGVIJAY KUMAR CHAUDHARY', 'Individual', '3/1/1980', 'AGYPC4309E', 'Diggi@2018', 'agypc4309e01031980', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(406, NULL, '2025-26', '37', 'KUMARI DIVYA', 'Individual', '6/5/1978', 'CLOPD9038A', 'CMAKP@2018', 'clopd9038a05061978', '', '', '', '9431074324', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(407, NULL, '2025-26', '38', 'AJIT KUMAR', 'Individual', '11/6/1974', 'AODPK4943F', 'CMAKP@2018', 'aodpk4943f06111974', '', '', '', '9431074324', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(408, NULL, '2025-26', '39', 'RAJEEV RANJAN KUMAR', 'Individual', '1/5/1985', 'CRVPK7924F', 'rAJIV@051985', 'crvpk7924f05011985', '', '', '', '7696590222', '', 'SBI', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(409, NULL, '2025-26', '40', 'DHARMENDRA NATH DWIVEDI', 'Individual', '11/10/1968', 'CPDPD4944J', 'Dwivedi@2018', 'cpdpd4944j10111968', '', '', '', '9835183625', '', 'xray', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(410, NULL, '2025-26', '41', 'SABITA KUMARI', 'Individual', '15-06-1977', 'ERZPK0047M', 'Dwivedi@2018', 'erzpk0047m15061977', '', '', '', '9835183625', '', 'DHARMENDRA NATH DWIVEDI', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(411, NULL, '2025-26', '42', 'ANAND PRAKASH', 'Individual', '11/11/1985', 'AYHPP9861F', 'Kumar@123', 'ayhpp9861f11111985', 'Verified', '17-Sep-2025', 'lucki', '9386280956', '1000', 'PAYMENT DUES FOR 2YRS', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(412, NULL, '2025-26', '43', 'PRABHAT KUMAR', 'Individual', '21-09-1984', 'AZRPK8957A', 'Prabhat@123', 'azrpk8957a21091984', 'Verified', '17-Sep-2025', 'Karunesh', '9955588863', '', 'KAP SWIFT', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(413, NULL, '2025-26', '44', 'AMIT KUMAR PANDEY', 'Individual', '17-02-1983', 'AVNPP3507F', 'Amit#1983', 'avnpp3507f17021980', 'Verified', '21-Sep-2025', 'Karunesh', '9308702722', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(414, NULL, '2025-26', '45', 'RAJNISH RANJAN TIWARI', 'Individual', '2/6/1988', 'AOIPT6390N', 'cspnavihi@1988', 'aoipt6390n06021988', 'Verified', '21-Sep-2025', '', '9304795856', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(415, NULL, '2025-26', '46', 'HARBANSH NARAYAN PANDEY', 'Individual', '31-07-1948', 'ADNPP2282P', 'Neptune@1993', 'adnpp2282p31071948', 'VERIFIED', '28-07-2025', 'KARUNESH', '7739739587', '750', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(416, NULL, '2025-26', '47', 'ARJUN CHOUDHARY', 'Individual', '1/1/1960', 'AMXPC8704E', 'Jmsm@2019', 'amxpc8704e01011960', 'Verified', '25-Aug-2025', 'karunesh', '6204001895', '700', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(417, NULL, '2025-26', '48', 'ANIL KUMAR', 'Individual', '14-01-1985', 'APFPK4196M', 'Anil@1993', 'apfpk4196m14011985', 'Verified', '25-Aug-2025', 'karunesh', '9546163971', '1000', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(418, NULL, '2025-26', '49', 'KASHISH BHARATI', 'Individual', '2/2/1995', 'CRXPB9914N', 'Rajkashish@95', 'crxpb9914n02021995', 'Verified', '24-Jun-2025', 'karunesh', '7903953810', '1000', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(419, NULL, '2025-26', '50', 'DEEPAK KUMAR MAHTO', 'Individual', '2/4/1971', 'BAKPM1248K', 'Neptune@2021', 'bakpm1248k04021971', 'Verified', '4-Jul-2025', 'karunesh', '9931202078', '1000', 'IGIMS', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(420, NULL, '2025-26', '51', 'PRANNAY RAJ', 'Individual', '5/10/1980', 'APVPR9138Q', 'Patna@123', 'apvpr9138q05101980', '', '', '', '8207697232', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(421, NULL, '2025-26', '52', 'SUMAN KUMAR SUMAN', 'Individual', '8/11/1980', 'BDJPS2129F', 'Raman@123', 'bdjps2129f08111980', 'Verified', '17-Sep-2025', 'Karunesh', '9473087546', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(422, NULL, '2025-26', '53', 'RAM BILASH CHOUDHARY', 'Individual', '28-12-1957', 'AFIPC4123K', 'Chappo@01', 'afipc4123k28121957', 'Verified', '23-Sep-2025', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(423, NULL, '2025-26', '54', 'RAJEEV ANAND', 'Individual', '12/1/1985', 'AMAPA9752B', 'Anand@2020', 'amapa9752b12011985', 'VERIFIED', '', '', '8809333390', '', 'NEED TO PAY TAX RS 1310', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(424, NULL, '2025-26', '55', 'RAVI ANAND', 'Individual', '25-02-1986', 'AOWPA9241F', 'Ravi@1989', 'aowpa9241f25021986', 'Verified', '', 'rahul', '', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(425, NULL, '2025-26', '56', 'GEETA MISHRA', 'Individual', '12/4/1967', '', 'Geeta@1993', '', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(426, NULL, '2025-26', '57', 'TEJ NARAYAN MISHRA', 'Individual', '', '', 'Narayan^1963', '', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(427, NULL, '2025-26', '58', 'ARVIND KUMAR MISHRA', 'Individual', '', '', 'Kumar%^1963', '', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(428, NULL, '2025-26', '59', 'SHUBHRA MISHRA', 'Individual', '4/12/1989', '', 'Sharma@1985', '', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(429, NULL, '2025-26', '60', 'PINKY MISHRA', 'Individual', '11/8/1988', '', 'Kymi@1944', '', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(430, NULL, '2025-26', '61', 'VIKASH KUMAR MISHRA', 'Individual', '12/7/1992', '', 'Kumar@*0650', '', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(431, NULL, '2025-26', '62', 'PREETI MISHRA', 'Individual', '4/7/1984', 'AMLPM0456F', 'Preeti@2023', 'amlpm0456f07041984', 'Verified', '17-Sep-2025', '', '8188888048', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(432, NULL, '2025-26', '63', 'MANTU PRASAD', 'Individual', '1/1/1966', '', 'Neptune@4056', '', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(433, NULL, '2025-26', '64', 'SUNIL KUMAR SINGH', 'Individual', '7/2/1973', 'ATUPS6152N', 'Neptune@6152', 'atups6152n07021973', 'Verified', '17-Sep-2025', '', '9431045261', '', 'swadha', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27');
INSERT INTO `itr_compliance_records` (`id`, `record_code`, `return_ay`, `s_no`, `entity_name`, `entity_type`, `origin_date`, `pan`, `portal_password`, `remark`, `verification_status`, `verification_date`, `filed_by`, `mobile_no`, `amount`, `notes_remarks`, `created_by`, `created_at`, `updated_at`) VALUES
(434, NULL, '2025-26', '65', 'SHRI GANESH ENTERPRISES', 'FIRM', '16-08-2017', '', 'Shree@1641', '', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(435, NULL, '2025-26', '66', 'NAVNEET KUMAR', 'Individual', '15-01-1984', 'BKWPK7996Q', 'Navneet@2019', 'bkwpk7996q15011984', '', '', '', '8252261511', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(436, NULL, '2025-26', '67', 'AJAY KUMAR SINGH', 'Individual', '10/3/1971', 'DYAPS1707P', 'Ajay@2026', 'dyaps1707p10031971', 'NOt', '', '', '', '', 'data prepaired', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(437, NULL, '2025-26', '68', 'AVANISH KUMAR', 'Individual', '6/5/2000', 'IDMPK4771D', 'Manish#2000@', 'idmpk4771d06052000', '', '', '', '7352863694', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(438, NULL, '2025-26', '69', 'RAMDHAN KUMAR KAMAT', 'Individual', '15-07-1981', 'ASAPK1133C', 'Kamat@2019', 'asapk1133c15071981', '', '', '', '7739301047', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(439, NULL, '2025-26', '70', 'RAHUL KUMAR', 'Individual', '15-11-1994', 'BXNPK3426M', 'Rahul#$1994', 'bxnpk3426m15111994', '', '', '', '8553969118', '', 'swastik', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(440, NULL, '2025-26', '71', 'TNN INFRASTRUCTURE PRIVATE LIMITED', 'company', '19-03-2019', 'AAHCT2277L', 'Tnninfra@2020', 'aahct2277l19032019', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(441, NULL, '2025-26', '72', 'PIYUSH KUMAR', 'Individual', '14-02-1989', 'DLHPK5963F', 'Piyush@1989', 'dlhpk5963f14021989', 'Verified', '', '', '6202195055', '', 'DR PIYUSH', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(442, NULL, '2025-26', '73', 'AKHILESH SINGH', 'Individual', '2/11/1973', 'AWQPS4408L', 'Sakshi@17', 'awqps4408l11021973', 'Verified', '7-Aug-2025', 'maish', '7781008110', '', 'AS ELECTRO', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(443, NULL, '2025-26', '74', 'MANAV DIGITAL ENTERPRISES', 'FIRM', '23-09-2019', '', 'Digital@1993', '', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(444, NULL, '2025-26', '75', 'KUMARI PUJA SHARMA', 'Individual', '10/11/1995', 'GTGPS8034H', 'Puja@1995', 'gtgps8034h10111995', 'Verified', '25-Jul-2025', 'Karunesh', '9570164924', '1000', 'IGIMS', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(445, NULL, '2025-26', '76', 'MANAV DIGITAL SECURITY ENT', 'FIRM', '10/11/2018', '', 'Manav@2018', '', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(446, NULL, '2025-26', '77', 'VIJAY PRASAD', 'Individual', '', 'ANNPP7780J', 'Prasad#7780j', 'annpp7780j15101962', '', '', '', '9334973235', '', 'dues', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(447, NULL, '2025-26', '78', 'VIKASH TRIPATHI', 'individual', '7/2/1985', 'AIFPT0702K', 'Tripathi@2023', 'aifpt0702k02071985', 'Verified', '17-Sep-2025', '', '8188888048', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(448, NULL, '2025-26', '79', 'AJAY KUMAR', 'individual', '10/2/1970', '', 'Kumar@1970', '', 'not', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(449, NULL, '2025-26', '80', 'KUMAR ANIKET', 'individual', '20-12-1983', 'AITPA5324J', 'Aniket@2020', 'aitpa5324j20121983', 'Verified', '15-Sep-2025', '', '+91 9334836433', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(450, NULL, '2025-26', '81', 'PYZER MEDIJOURNEY', 'COMPANY', '', 'AAKCP1728M', 'Pyzer@2020', 'aakcp1728m30102018', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(451, NULL, '2025-26', '82', 'SHOBHA PANDEY', 'individual', '', 'ASPPP1419B', 'Shobha@1419', 'asppp1419b07071951', 'verified', '24-Jul-2025', 'karunesh', '7739739587', '750', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(452, NULL, '2025-26', '83', 'SNEHA KUMARI', 'individual', '', 'DWRPK8655R', 'Sneha@2020', 'dwrpk8655r10011995', 'Verified', '17-Sep-2025', 'karunesh', '6202195055', '', 'DR PIYUSH', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(453, NULL, '2025-26', '84', 'RESHMA KUMARI', 'individual', '1/3/1987', 'FVYPK3224E', 'Modi@2030', 'fvypk3224e01031987', 'Verified', '17-Sep-2025', '', '7003241836', '', 'bank update', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(454, NULL, '2025-26', '85', 'PRABHAKAR KUMAR', 'individual', '14-01-1988', 'BMVPK9154P', 'Prav@2020', 'bmvpk9154p14011988', 'Verified', '15-Oct-2025', '', '7003241836', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(455, NULL, '2025-26', '86', 'VANDANA KUMARI', 'individual', '11/7/1982', 'FSTPK1302M', 'Kumari@1982', 'fstpk1302m11071982', 'Verified', '15-Oct-2025', '', '7003241836', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(456, NULL, '2025-26', '87', 'NAVIN KUMAR', 'individual', '28-01-1980', 'CTIPK7140Q', 'Navin@1985', 'ctipk7140q28011980', 'verified', '1-Sep-2025', 'Karunesh', '8210442195', '1200', 'DR KURJI', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(457, NULL, '2025-26', '88', 'RAM DARASH RAI', 'individual', '', 'AFJPR0654R', 'RAM1957@@', 'afjpr0654r06061957', 'Verified', '1-Jul-2025', 'Karunesh Kumar', '', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(458, NULL, '2025-26', '89', 'ABHAY KUMAR', 'individual', '', '', 'Kumar@2020', '', '', '', '', '7321808273', '', '9431002643', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(459, NULL, '2025-26', '90', 'RAJIVA KAMAL', 'individual', '12/10/1970', '', 'Rajiv@1970', '', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(460, NULL, '2025-26', '91', 'SUMAN KUMARI', 'Individual', '1/1/1996', 'JWIPK0912A', 'Kumari@1996', 'jwipk0912a01011996', 'Verified', '17-Sep-2025', '', '', '', 'RAJKUMAR BHAI', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(461, NULL, '2025-26', '92', 'BITTU KUMAR', '', '15-05-1999', 'GXHPK6951G', 'Kumar@1999', 'gxhpk6951g15051999', 'Verified', '17-Sep-2025', '', '9523807928', '', 'RAJKUMAR BHAI', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(462, NULL, '2025-26', '93', 'A S ELECTRONICS APPLIANCES SERVICES', 'FIRM', '15-04-2019', '', 'Aselec@2021#', '', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(463, NULL, '2025-26', '94', 'BASHISHTHA PRASAD', 'INDIVIDUAL', '4/11/1973', 'BUXPP0581K', 'Bashisth@2025', 'buxpp0581k04111973', '', '', '', '9304499206', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(464, NULL, '2025-26', '95', 'PRADYUMAN', 'individual', '16-07-1999', 'GKPPK0161K', 'Pradyuman@891', 'gkppk0161k16071999', 'verfied', '2-Dec-2025', '', '', '', 'TAR', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(465, NULL, '2025-26', '96', 'DEEPAK KUMAR JHA', 'individual', '4/6/1992', 'BEXPJ0296K', 'Deepak@4321', 'bexpj0296k06041992', 'Verified', '17-Sep-2025', '', '7004089090', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(466, NULL, '2025-26', '97', 'Shiva Kant Singh', 'individual', '3/2/1983', 'BLWPS3321J', 'pa04*059', 'blwps3321j03021983', 'Verified', '24-Jun-2025', 'Karunesh Kumar', '9125890407', '1000', 'BANK', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(467, NULL, '2025-26', '98', 'ASHOK KUMAR', 'individual', '16-12-1994', '', 'Kumar@1994', '', '', '', '', '9308237188', '', 'Malik Ji', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(468, NULL, '2025-26', '99', 'NEHA KUMARI', 'individual', '15-10-1994', '', 'Kumari@1994', '', '', '', '', '9097222960', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(469, NULL, '2025-26', '100', 'SHANKAR PRASAD', 'individual', '9/3/1966', 'ANVPP1155H', 'Prasad#2022', 'anvpp1155h09031966', '', '', '', '', '', 'NIkhil ji', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(470, NULL, '2025-26', '101', 'SUSHILA DEVI', 'individual', '1/1/1968', 'AYMPD5335K', 'Devi@2023', 'aympd5335k01011968', '', '', '', '9472002804', '', 'NIkhil ji', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(471, NULL, '2025-26', '102', 'NIKHIL KUMAR', 'individual', '31-03-1997', 'EEXPK2980A', 'Game#2049', 'eexpk2980a31031997', '', '', '', '9523778897', '', 'NIkhil ji', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(472, NULL, '2025-26', '103', 'DHEERAJ KUMAR', 'individual', '21-05-1975', 'AIXPK0921H', 'AIXPK0921h@', 'aixpk0921h21051975', 'Verified', '10-Jul-2025', 'Karunesh', '9472260881', '1000', 'IOCL', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(473, NULL, '2025-26', '104', 'RAMASHANKER PRASAD', 'individual', '15-01-1969', 'BYIPP1855R', 'Prasad@1588r', 'byipp1855r15011969', 'Verified', '18-Jul-2025', 'Karunesh', '8709765898', '1000', 'IOCL', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(474, NULL, '2025-26', '105', 'NAWAL KISHORE SINGH', 'individual', '3/12/1964', 'FCGPS8606R', 'Nawal@8606r', 'fcgps8606r12031964', 'Verified', '11-Aug-2025', '', '', '1000', 'IOCL', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(475, NULL, '2025-26', '106', 'SANJEEV KUMAR', 'individual', '27-07-1970', 'COCPK4545N', 'Sanjeev@4545n', 'cocpk4545n27071970', 'Verified', '27-Aug-2025', 'Karunesh', '9835416334', '', 'IOCL', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(476, NULL, '2025-26', '107', 'SUNIL KUMAR', 'individual', '6/10/1971', 'ADOPK1451G', 'Sunil@1453g', 'adopk1451g10061971', 'Verified', '1-Sep-2025', 'Karunesh', '', '', 'IOCL', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(477, NULL, '2025-26', '108', 'BAIRENDRA KUMAR RANJAN', 'individual', '12/2/1984', 'BEAPR3942D', 'Ranjan@3942d', 'beapr3942d02121984', 'Verified', '16-12-2025', 'Karunesh', '', '', 'IOCL', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(478, NULL, '2025-26', '109', 'SHWETA KUMARI', 'INDIVIDUAL', '8/9/1993', 'EHSPK1117F', 'Shweta@2023', 'ehspk1117f08091993', 'verified', '27-Aug-2025', 'Karunesh', '', '', 'IOCL', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(479, NULL, '2025-26', '110', 'MANOJ KUMAR SAH', 'INDIVIDUAL', '3/5/1974', 'ASFPS8307R', 'Manoj@1989', 'asfps8307r03051974', 'verified', '1-Sep-2025', 'Karunesh', 'ASFPS8307R', '', 'IOCL', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(480, NULL, '2025-26', '111', 'MUKESH KUMAR', 'INDIVIDUAL', '6/5/1985', 'ALTPK1832C', 'Sitaram@945', 'altpk1832c05061985', 'verified', '6-Aug-2025', 'Karunesh', '', '', 'IOCL', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(481, NULL, '2025-26', '112', 'CHANDRA BHUSHAN KUMAR MADHU', 'individual', '15-01-1981', 'CARPM0674B', 'Madhu@0674b', 'carpm0674b15011981', 'verified', '30-Jul-2025', 'Karunesh', '9504763436', '', 'DR RAJABAZAR', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(482, NULL, '2025-26', '113', 'SWATI PRIYA', 'individual', '10/3/1991', 'ELOPP9483D', 'Priya@9483d', 'elopp9483d10031991', 'verified', '9-Sep-2025', 'Karunesh', '9504763436', '', 'DR RAJABAZAR', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(483, NULL, '2025-26', '114', 'YUGAL PRASAD', 'individual', '3/9/1959', 'ASDPP9115A', 'Yugal@9115a', 'asdpp9115a03091959', '', '', '', '9304768572', '', 'High Court', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(484, NULL, '2025-26', '115', 'SUSHIL SINGH', 'individual', '15-01-1974', 'CPBPS0018A', 'Singh@18a', 'cpbps0018a15011974', 'Verified', '11-Sep-2025', 'Karunesh', '9334268649', '1000', 'PATEL NAGAR', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(485, NULL, '2025-26', '116', 'KUMARI HEMA', 'individual', '1/12/1963', 'ARCPH3452Q', 'Password@11', 'arcph3452q01121963', 'Verified', '25-Aug-2025', 'Karunesh', '', '', 'Pani Bhushan', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(486, NULL, '2025-26', '117', 'SHARAD PRAKASH VERMA', 'individual', '', 'ABTPV4427C', 'Abhikishu@2510', 'ABTPV4427C25041973', '', '', '', '9334487125', '', 'BIOVLIN', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(487, NULL, '2025-26', '118', 'AMIT KUMAR', 'individual', '20-08-1993', 'CFOPK3625L', 'Amit@3625L', 'cfopk3625l20081993', 'Verified', '11-Sep-2025', 'Karunesh', '7979095126', '1000', 'shushil ji', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(488, NULL, '2025-26', '119', 'SANJAY KUMAR', 'individual', '1/1/1988', 'IGIMS', 'Sanjay@220938', 'IGIMS', '', '', '', '8804709874', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(489, NULL, '2025-26', '120', 'SWATI NIRALA', 'individual', '28-08-1992', 'AZQPN6392K', 'Nirala@1992', 'azqpn6392k28081992', 'verified', '1-Sep-2025', 'Karunesh', '9931388415', '1200', 'dr Navin', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(490, NULL, '2025-26', '121', 'PAPPU YADAV', 'individual', '10/4/1985', 'ALVPY8925A', 'Pappu@8925A', 'alvpy8925a10041985', 'not', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(491, NULL, '2025-26', '122', 'JAYBIND KUMAR', 'individual', '25-09-1982', 'BZBPK1636F', 'Jay@1636F', 'bzbpk1636f25091982', 'verified', '17-Jul-2025', 'Karunesh', '9199191069', '1000', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(492, NULL, '2025-26', '123', 'ARTI DEVI', 'individual', '5/12/1980', 'CFAPD4311N', 'Golu2002$', 'cfapd4311n05121980', 'Verified', '1-Sep-2025', 'Manish', '7488036228', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(493, NULL, '2025-26', '124', 'KUMARI ANURADHA', 'individual', '28-04-1983', 'BXAPA5256N', 'Kumari@1983', 'bxapa5256n28041983', 'Verified', '13-Oct-2025', 'Karunesh', '', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(494, NULL, '2025-26', '125', 'NEW AKASH SECURITY FORCE PRIVATE LIMITED', '', '', 'AAHCN0171F', 'Akash@2020#', 'aahcn0171f09072020', 'Verified', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(495, NULL, '2025-26', '126', 'RINKU TIVARI', 'individual', '25-05-1988', 'BWJPT1171K', 'Tivari@1988', 'bwjpt1171k25051988', 'VERIFIED', '15-Sep-2025', 'Karunesh', '9835671007', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(496, NULL, '2025-26', '127', '', '', '', '', 'Pritrivi@2025L', '', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(497, NULL, '2025-26', '128', 'BAIKUNTH YADAV', 'individual', '', 'AFFPY6517A', 'AF6789@abc', 'affpy6517a05021978', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(498, NULL, '2025-26', '129', 'RINKI DEVI', 'individual', '1/1/1993', 'GIKPD6790N', 'Rinki@2022', 'gikpd6790n', 'Verified', '17-Sep-2025', '', '8541011734', '', 'Papu yadav', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(499, NULL, '2025-26', '130', 'DHARMENDRA KUMAR RAWANI', 'individual', '14-06-1990', 'CTVPR9078M', 'Rawani@2025', 'ctvpr9078m14061990', 'Verified', '29-Aug-2025', '', '7870131585', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(500, NULL, '2025-26', '131', 'PHANI BHUSAN PRASAD', 'individual', '1/6/1960', 'DWRPP0447L', 'Password@11', 'dwrpp0447l06011960', 'Verified', '25-Aug-2025', 'Karunesh', '8210529996', '400', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(501, NULL, '2025-26', '132', 'NIKITA SHRIVATAVA', 'individual', '29-10-1967', 'BAZPS9070C', 'Nikita@1967', 'bazps9070c29101967', 'Verified', '28-Aug-2025', 'Karunesh', '', '1000', 'HIGH COURT', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(502, NULL, '2025-26', '133', 'RENUKA KUMARI', 'individual', '24-02-1992', 'FVGPK3762M', 'Renuka#2022', 'fvgpk3762m24021992', 'verified', '24-Jun-2025', 'Karunesh', '9334241722', '1000', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(503, NULL, '2025-26', '134', 'BALRAM SHRI KRISHNA', 'individual', '17-10-1990', 'CQWPK4587J', 'Balramsri@2022', 'cqwpk4587j17101990', '', '', '', '9431023849', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(504, NULL, '2025-26', '135', 'SHALINI KUMARI', 'individual', '25-12-1999', 'KOYPK9194B', 'Shalinii@2022', 'koypk9194b25121999', 'verfied', '13-Sep-2025', '', '9334203922', '', 'ravi ji', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(505, NULL, '2025-26', '136', 'HARSH HILARIAN SAH', 'individual', '5/4/1982', 'BLXPS6923B', 'Harsh#2025', 'blxps6923b04051982', 'VERIFIED', '', 'karunesh', '', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(506, NULL, '2025-26', '137', 'RAJA RAM', 'individual', '', 'ATGPR3744P', 'Raja@1986', 'atgpr3744p15051963', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(507, NULL, '2025-26', '138', 'RITA DEVI', 'individual', '5/4/1964', 'ATMPD0119L', 'Rita#@1968', 'atmpd0119l05041964', '', '', '', '9006219464', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(508, NULL, '2025-26', '139', 'RAHUL RANJAN', 'individual', '15-09-1998', 'CJFPR2412H', 'Rahul@2520', 'cjfpr2412h15091998', 'Verified', '7-Oct-2025', 'MANISH', '9709964147', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(509, NULL, '2025-26', '140', 'DHARMENDRA KUMAR', 'individual', '6/12/1992', 'FOXPK4638L', 'kUMAR#1992', 'foxpk4638l12061992', 'Verified', '17-Sep-2025', '', '8789299869', '', 'maa vaisno', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(510, NULL, '2025-26', '141', 'MUKESH KUMAR MADHUKAR', 'individual', '21-01-1984', '', 'Mukesh@2013', '', 'Verified', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(511, NULL, '2025-26', '142', 'NEHA KUMARI', 'individual', '4/5/1997', 'GJCPK7970J', 'Kumari#1997', 'gjcpk7970j05041997', 'Verified', '17-Sep-2025', 'karunesh', '7780066160', '', 'GREATER PARDHAN', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(512, NULL, '2025-26', '143', 'RENU KUMARI', 'individual', '1/2/1973', 'BSEPK3516J', 'Kumari#2024', 'bsepk3516j02011973', 'Verified', '19-Sep-2025', 'karunesh', '9934909004', '', 'GREATER PARDHAN', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(513, NULL, '2025-26', '144', 'ARUN KUMAR', 'individual', '5/2/1974', 'AUGPK9937N', 'kUMAR#1974', 'augpk9937n02051974', 'Verified', '17-Sep-2025', 'karunesh', '9934909004', '', 'GREATER PARDHAN', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(514, NULL, '2025-26', '145', 'MAMTA DEVI', 'individual', '4/8/1981', 'ESFPD5283M', 'Mamtad@#1981', 'esfpd5283m08041981', '', '', '', '9717293747', '', 'hariom ent', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(515, NULL, '2025-26', '146', 'SUJAY', 'individual', '1/1/1999', 'FDEPK8666L', 'Sujayk@#1999', 'fdepk8666l01011999', 'VERIFIED', '', 'MANISH', '', '500', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(516, NULL, '2025-26', '147', 'VINIT KUMAR', 'individual', '21-07-1989', 'BWHPK1902K', 'Vineet@8569!', 'bwhpk1902k21071989', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(517, NULL, '2025-26', '148', 'VIKKY KUMAR', '', '', 'DSBPK3080E', 'Ykkiv@1986!', 'dsbpk3080e09101994', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(518, NULL, '2025-26', '149', 'VISHAL RAJ', 'individual', '15-08-1989', 'AXMPR9614E', 'Vishalraj@1989', 'axmpr9614e15081989', 'Verified', '4-Jul-2025', 'karunesh', '7411814709', '2000', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(519, NULL, '2025-26', '150', 'AYUSHI KASHYAP', 'individual', '21-03-2001', 'HFNPK2379B', 'Kashyap#2021', 'hfnpk2379b21032001', '', '', '', '9934135378', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(520, NULL, '2025-26', '151', 'BABITA DEVI', 'individual', '1/1/1991', 'DQQPD4975L', 'Babita@1991', 'dqqpd4975l23011987', '', '', '', '7631812214', '', 'punpun', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(521, NULL, '2025-26', '152', 'SONI PATEL', 'individual', '5/1/1986', 'BNOPP7731H', 'Soni@2023', 'bnopp7731h05011986', 'Verified', '8-Aug-2025', 'karunesh', '', '500', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(522, NULL, '2025-26', '153', 'AZFAR SULTAN', '', '21-09-1987', 'DUYPS8111K', 'Azfar@2023', 'duyps8111k21091987', '', '', '', '9582549725', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(523, NULL, '2025-26', '154', 'Syed Sultan Ahmad', 'individual', '', 'ABQPA1535R', 'Syed@2023', 'abqpa1535r27021954', '', '', '', '8936057124', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(524, NULL, '2025-26', '155', 'PARVEZ AZAM', 'individual', '', 'AKAPA3568M', 'Samad@1212', 'akapa3568m25011982', 'verified', '', 'Karunesh', '8969759995', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(525, NULL, '2025-26', '156', 'Binod Kumar Sinha', 'individual', '', 'CICPS4115C', 'Ram@2023', 'cicps4115c20091973', 'verfied', '1-Sep-2025', 'Manish', '7488036228', '600', 'Punpun', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(526, NULL, '2025-26', '157', 'ANAND MOHAN', 'individual', '25-01-1986', 'CZTPM4067R', 'Mohan@1556', 'cztpm4067r25011986', '', '', '', '9308245168', '', 'Pankaj Sir', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(527, NULL, '2025-26', '158', 'LEENA kUMARI', 'individual', '', 'AROPK7180L', 'Leena@8012', 'aropk7180l05121970', '', '', '', '8210718819', '', 'Pankaj Sir', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(528, NULL, '2025-26', '159', 'VIKANT KUMAR', 'individual', '6/10/1979', 'AKBPK1398N', 'Tnakiv@1978', 'akbpk1398n10061979', 'Verified', '19-Sep-2025', '', '8676066839', '', 'divisha', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(529, NULL, '2025-26', '160', 'UJJAWAL KUMAR', 'INDIVIDUAL', '', 'APJPG9587Q', 'Ujjawal@2024', 'apjpg9587q10111987', 'VERIFIED', '14-Sep-2025', 'KARUNESH', '', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(530, NULL, '2025-26', '161', 'Vikash Kumar', 'INDIVIDUAL', '1/2/1990', 'CGCPK4386F', 'Visha@0991', 'PK4505D', 'Verified', '6-Oct-2025', 'MANISH', '8252687262', '', 'bank employee', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(531, NULL, '2025-26', '162', 'Rahul Ranjan', 'INDIVIDUAL', '', 'ANAPR1515L', 'Rahul@567', 'anapr1515l12021985', 'verified', '14-Sep-2025', 'Karunesh', '7782982385', '1000', 'Doctor', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(532, NULL, '2025-26', '163', 'ir', 'INDIVIDUAL', '19-07-2003', 'HAPPP1774N', 'Priya@2003', 'happp1774n19072003', '', '', '', '9934909004', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(533, NULL, '2025-26', '164', 'DIPTI KUMARI', 'INDIVIDUAL', '7/2/1995', 'DYPPK3872N', 'Dipti@1995', 'dyppk3872n07021995', 'Verified', '15-Sep-2025', '', '8676066839', '', 'VIKANT JI divisha', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(534, NULL, '2025-26', '165', 'Pankaj Kumar', 'INDIVIDUAL', '2/7/1995', 'DJRPK3685N', 'Pank6789@', 'djrpk3685n15021988', 'Verified', '19-Sep-2025', 'Karunesh', '7352613277', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(535, NULL, '2025-26', '166', 'KISHORI SINGH', 'INDIVIDUAL', '10/6/1943', 'EVBPS1089F', 'Kishori@1943', 'evbps1089f10061943', '', '', '', '', '', 'High Court', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(536, NULL, '2025-26', '167', 'AMIT KUMAR', 'INDIVIDUAL', '30-10-1967', 'ADZPK8427H', 'Amitk@8375', 'adzpk8427h30101967', 'Verified', '15-Oct-2025', '', '', '', 'High Court', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(537, NULL, '2025-26', '168', 'MANJU DEVI', 'INDIVIDUAL', '6/2/1973', 'FBMPD3566C', 'Manju@1973', '', 'Verified', '', '', '', '', 'Shivendra', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(538, NULL, '2025-26', '169', 'SHASHANK KUMAR', 'INDIVIDUAL', '16-04-2001', 'KJUPK0479Q', 'Shashank@2001', 'kjupk0479q16042001', 'Verified', '', '', '', '', 'Shivendra', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(539, NULL, '2025-26', '170', 'RAM NARESH PASWAN', 'INDIVIDUAL', '', 'AFYPP2894Q', 'Ram@9880', 'afypp2894q01011962', '', '', '', '7677061028', '', 'rajib ji father', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(540, NULL, '2025-26', '171', 'NITU SINGH', 'INDIVIDUAL', '19-01-1987', 'GOFPS9516L', 'Nitu@1987', 'gofps9516l19011987', 'verified', '14-Sep-2025', 'Karunesh', '8210596588', '1000', 'Dr Rahul', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(541, NULL, '2025-26', '172', 'CHANDAN KUMAR', 'INDIVIDUAL', '30-04-1998', '', 'Kumar@1998', '', '', '', '', '9576693565', '', 'sujay', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(542, NULL, '2025-26', '173', 'SHIV DUTT PATHAK', 'INDIVIDUAL', '10/3/1995', 'FERPP1460R', 'Dutt@Sunil1', 'ferpp1460r10031995', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(543, NULL, '2025-26', '174', 'MOHD TAUSIF MALICK', 'INDIVIDUAL', '1/3/1982', 'ATSPM2488F', 'Hunk@1999', 'atspm2488f01031982', '', '', '', '9816049783', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(544, NULL, '2025-26', '175', 'ASIF AKHTER', 'INDIVIDUAL', '14-02-1990', 'AOHPA6859A', 'Hunk@2000', 'aohpa6859a14021990', 'verified', '25-Jul-2025', 'Karunesh', '99346 91247', '1000', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(545, NULL, '2025-26', '176', 'NIrakay Pvt Ltd', 'Company', '11/6/2021', '', 'Nirkaya@110620', '', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(546, NULL, '2025-26', '177', 'Nilanshu Kumar', 'INDIVIDUAL', '27-10-1980', 'ATEPK8224B', 'Nil27@1980', 'atepk8224b27101980', 'Verified', '29-Jul-2025', 'Karunesh', '7250387659', '2000', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(547, NULL, '2025-26', '178', 'GURUDEV FOUNDATION', 'TRUST', '23-10-2021', 'AAETG4131A', 'Guru@4131', '', 'Verified', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(548, NULL, '2025-26', '179', 'SIDDHI VINAYAK ENTERPRISES', '', '', 'AETFS2881J', 'Vikesh@2023', '', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(549, NULL, '2025-26', '180', 'Ravi Kumar', '', '', 'DGPPK1442C', 'Rravi4709@123', 'dgppk1442c31081995', '', '', '', '', '', 'vikky friend', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(550, NULL, '2025-26', '181', 'VISHWAJIT KUMAR SHARMA', 'INDIVIDUAL', '', 'EYPPS3896P', 'Patna@1234', 'eypps3896p15011989', 'Verified', '8-Oct-2025', '', '9507561346', '', '3yeras prepared', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(551, NULL, '2025-26', '182', 'Anil Kumar Singh', 'Anil Kumar Singh', '', 'ERLPS5208E', 'Anil@1947', 'erlps5208e21021986', 'Verified', '9-Oct-2025', 'karunesh', '', '', 'dr piyush', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(552, NULL, '2025-26', '183', 'AVINASH KUMAR', 'INDIVIDUAL', '', 'BJXPK9901M', 'Avinash@1975', 'bjxpk9901m01101975', '', '', '', '', '', 'LOVE SINGH', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(553, NULL, '2025-26', '184', 'ABHILASHA VERMA', 'INDIVIDUAL', '20-01-1976', '', 'Verma@123', '', '', '', '', '', '', 'BIOVILIN', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(554, NULL, '2025-26', '185', 'MANISH KUMAR', '', '', 'AOAPK3080Q', 'Manish#83', 'aoapk3080q15021983', '', '', '', '', '', 'SBI-RAJIV', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(555, NULL, '2025-26', '186', 'Arati Kumari', '', '', 'ERVPK9384R', 'Arti@567', 'ervpk9384r19101990', '', '', '', '', '', 'LOVE SINGH', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(556, NULL, '2025-26', '187', 'RAVI RANJAN', 'INDIVIDUAL', '', '', 'Ravi@1992', '', '', '', '', '9510531375', '', 'SBI-RAJIV', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(557, NULL, '2025-26', '188', 'ABHINAV SINHA', '', '', 'BMSPP2198F', '', 'bmspp2198f20011990', '', '', '', '', '', 'HARENDRA JI', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(558, NULL, '2025-26', '189', 'SUDHIR KUMAR', 'INDIVIDUAL', '15-05-1968', 'ANOPK4154A', 'Sudhir@1968', 'anopk4154a15051968', 'VERIFIED', '11-Sep-2025', 'karunesh', '7294140485', '1000', 'ENGINEER', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(559, NULL, '2025-26', '190', 'AKHILESH KUMAR', 'INDIVIDUAL', '15-08-1984', 'ANDPK5713A', 'July@2023', 'andpk5713a15081984', 'VERIFIED', '23-Aug-2025', 'karunesh', '9531950104', '', 'SBI-MANISH', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(560, NULL, '2025-26', '191', 'SATYANANDAN KUMAR', 'INDIVIDUAL', '17-12-1991', 'BMDPK0659R', 'Utsav@1991', 'bmdpk0659r17121991', 'VERIFIED', '23-Aug-2025', 'karunesh', '8968917708', '1000', 'SBI-RAJIV', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(561, NULL, '2025-26', '192', 'RINKI KUMARI', 'INDIVIDUAL', '3/12/1993', 'GAKPK2517L', 'Rinki@1993', 'gakpk2517l12031993', 'Verified', '14-Jun-2025', 'Karunesh', '9110923406', '1000', 'DR NIRANJAN', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(562, NULL, '2025-26', '193', 'Jyoti Kumari Rajak', 'INDIVIDUAL', '1/12/1993', 'DDSPR4278F', 'Jyoti@123', 'ddspr4278f12011993', 'Verified', '22-Jul-2025', 'Karunesh', '7488591853', '1000', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(563, NULL, '2025-26', '194', 'MANGAL CHAND LAMBA', '', '1/21/1990', 'AMTPL5138M', 'Mangal@123', '', 'Verified', '25-Jul-2025', 'Karunesh', '7014842183', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(564, NULL, '2025-26', '195', 'VISHAL KUMAR', 'INDIVIDUAL', '1/1/1993', '', 'Sunday@mon1', '', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(565, NULL, '2025-26', '196', 'NIRANJAN KUMAR', 'INDIVIDUAL', '7/1/1991', 'BVHPK2568N', 'Jay@123amit', 'bvhpk2568n01071991', 'Verified', '19-Sep-2025', 'Karunesh', '8709017819', '', 'DR NIRANJAN', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(566, NULL, '2025-26', '197', 'Dharmendra Kumar Jha', 'INDIVIDUAL', '8/12/1973', 'AIFPJ4742H', 'Jha@89@dk', 'aifpj4724h08121973', 'Verified', '15-Sep-2025', 'Karunesh', '9835408526', '', 'DK JHA SYS', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(567, NULL, '2025-26', '198', 'KAPILDEO PRASAD SINHA', 'INDIVIDUAL', '6/7/1949', 'AHGPS2616F', 'Prasad@2024', 'ahgps2616f06071949', '', '', '', '', '1000', 'SUMAN JI', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(568, NULL, '2025-26', '199', 'Kumari Mridula Sharan', 'INDIVIDUAL', '', 'AIMPS8627H', 'Kumari@2024', 'aimps8627h16081959', 'Verified', '10-Jun-2025', 'Karunesh', '', '1000', 'SUMAN JI', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(569, NULL, '2025-26', '200', '', 'INDIVIDUAL', '', 'AFAPK0324C', 'Narendra@1964', 'afapk0324c01011964', 'Verified', '21-Jul-2026', 'Karunesh', '', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(570, NULL, '2025-26', '201', 'ARUN PRAKASH RAJAK', 'INDIVIDUAL', '1/5/1977', '', 'aprakash@77', '', '', '', '', '', '', 'pankaj sir', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(571, NULL, '2025-26', '202', 'PANKAJ KUMAR', 'INDIVIDUAL', '', '', 'Swati@123', '', '', '', '', '', '', 'VICKY RAVI FRND', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(572, NULL, '2025-26', '203', 'AJEET PRATAP SINGH', 'INDIVIDUAL', '20-09-1987', 'BGIPS2652F', 'Ajeet@1234', 'bgips2652f20091987', 'verified', '28-Aug-2025', 'Karunesh', '7905973137', '', 'AKHILESH SBI FRND', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(573, NULL, '2025-26', '204', 'DEEPAK  KUMAR', 'INDIVIDUAL', '19-02-1990', 'DWSPK2103K', 'r anike', 'dwspk2103k19021990', '', '', '', '', '', 'pankaj sir hc', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(574, NULL, '2025-26', '205', 'Raju Kumar', 'INDIVIDUAL', '1/1/1989', 'CUEPK7542M', 'Swaraj@1989', 'cuepk7542m01011989', '', '', '', '7838260292', '', 'sbi bank', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(575, NULL, '2025-26', '206', 'RAJEEV KUMAR', 'INDIVIDUAL', '6/10/2024', 'CKQPK2844C', 'Sitaram@1999', 'ckqpk2844c10061984', 'Verified', '12-Oct-2025', 'Karunesh', '', '', 'dr navin ke through', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(576, NULL, '2025-26', '207', 'NUSRAT PARWEEN', 'INDIVIDUAL', '1/1/1990', 'BVRPP4334B', 'samad@1215', 'bvrpp4334b01011990', 'VERIFIED', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(577, NULL, '2025-26', '208', 'SARITA KUMARI', 'INDIVIDUAL', '1/1/1974', 'AGQPK8330F', 'Mitthi@15', 'agqpk8330f01011974', '', '', '', '', '', 'Akhauri akhilesh mf', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(578, NULL, '2025-26', '209', 'ANJANI MADHUKAR', 'INDIVIDUAL', '15-02-1988', 'KZGPK0291E', 'Anjani@1988', 'kzgpk0291e15021988', 'verified', '', 'manish', '', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(579, NULL, '2025-26', '210', 'RASHMI SINHA', 'INDIVIDUAL', '27-05-1986', 'CHDPS2867K', 'Aug@2018', 'chdps2867k27051986', 'verified', '18-Sep-2025', 'Karunesh', '9693532979', '', 'SBI GHANDI MAIDAN', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(580, NULL, '2025-26', '211', 'PRADEEP KUMAR CHAUDHARY', 'INDIVIDUAL', '11/12/1999', 'BSVPC0107Q', 'Kumar@2025', 'bsvpc0107q12111999', 'Verified', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(581, NULL, '2025-26', '212', 'SHEO KUMAR', 'INDIVIDUAL', '3/4/1965', 'AGZPK5501H', 'kumar@1965', 'agzpk5501h04031965', 'Verified', '25-Jul-2025', 'Karunesh', '', '1000', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(582, NULL, '2025-26', '213', 'DURGESH KUMAR', 'INDIVIDUAL', '14-12-1987', 'DVDPK0157B', 'Durgesh@1987', 'dvdpk0157b14121987', 'Verified', '31-Jul-2025', 'Karunesh', '', '2000', 'VICKY RAVI FRND', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(583, NULL, '2025-26', '214', 'SUDHIR SAGAR', 'INDIVIDUAL', '8/12/1986', 'DBSPS3906K', 'Sagar@2024', 'dbsps3906k12081986', '', '', '', '8540875507', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(584, NULL, '2025-26', '215', 'AVINASH KUMAR', 'INDIVIDUAL', '2/4/2001', 'JBAPK1322P', 'Avanish@2024', 'jbapk1322p04022001', '', '', '', '9631474818', '', 'DR KAMAT', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(585, NULL, '2025-26', '216', 'POONAM KUMARI', 'INDIVIDUAL', '1/7/1986', 'ESLPK3603J', 'Poonam@2024', 'eslpk3603j01071986', '', '', '', '7870806674', '', 'DR KAMAT', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(586, NULL, '2025-26', '217', 'MIRTUNJAY PANDAY', 'INDIVIDUAL', '30-10-1993', 'CDXPP5604F', 'Panday@2025', 'cdxpp5604f30091993', 'Verified', '31-Jul-2025', 'Manish', '8109560285', '', 'DR NIRANJAN', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(587, NULL, '2025-26', '218', 'RAMBABU RAY', 'INDIVIDUAL', '', 'BABPR8097L', '\"@Babpr8097l', 'babpr8097l09101975', 'Verified', '', 'Manish', '', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(588, NULL, '2025-26', '219', 'ASHUTOSH NANDAN', 'INDIVIDUAL', '1/5/1999', 'BCTPN7132A', 'Nandan@2024', 'bctpn7132a05011999', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(589, NULL, '2025-26', '220', 'SUCHITA KUMARI', 'INDIVIDUAL', '4/15/1974', '', 'Suchi*1974#', '', '', '', '', '7004735001', '', 'RAJIV SBI', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(590, NULL, '2025-26', '221', 'RAUSHAN KUMAR YADAV', 'individual', '1/15/1993', 'CQCPK5767Q', 'Kumar@5767q', 'cqcpk5767q15011993', 'Verified', '', '', '9304794337', '', 'audit shares', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(591, NULL, '2025-26', '222', 'SUMAN SAURABH', 'individual', '31-12-1973', 'ARAPS7708L', 'Suman@770p', 'araps7708l31121973', 'Verified', '19-Sep-2025', 'Karunesh', '7979081825', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(592, NULL, '2025-26', '223', 'POONAM KUMARI', 'individual', '5/3/1975', 'AMCPK0471F', 'Mahadev@2025', 'amcpk0471f05031975', 'VERIFIED', '14-Sep-2025', 'Karunesh', '', '', 'akhilesh ji MF', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(593, NULL, '2025-26', '224', 'SAURAV KUMAR', 'individual', '10/9/1991', 'DEUPK1467Q', 'Kumar@2024', 'deupk1467q10091991', 'Verified', '19-Sep-2025', '', '9733443777', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(594, NULL, '2025-26', '225', 'NEHA KUMARI', 'individual', '22/12/1992', 'JZOPK6380R', 'Kumari@2024', 'jzopk6380r22121992', 'verfied', '13-Oct-2025', '', '9507051593', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(595, NULL, '2025-26', '226', 'RAJEEV RANJAN', 'individual', '25-11-1985', 'BDKPR3346G', 'Rajiv@987', 'bdkpr3346g25111985', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(596, NULL, '2025-26', '227', 'BIJAY PRAKASH SINGH', 'individual', '2/1/1969', 'BDHPS2834R', 'Singh@2030', 'bdhps2834r02011969', 'verified', '27-Aug-2025', 'Karunesh', '', '', 'suman ji madhu physio', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(597, NULL, '2025-26', '228', 'MITHILESH KUMAR', 'individual', '10/5/1996', 'EPUPK1592G', 'Kumar@2024', 'epupk1592g10051996', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(598, NULL, '2025-26', '229', 'LOVELY KUMARI', 'individual', '5/7/1998', 'IVCPK1960C', 'Hunk@2025', 'ivcpk1960c05071998', 'VERIFIED', '2-Dec-2025', '', '8340363175', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(599, NULL, '2025-26', '230', 'PRIYA KUMARI', 'individual', '11/9/1995', 'DXIPK1103C', 'Prity@8765', 'dxipk1103c11091995', '', '', '', '', '', 'i do nail', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(600, NULL, '2025-26', '231', 'DEONARAYAN PRASAD YADAV', 'individual', '3/5/1956', 'AAIPY3880A', 'Takeme@2high', 'aaipy3880a03051956', '', '', '', '', '', 'DEfective rtrn corrected', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(601, NULL, '2025-26', '232', 'KAMLENDU KUMAR', 'individual', '10/1/1989', 'FVGPK3346P', 'Sonu@12345', 'fvgpk3346p10011989', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(602, NULL, '2025-26', '233', 'SATYA SAI EDUCATIONAL AND CHARITABLE', 'TRUST', '', 'ABDTS0739C', 'San@123*', '', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(603, NULL, '2025-26', '234', 'MANTOSH KUMAR', 'individual', '', 'IRAPK3049C', 'Mantoshk357@', '', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(604, NULL, '2025-26', '235', 'VIRENDRA TIWARI', 'individual', '', 'APTPT6638K', 'Tiwari@viren66', '', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(605, NULL, '2025-26', '236', 'SANJEEV KUMAR', 'individual', '', 'CBGPK2675C', '', '', 'Verified', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(606, NULL, '2025-26', '237', 'AGADHANIMUS PVT LTD', 'Co', '', 'AATCA9513G', 'Sunny@890', '', 'Verified', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(607, NULL, '2025-26', '238', 'UDAY RANA', 'individual', '', 'ANIPR6425K', '', '', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(608, NULL, '2025-26', '239', 'NIDHIR RANJAN', 'individual', '', 'BURPR6864F', 'Ranjan@1982', '', '', '', '', '7979085344', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(609, NULL, '2025-26', '240', 'ANISHA KUMARI', 'individual', '', 'DHZPK7842D', 'DHZPK7842D', 'DHZPK7842D', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(610, NULL, '2025-26', '241', 'VISHAL KUMAR SRIVASTAVA', 'individual', '31-10-1985', 'BLKPS0604N', 'Vishal-@0604', '', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(611, NULL, '2025-26', '242', 'DHIRAJ KUMAR', 'individual', '18-12-1998', 'GGOPK6633M', 'Tajpur@2025', '', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(612, NULL, '2025-26', '243', 'ANIL KUMAR', 'individual', '23-10-1997', 'FNYPK3488N', 'Kumar@2025', '', 'Verified', '12-Jul-2025', 'Karunesh', '', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(613, NULL, '2025-26', '244', 'ABHINAV SINHA', 'individual', '31-10-2001', 'MNHPS5017F', 'Abhinav@2025', 'mnhps5017f31102001', 'Verified', '6-Jun-2025', 'Karunesh', '', '1000', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(614, NULL, '2025-26', '245', 'SUNIL KUMAR', 'individual', '3/16/1975', 'CBUPK0735M', 'Mahadev@2025', 'cbupk0735m16031975', 'Verified', '8-Jun-2025', 'Karunesh', '9709556030', '2000', 'Suman Jee', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(615, NULL, '2025-26', '246', 'GAURAV KUMAR SINHA', 'individual', '12/15/1992', 'DEVPS0118M', 'Kumar@1992', 'devps0118m15121992', 'Verified', '10-Jun-2025', 'Karunesh', '', '1000', 'Mridual sharan', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(616, NULL, '2025-26', '247', 'MALTI DEVI', 'individual', '10/7/1961', 'BSKPD8057R', 'Malti@1691', 'bskpd8057r10071961', 'Verified', '21-Jun-2025', 'Karunesh', '8002232147', '1000', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(617, NULL, '2025-26', '248', 'KUNDAN KUMAR', 'individual', '21-10-1988', 'BPKPK2065M', 'Chandan@123', 'bpkpk2065m21101988', 'Verified', '31-Jul-2025', 'Karunesh', '9798844088', '1000', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(618, NULL, '2025-26', '249', 'JAGANNATH PRASAD', 'Individual', '15-02-1965', 'AHUPP5943J', 'Ahupp5943@12#', 'ahupp5943j15021965', 'Verified', '3-Jul-2025', 'Karunesh', '', '1000', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(619, NULL, '2025-26', '250', 'ARJUN KUMAR', 'Individual', '5/1/1971', 'DZGPK0342R', 'Arjun@123#', 'dzgpk0342r05011971', 'Verified', '7-Jul-2025', 'Karunesh', '7319882639', '1000', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(620, NULL, '2025-26', '251', 'NITU KUMARI', 'Individual', '4/20/1988', 'BEDPK3114H', 'Nitu@123456', 'bedpk3114h20041988', 'Verified', '17-Jul-2025', 'Karunesh', '8123471854', '1000', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(621, NULL, '2025-26', '252', 'MUKESH KUMAR', 'Individual', '', 'BHCPK3710M', 'Sbi@1234', '', 'Verified', '10-Jul-2025', 'Karunesh', '8725045814', '1000', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(622, NULL, '2025-26', '253', 'LAL BABU PANDIT', 'Individual', '7/10/2025', 'AHVPP3742L', 'Pandit@123#', '', 'verfied', '10-Jul-2025', 'karunesh', '', '1000', 'eLECTRICITY', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(623, NULL, '2025-26', '254', 'SANJAY KUMAR MISHRA', 'Individual', '1/1/1972', 'BGNPM0036L', 'Bgnpm0036l@', 'bgnpm0036l01011972', 'verfied', '10-Jul-2025', '', '', '1000', 'eLECTRICITY', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(624, NULL, '2025-26', '255', 'INDRADEO SINGH', 'Individual', '7/11/2025', 'AIBPS0843A', 'Raman@2025', 'aibps0843a06061960', 'verfied', '11-Sep-2025', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(625, NULL, '2025-26', '256', 'RANJEET KUMAR', 'Individual', '5/1/1971', 'CZQPK3474F', 'Ranjit@123#', 'czqpk3474f05011973', 'Verified', '14-Jul-2025', 'karunesh', '', '1000', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(626, NULL, '2025-26', '257', 'RUBY KUMARI', 'Individual', '22/07/2025', 'DDYPK9108P', 'Rubyk#2026', 'ddypk9108p04021985', 'Verified', '24-Jul-2025', 'karunesh', '', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(627, NULL, '2025-26', '258', 'TAKSHAK CONSTRUCTIONSERVICES PVT', 'company', '', 'AAKCT0443P', 'Takshak@2025', 'aakct0443p12042023', 'Verified', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(628, NULL, '2025-26', '259', 'ARUN KUMAR RAI', 'Individual', '1/1/1971', 'ADUPR9117N', 'Adup@123', 'adupr9117n01011971', 'Verified', '30-Jul-2025', 'Karunesh', '9931532420', '', 'iocl', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(629, NULL, '2025-26', '260', 'ANUJA KUMARI', 'Individual', '25/07/2025', 'ESVPK4802B', 'Annu#2026', 'esvpk4802b30121990', 'Verified', '19-Sep-2025', 'Karunesh', '9473087546', '', 'suman ji suman', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(630, NULL, '2025-26', '261', '', 'Individual', '21/01/1990', '17', 'Mangal@123', 'amtpl5138m21011990', 'Verified', '25-Jul-2025', 'Karunesh', '', '800', 'IGIMS', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(631, NULL, '2025-26', '262', 'REENA KUMARI', 'Individual', '2/4/1993', 'GQWPK4718P', 'Rina@7890', 'gqwpk4718p02041993', 'Verified', '29-Jul-2025', 'Karunesh', '', '1000', 'IGIMS', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(632, NULL, '2025-26', '263', 'DEEPSHIKHA KUMARI', 'Individual', '10/2/1993', 'DMGPK1884M', 'Game@2025', 'dmgpk1884m10021993', 'Verified', '29-Jul-2025', 'Manish', '8340408320', '1000', 'IGIMS', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(633, NULL, '2025-26', '264', 'Arvind Kumar', 'Individual', '14/01/1964', 'AJIPK7321H', 'Arvind@1234', 'ajipk7321h14011964', 'Verified', '6-Aug-2025', 'karunesh', '', '1000', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(634, NULL, '2025-26', '265', 'Bina KUmari', 'Individual', '', 'DUBPK0428J', 'Bina@098', 'dubpk0428j12021994', 'Verified', '19-Aug-2025', 'karunesh', '6204355854', '1000', 'igims', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(635, NULL, '2025-26', '266', 'SATISH KUMAR', 'Individual', '', 'AMDPK3256D', 'Khushi@123', 'amdpk3256d16051985', 'Verified', '27-Aug-2025', 'karunesh', '', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(636, NULL, '2025-26', '267', 'PRAVEEN KUMAR SINGH', 'Individual', '22/08/2025', 'HGPPS4665M', 'Praveen#4665', 'hgpps4665m03121998', '', '', '', '7903072900', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(637, NULL, '2025-26', '268', 'SUNIL KUMAR', 'Individual', '23/03/1986', 'FUEPK5873E', 'Sunil@321', 'fuepk5873e23031986', 'Verified', '27-Aug-2025', 'karunesh', '', '2000', 'igims', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(638, NULL, '2025-26', '269', 'AMIT KUMAR', 'Individual', '', 'BGAPK3218D', 'Amitkumar@1', 'bcdpk4858e15061983', 'Verified', '12-Sep-2025', 'karunesh', '', '', 'JIVIKA', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(639, NULL, '2025-26', '270', 'PANKAJ KUMAR', 'Individual', '15-06-1983', 'BCDPK4858E', 'Jeevika@123', 'bgapk3218d22051979', 'Verified', '14-09-2025', '', '', '', 'JIVIKA', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(640, NULL, '2025-26', '271', 'TRILOKINATH', 'Individual', '', 'ABYPT7242A', 'Abypt7242a#', '', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(641, NULL, '2025-26', '272', 'RAMESH KUMAR', 'Individual', '', 'ANIPK0928N', 'Jaihind@0621', 'anipk0928n01031983', '', '', '', '', '', 'SATISH', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(642, NULL, '2025-26', '273', 'CHITRANJAN KUMAR', 'Individual', '', 'AMDPK3255A', 'chitranjan@133', 'amdpk3255a19041984', '', '', '', '', '', 'SATISH', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(643, NULL, '2025-26', '274', 'NAND KISHORE', 'Individual', '', 'ALPPP2764E', 'bOND@133643', 'alppp2764e12091983', '', '', '', '', '', 'SATISH', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(644, NULL, '2025-26', '275', 'CHANDESHWAR PRASAD', 'Individual', '', 'BRSPP4657A', 'Prasad@1986', 'brspp4657a20101986', '', '', '', '9449504205', '', 'SATISH', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(645, NULL, '2025-26', '276', 'AJAGAIBI NATH', 'Individual', '', 'AEDPN6475P', 'Ajagaibi@73', 'aedpn6475p05011973', '', '', '', '', '', 'SATISH', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(646, NULL, '2025-26', '277', 'PUJA KUMARI', 'individual', '', 'DEXPK8815K', 'Puja@123980', 'dexpk8815k25121988', 'Verified', '29-08-2025', 'KARUNESH', '', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(647, NULL, '2025-26', '278', 'ASHISH KUMAR PANCHAL', 'Individual', '06-03-1992', 'CSTPP1761Q', 'Ashis@12309', 'cstpp1761q06031992', 'Verified', '29-08-2025', 'KARUNESH', '9529439618', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(648, NULL, '2025-26', '279', 'SOURABH KUMAR', 'Individual', '25-11-1990', 'DTBPK0362J', 'Abcd@1234', 'dtbpk0362j25111990', 'Verified', '9/2/2025', 'KARUNESH', '7004877004', '', 'SATISH', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27');
INSERT INTO `itr_compliance_records` (`id`, `record_code`, `return_ay`, `s_no`, `entity_name`, `entity_type`, `origin_date`, `pan`, `portal_password`, `remark`, `verification_status`, `verification_date`, `filed_by`, `mobile_no`, `amount`, `notes_remarks`, `created_by`, `created_at`, `updated_at`) VALUES
(649, NULL, '2025-26', '280', 'AMIT KUMAR', 'Individual', '22/05/1979', 'BGAPK3218D', 'Amitkumar@1', 'bgapk3218d22051979', 'Verified', '12/9/2025', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(650, NULL, '2025-26', '281', 'ANUPAMA', 'Individual', '16-10-1986', 'BBJPA0604F', 'Rajiv@1230', 'bbjpa0604f16101986', 'Verified', '', '', '', '', 'DR RAJEEV', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(651, NULL, '2025-26', '282', 'VINAY KUMAR', 'Individual', '08-05-2025', 'AAKPY7712M', 'Sujeet@1234', 'aakpy7712m05081962', 'Verified', '16-09-2025', '', '8804409574', '', 'MADUMALTI', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(652, NULL, '2025-26', '283', 'RUSHAN KUMAR', 'Individual', '01-05-1989', 'DKLPK3463H', 'Raushan@25', 'dklpk3463h05011989', 'VERIFIED', '9/11/2025', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(653, NULL, '2025-26', '284', 'JYOTI KUMAR DINKAR', '', '', 'ATUPD3326P', '@ALNPR8630H', 'atupd3326p16071983', 'VERIFIED', '14-09-2025', 'KARUNESH', '', '2000', 'igims doctor', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(654, NULL, '2025-26', '285', 'RAMESH JHA', 'Individual', '25-04-1993', 'AVDPJ9486H', 'RAMESh@2025', 'avdpj9486h25041993', 'Verified', '13-09-2025', '', '7566201720', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(655, NULL, '2025-26', '286', 'ANKUR SINHA', 'Individual', '', 'BMYPS1202B', 'Ankur@1202', 'bmyps1202b19111982', 'VERIFIED', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(656, NULL, '2025-26', '287', 'HARESHWAR PRASAD SINGH', '', '', 'ALLPS8870L', 'HARESh@2025', 'allps8870l06021942', 'VERIFIED', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(657, NULL, '2025-26', '288', 'YOGENDRA NATH JHA', '', '', 'ACSPJ5483A', 'Ynjha@1953', 'acspj5483a08071953', 'VERIFIED', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(658, NULL, '2025-26', '289', 'ROSHANI RAY', 'Individual', '13-07-2005', 'GCJPA1952A', 'Roshni@1952', 'gcjpa1952a13072005', 'Verified', '19-09-2025', '', '6200040990', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(659, NULL, '2025-26', '290', 'KANTI SINGH', 'Individual', '15-11-1966', 'BPEPS4813M', 'GAMe@2025', 'bpeps4813m15111966', 'verified', '', '', '', '1000', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(660, NULL, '2025-26', '291', 'SUDHIR KUMAR', 'Individual', '01-01-1959', 'ABVPK0660L', 'sudhir@1959', 'abvpk0660l01011959', 'VERIFIED', '13-09-2025', 'KARUNESH', '8809004253', '500', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(661, NULL, '2025-26', '292', 'SWATI KUMARI', 'Individual', '05-12-1993', 'CXUPK7369H', 'Swati@123', 'cxupk7369h05121993', 'VERIFIED', '14-09-2025', 'karunesh', '9801881729', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(662, NULL, '2025-26', '293', 'DRISHTY KUMARI', 'Individual', '01-11-1996', 'DVAPK8612L', 'Drishty@1996', 'dvapk8612l11011996', 'Verified', '23-09-2025', '', '7970895783', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(663, NULL, '2025-26', '294', 'MALTI KUMARI', 'INDIVIDUAL', '15-04-1987', 'CMRPK1855N', 'Modi@890', 'cmrpk1855n15041987', 'Verified', '14-09-2025', 'karunesh', '9472087441', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(664, NULL, '2025-26', '295', 'ROUSHAN BANBARIY', 'INDIVIDUAL', '07-03-1992', 'CQVPB7604N', 'Banbariya@123', 'cqvpb7604n03071992', 'Verified', '15-09-2025', '', '7382523557', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(665, NULL, '2025-26', '296', 'RITESH KUMAR SAH', 'INDIVIDUAL', '21-12-1988', 'CFGPS9762A', 'rks576468@', 'cfgps9762a21121988', 'VERIFIED', '15-09-2025', '', '9699088407', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(666, NULL, '2025-26', '297', 'Aditya Kumar', 'INDIVIDUAL', '01-11-1989', 'BDFPK7957K', 'Game@2029', 'bdfpk7957K11011989', 'Verified', '19-09-2025', 'karunesh', '7717723570', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(667, NULL, '2025-26', '298', 'VIMLESH KUMAR', 'INDIVIDUAL', '04-01-1979', 'AQZPK8860H', 'Sona@7890', 'aqzpk8860h01041979', 'verified', '15-09-2025', 'karunesh', '9835027269', '', 'vimlesh', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(668, NULL, '2025-26', '299', 'SUNITA KUMARI', 'INDIVIDUAL', '08-10-1990', 'GXIPK2277J', 'Radha@123', 'gxipk2277j10081990', 'verified', '15-09-2025', 'karunesh', '8409106393', '', 'vimlesh', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(669, NULL, '2025-26', '300', 'BALKRISHAN', 'INDIVIDUAL', '31-12-1982', 'AONPB5129C', 'Modi@1947', 'aonpb5129c31121982', 'verified', '16-09-2025', 'karunesh', '', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(670, NULL, '2025-26', '301', 'SANJAY PRAKASH VERMA', 'INDIVIDUAL', '20-11-1968', 'ADLPV0120G', 'Bhavya#2002', 'adlpv0120g20111968', 'verified', '16-09-2025', 'karunesh', '9334118556', '2000', 'SARAD VERMA', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(671, NULL, '2025-26', '302', 'MOUSAMI BHARATI', 'INDIVIDUAL', '06-05-1982', 'EIOPB6807G', 'Bharti@2025', 'eiopb6807g05061982', 'Verified', '19-09-2025', '', '6201865738', '', 'DIGVIJAY', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(672, NULL, '2025-26', '303', 'VIOLET MICHAEL', 'INDIVIDUAL', '05-12-1957', 'ATVPM1988K', 'Reshma@2809', 'atvpm1988k05121957', 'Verified', '', 'karunesh', '8285830091', '', 'Samriddhi', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(673, NULL, '2025-26', '304', '', '', '', 'EPGPK2246H', 'Nehanilesh@12', '', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(674, NULL, '2025-26', '305', 'SHARAD  PARKASH VERMA', 'Individual', '25-04-1973', 'ABTPV4427C', 'Hunter#2025', 'abtpv4427c25041973', '', '', '', '9334487125', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(675, NULL, '2025-26', '306', 'RATAN KUMAR', 'Individual', '06-08-1997', 'KMTPK4505D', 'Ratan@1990', 'kmtpk4505d08061997', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(676, NULL, '2025-26', '307', 'KAMLENDU KUMAR', 'Individual', '01-10-1989', 'FVGPK3346P', 'Sonu#3446', 'fvgpk3346p10011989', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(677, NULL, '2025-26', '308', 'MITHILESH KUMAR', 'Individual', '29-05-1999', 'GZJPK3873F', 'Neptune#2025', 'gzjpk3873f29051999', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(678, NULL, '2025-26', '309', '', '', '', 'AMYPK4814C', 'Nandu@123', 'amypk4814c25101978', 'VERIFIED', '1/12/2025', 'KARUNESH', '', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(679, NULL, '2025-26', '310', 'RIYA KUMARI', 'Individual', '', 'FXFPK4930L', 'Kumari@2025', 'fxfpk4930l22021995', '', '', '', '', '', 'dr anil', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(680, NULL, '2025-26', '311', 'Ajay Kumar Sinha', 'Individual', '06-08-1963', 'DYAPS1861N', 'Vinay@2026', 'dyaps1861n06081963', '', '', '', '9304794722', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(681, NULL, '2025-26', '312', 'Rekha Sinha', 'Individual', '01-01-1971', 'LVQPS2298E', 'Rekha@2026', 'lvqps2298e01011971', '', '', '', '9798658900', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27'),
(682, NULL, '2025-26', '', '', '', '', 'DZZPM0322L', 'Manish@1990', '', '', '', '', '', '', '', 'Karunesh Kumar', '2026-12-11 11:52:27', '2026-12-11 11:52:27');

-- --------------------------------------------------------

--
-- Table structure for table `msme_client_records`
--

CREATE TABLE `msme_client_records` (
  `id` int(11) NOT NULL,
  `record_code` varchar(32) DEFAULT NULL,
  `return_ay` varchar(20) NOT NULL DEFAULT '2026-27',
  `sl_no` varchar(32) DEFAULT NULL,
  `client_name` varchar(255) NOT NULL DEFAULT '',
  `trade_name` varchar(255) NOT NULL DEFAULT '',
  `registration_no` varchar(100) NOT NULL DEFAULT '',
  `email_id` varchar(255) NOT NULL DEFAULT '',
  `mobile_no` varchar(50) NOT NULL DEFAULT '',
  `notes_remarks` text DEFAULT NULL,
  `created_by` varchar(255) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `msme_client_records`
--

INSERT INTO `msme_client_records` (`id`, `record_code`, `return_ay`, `sl_no`, `client_name`, `trade_name`, `registration_no`, `email_id`, `mobile_no`, `notes_remarks`, `created_by`, `created_at`, `updated_at`) VALUES
(1, NULL, '2026-27', '1', 'ANJALI KUMARI', 'AROHI ENTERPRISES', 'UDYAM-BR-26-0251896', 'gulshandhiraj.bo@gmail.com', '8292780490', '', 'Karunesh Kumar', '2026-12-13 06:45:51', '2026-12-13 06:45:51'),
(2, NULL, '2026-27', '2', 'NITU KUMARI MISHRA', 'SHIVNIT', 'UDYAM-BR-26-0203761', '', '8210774726', '', 'Karunesh Kumar', '2026-12-13 06:45:51', '2026-12-13 06:45:51'),
(3, NULL, '2026-27', '3', 'MAA SHAKUNTALA TRENDS', 'AVKASH KUMAR', 'UDYAM-BR-26-0259996', 'avkash0012@gmail.com', '8340357545', '', 'Karunesh Kumar', '2026-12-13 06:45:51', '2026-12-13 06:45:51');

-- --------------------------------------------------------

--
-- Table structure for table `quotations`
--

CREATE TABLE `quotations` (
  `id` int(11) NOT NULL,
  `quote_no` varchar(20) NOT NULL,
  `client_id` varchar(50) NOT NULL,
  `service_name` varchar(255) NOT NULL,
  `amount` decimal(10,2) NOT NULL,
  `tax_rate` decimal(5,2) DEFAULT 0.00,
  `total_amount` decimal(15,2) DEFAULT 0.00,
  `validity_date` date NOT NULL,
  `status` enum('Pending','Accepted','Rejected') DEFAULT 'Pending',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `client_state` varchar(100) DEFAULT 'Bihar',
  `tax_type` enum('CGST+SGST','IGST') DEFAULT 'CGST+SGST'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `quotations`
--

INSERT INTO `quotations` (`id`, `quote_no`, `client_id`, `service_name`, `amount`, `tax_rate`, `total_amount`, `validity_date`, `status`, `created_at`, `client_state`, `tax_type`) VALUES
(97, 'QUO/01', '501802', 'Multiple Services', 500.00, 0.00, 590.00, '2026-12-27', 'Accepted', '2026-11-27 12:45:05', 'Bihar', 'CGST+SGST');

-- --------------------------------------------------------

--
-- Table structure for table `quotation_items`
--

CREATE TABLE `quotation_items` (
  `id` int(11) NOT NULL,
  `quotation_id` int(11) NOT NULL,
  `service_name` varchar(255) NOT NULL,
  `amount` decimal(15,2) NOT NULL,
  `tax_rate` decimal(5,2) DEFAULT 0.00,
  `tax_value` decimal(15,2) DEFAULT 0.00
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `quotation_items`
--

INSERT INTO `quotation_items` (`id`, `quotation_id`, `service_name`, `amount`, `tax_rate`, `tax_value`) VALUES
(40, 97, 'gst filling', 500.00, 18.00, 90.00);

-- --------------------------------------------------------

--
-- Table structure for table `receipts`
--

CREATE TABLE `receipts` (
  `id` int(11) NOT NULL,
  `receipt_no` varchar(50) NOT NULL,
  `invoice_no` varchar(50) NOT NULL,
  `client_id` varchar(50) NOT NULL,
  `amount_paid` decimal(10,2) NOT NULL,
  `payment_mode` varchar(50) NOT NULL,
  `method` varchar(50) DEFAULT 'Not Specified',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `payment_date` date DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `receipts`
--

INSERT INTO `receipts` (`id`, `receipt_no`, `invoice_no`, `client_id`, `amount_paid`, `payment_mode`, `method`, `created_at`, `payment_date`) VALUES
(94, 'RCP-2026-001', 'INV-2026-001', '501801', 1180.00, 'Paid', 'UPI', '2026-11-25 18:08:48', '2026-11-27'),
(97, 'RCP-2026-002', 'INV-2026-002', '501802', 8260.00, 'Paid', 'Bank Transfer', '2026-11-25 19:30:01', '2026-11-26'),
(98, 'RCP-2026-003', 'INV-2026-004', '501802', 590.00, 'Paid', 'UPI', '2026-11-28 05:18:34', '2026-11-28'),
(102, 'RCP-2026-004', 'INV-2026-003', '501801', 2360.00, 'Paid', 'UPI', '2026-11-28 05:53:21', '2026-11-28');

-- --------------------------------------------------------

--
-- Table structure for table `salaries`
--

CREATE TABLE `salaries` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `month_year` varchar(20) NOT NULL,
  `amount` decimal(10,2) NOT NULL,
  `status` enum('Pending','Paid') DEFAULT 'Pending',
  `transaction_id` varchar(100) DEFAULT NULL,
  `paid_at` datetime DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `service_categories`
--

CREATE TABLE `service_categories` (
  `id` int(11) NOT NULL,
  `category_name` varchar(255) NOT NULL,
  `color_code` varchar(10) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `service_categories`
--

INSERT INTO `service_categories` (`id`, `category_name`, `color_code`, `created_at`) VALUES
(2, 'GST', '#f43f5e', '2026-03-16 19:07:03'),
(3, 'Audit', '#10b981', '2026-03-17 09:05:15'),
(4, 'TDS', '#3b82f6', '2026-03-19 12:40:47'),
(5, 'ITR', '#7c3aed', '2026-04-28 04:19:03');

-- --------------------------------------------------------

--
-- Table structure for table `service_requests`
--

CREATE TABLE `service_requests` (
  `id` int(11) NOT NULL,
  `client_id` varchar(50) NOT NULL,
  `service_type` varchar(100) NOT NULL,
  `description` text NOT NULL,
  `assigned_to` varchar(255) DEFAULT NULL,
  `status` varchar(50) DEFAULT 'Not Started',
  `document` varchar(255) DEFAULT NULL,
  `assigned_staff` varchar(100) DEFAULT NULL,
  `assigned_date` date DEFAULT NULL,
  `completed_date` date DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `service_requests`
--

INSERT INTO `service_requests` (`id`, `client_id`, `service_type`, `description`, `assigned_to`, `status`, `document`, `assigned_staff`, `assigned_date`, `completed_date`, `created_at`) VALUES
(42, '501801', 'gst filling', 'gst filling document of the company send it\n [Uploaded File: 1795805909_Attendance_Master_Report_2026-11-25.xlsx] [Staff Msg]: sir this is the document i have sended', 'pulkitkrishna2005@gmail.com', 'Completed', NULL, NULL, '2026-11-28', '2026-11-28', '2026-11-27 18:57:40'),
(43, '501802', 'company data', 'give data\n [Uploaded File: 1795842797_Gemini_Generated_Image_s5k2jps5k2jps5k2.png] [Staff Msg]: this is the compnay data', 'pulkitkrishna2005@gmail.com', 'Completed', NULL, NULL, '2026-11-28', '2026-11-28', '2026-11-28 05:12:42'),
(44, '501801', 'TDS Return', 'TDS RETURE FILE\n [Uploaded File: 1795941785_Screenshot_2026-10-05_105955.png] [Staff Msg]: this is the file of tds return', 'pulkitkrishna2005@gmail.com', 'Completed', NULL, NULL, '2026-11-29', '2026-11-29', '2026-11-29 08:42:30'),
(45, '501801', 'TDS Return', 'g\n [Uploaded File: 1795942840_Screenshot_2026-10-20_104718.png] [Staff Msg]: file', 'pulkitkrishna2005@gmail.com', 'Completed', NULL, NULL, '2026-11-29', '2026-11-29', '2026-11-29 09:00:18');

-- --------------------------------------------------------

--
-- Table structure for table `upload_docs`
--

CREATE TABLE `upload_docs` (
  `id` int(11) NOT NULL,
  `client_id` varchar(50) NOT NULL,
  `category` varchar(100) NOT NULL,
  `file_name` varchar(255) NOT NULL,
  `file_path` varchar(255) NOT NULL,
  `uploaded_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `upload_docs`
--

INSERT INTO `upload_docs` (`id`, `client_id`, `category`, `file_name`, `file_path`, `uploaded_at`) VALUES
(4, '501802', 'Aadhaar', 'photograph appoved.png', '501802_1795633845_photograph_appoved.png', '2026-11-25 19:10:45');

-- --------------------------------------------------------

--
-- Table structure for table `users`
--

CREATE TABLE `users` (
  `id` int(11) NOT NULL,
  `name` varchar(100) DEFAULT NULL,
  `identifier` varchar(100) DEFAULT NULL,
  `password` varchar(255) DEFAULT NULL,
  `role` enum('admin','office','client') DEFAULT NULL,
  `reset_requested` tinyint(1) DEFAULT 0,
  `bank_name` varchar(100) DEFAULT NULL,
  `account_holder` varchar(100) DEFAULT NULL,
  `account_number` varchar(50) DEFAULT NULL,
  `ifsc_code` varchar(20) DEFAULT NULL,
  `upi_id` varchar(100) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `users`
--

INSERT INTO `users` (`id`, `name`, `identifier`, `password`, `role`, `reset_requested`, `bank_name`, `account_holder`, `account_number`, `ifsc_code`, `upi_id`) VALUES
(1, 'Karunesh Kumar', 'Karunesh.cma@gmail.com', 'Cma@1993', 'admin', 0, NULL, NULL, NULL, NULL, NULL),
(2, 'Pulkit krishna', 'pulkitkrishna2005@gmail.com', 'pulkit11', 'office', 0, 'axis bank', 'pulkit krishna', '30981234567', 'SBIN0001234', 'pulkitkrishna2005@gmail.com'),
(40, 'Jayant krishna', 'agr.jkrishna@gmail.com', 'jayant7', 'office', 0, 'State Bank of India', 'Jayant krishna', '30981234567', 'SBIN0001234', 'ayush@okaxis'),
(42, 'raju', 'raju@gmail.com', 'raju2005', 'office', 0, 'axis bank', 'raju kumar', '30981234567', 'SBIN0001234', 'raju@okaxis'),
(48, 'mohit sharma', 'mohit@gmail.com', 'mohit2005', 'office', 0, 'State Bank of India', 'mohit Sharma', '000011112222', 'SBIN0001234', 'jistendar@okaxis'),
(66, 'Jayant krishna', '501801', 'pulkit2005', 'client', 0, NULL, NULL, NULL, NULL, NULL),
(67, 'rahul yadav', 'rahulyadav@gmail.com', 'rahul2001', 'office', 0, NULL, NULL, NULL, NULL, NULL),
(68, 'shyam sundaram', 'sundaram@gmail.com', 'sundar 123', 'office', 0, NULL, NULL, NULL, NULL, NULL),
(70, 'raju singhania', 'singh@gmail.com', 'raju1234', 'office', 0, NULL, NULL, NULL, NULL, NULL),
(71, 'RIHAT KUMAR', 'rihat123@gnail.com', 'rihat123', 'office', 0, NULL, NULL, NULL, NULL, NULL),
(72, 'YASHASAWI KRISHNA', '501802', 'yashu2009', 'client', 0, NULL, NULL, NULL, NULL, NULL),
(73, 'jaideep singh', 'jaideep@gmail.com', 'jaideep123', 'office', 0, NULL, NULL, NULL, NULL, NULL),
(74, 'ayush kumar', '501803', 'roshan2005', 'client', 0, NULL, NULL, NULL, NULL, NULL);

-- --------------------------------------------------------

--
-- Table structure for table `work_submissions`
--

CREATE TABLE `work_submissions` (
  `id` int(10) UNSIGNED NOT NULL,
  `source_table` varchar(32) NOT NULL DEFAULT 'client_documents',
  `source_id` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `client_id` varchar(100) NOT NULL DEFAULT '',
  `service_or_doc` varchar(255) NOT NULL DEFAULT '',
  `staff_email` varchar(190) NOT NULL DEFAULT '',
  `submission_type` enum('document','message') NOT NULL DEFAULT 'document',
  `result_file` varchar(255) DEFAULT NULL,
  `staff_message` text DEFAULT NULL,
  `admin_note` text DEFAULT NULL,
  `review_status` enum('Pending Review','Released','Rejected') NOT NULL DEFAULT 'Pending Review',
  `submitted_at` datetime NOT NULL DEFAULT current_timestamp(),
  `reviewed_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `work_submissions`
--

INSERT INTO `work_submissions` (`id`, `source_table`, `source_id`, `client_id`, `service_or_doc`, `staff_email`, `submission_type`, `result_file`, `staff_message`, `admin_note`, `review_status`, `submitted_at`, `reviewed_at`) VALUES
(5, 'client_documents', 49, '501801', 'gst filling', 'pulkitkrishna2005@gmail.com', 'document', '1795805909_Attendance_Master_Report_2026-11-25.xlsx', 'sir this is the document i have sended', NULL, 'Released', '2026-11-28 00:28:29', '2026-11-28 00:37:32'),
(6, 'client_documents', 53, '501802', 'company data', 'pulkitkrishna2005@gmail.com', 'document', '1795842797_Gemini_Generated_Image_s5k2jps5k2jps5k2.png', 'this is the compnay data', NULL, 'Released', '2026-11-28 10:43:17', '2026-11-28 10:44:51'),
(7, 'client_documents', 55, '501801', 'TDS Return', 'pulkitkrishna2005@gmail.com', 'document', '1795941785_Screenshot_2026-10-05_105955.png', 'this is the file of tds return', '[Admin Feedback]: no this is the file of gst filling i ant tds return', 'Rejected', '2026-11-29 14:13:05', '2026-11-29 14:13:48'),
(8, 'client_documents', 55, '501801', 'TDS Return', 'pulkitkrishna2005@gmail.com', 'document', '1795941881_Screenshot_2026-10-14_095455.png', 'file', '[Admin Feedback]: not', 'Rejected', '2026-11-29 14:14:41', '2026-11-29 14:31:18'),
(9, 'client_documents', 57, '501801', 'TDS Return', 'pulkitkrishna2005@gmail.com', 'document', '1795942840_Screenshot_2026-10-20_104718.png', 'file', '[Admin Feedback]: noot this file', 'Rejected', '2026-11-29 14:30:40', '2026-11-29 14:31:12'),
(10, 'client_documents', 57, '501801', 'TDS Return', 'pulkitkrishna2005@gmail.com', 'document', '1795943072_Screenshot_2026-09-21_193019.png', 'this', NULL, 'Released', '2026-11-29 14:34:32', '2026-11-29 14:35:21'),
(11, 'client_documents', 55, '501801', 'TDS Return', 'pulkitkrishna2005@gmail.com', 'document', '1795943081_Screenshot_2026-10-05_105955.png', 'this', NULL, 'Released', '2026-11-29 14:34:41', '2026-11-29 14:35:22');

--
-- Indexes for dumped tables
--

--
-- Indexes for table `admin_profiles`
--
ALTER TABLE `admin_profiles`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uniq_user_identifier` (`user_identifier`);

--
-- Indexes for table `admin_schedules`
--
ALTER TABLE `admin_schedules`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `attendance`
--
ALTER TABLE `attendance`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `one_entry_per_day` (`email`,`log_date`);

--
-- Indexes for table `boards`
--
ALTER TABLE `boards`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `board_name` (`board_name`);

--
-- Indexes for table `career_applications`
--
ALTER TABLE `career_applications`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `client_custom_groups`
--
ALTER TABLE `client_custom_groups`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `client_documents`
--
ALTER TABLE `client_documents`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `client_files`
--
ALTER TABLE `client_files`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_client_subfolder` (`client_id`,`subfolder`);

--
-- Indexes for table `client_profiles`
--
ALTER TABLE `client_profiles`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `client_id` (`client_id`);

--
-- Indexes for table `client_subfolders`
--
ALTER TABLE `client_subfolders`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uniq_client_folder` (`client_id`,`folder_name`),
  ADD KEY `idx_client_id` (`client_id`);

--
-- Indexes for table `contact_leads`
--
ALTER TABLE `contact_leads`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `contact_messages`
--
ALTER TABLE `contact_messages`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `darpan_clients`
--
ALTER TABLE `darpan_clients`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_org_name` (`org_name`),
  ADD KEY `idx_pan` (`pan`),
  ADD KEY `idx_reg_no` (`reg_no`);

--
-- Indexes for table `dsc_register`
--
ALTER TABLE `dsc_register`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `employee_profiles`
--
ALTER TABLE `employee_profiles`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `user_id` (`user_id`);

--
-- Indexes for table `gem_portal_clients`
--
ALTER TABLE `gem_portal_clients`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_gem_id` (`gem_id`),
  ADD KEY `idx_org_name` (`org_name`);

--
-- Indexes for table `gst_client_records`
--
ALTER TABLE `gst_client_records`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_return_ay` (`return_ay`),
  ADD KEY `idx_gstin` (`gstin`),
  ADD KEY `idx_trn_no` (`trn_no`),
  ADD KEY `idx_arn_no` (`arn_no`),
  ADD KEY `idx_sl_no` (`sl_no`);

--
-- Indexes for table `gst_compliance_records`
--
ALTER TABLE `gst_compliance_records`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_month` (`compliance_month`),
  ADD KEY `idx_gstin` (`gstin`),
  ADD KEY `idx_client_code` (`client_code`),
  ADD KEY `idx_record_code` (`record_code`);

--
-- Indexes for table `invoices`
--
ALTER TABLE `invoices`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `invoice_no` (`invoice_no`);

--
-- Indexes for table `invoice_items`
--
ALTER TABLE `invoice_items`
  ADD PRIMARY KEY (`id`),
  ADD KEY `invoice_id` (`invoice_id`);

--
-- Indexes for table `itr_compliance_records`
--
ALTER TABLE `itr_compliance_records`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_return_ay` (`return_ay`),
  ADD KEY `idx_pan` (`pan`),
  ADD KEY `idx_s_no` (`s_no`);

--
-- Indexes for table `msme_client_records`
--
ALTER TABLE `msme_client_records`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_return_ay` (`return_ay`),
  ADD KEY `idx_registration_no` (`registration_no`),
  ADD KEY `idx_sl_no` (`sl_no`),
  ADD KEY `idx_mobile_no` (`mobile_no`);

--
-- Indexes for table `quotations`
--
ALTER TABLE `quotations`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `quotation_items`
--
ALTER TABLE `quotation_items`
  ADD PRIMARY KEY (`id`),
  ADD KEY `quotation_id` (`quotation_id`);

--
-- Indexes for table `receipts`
--
ALTER TABLE `receipts`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `salaries`
--
ALTER TABLE `salaries`
  ADD PRIMARY KEY (`id`),
  ADD KEY `user_id` (`user_id`);

--
-- Indexes for table `service_categories`
--
ALTER TABLE `service_categories`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `category_name` (`category_name`);

--
-- Indexes for table `service_requests`
--
ALTER TABLE `service_requests`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `upload_docs`
--
ALTER TABLE `upload_docs`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `identifier` (`identifier`);

--
-- Indexes for table `work_submissions`
--
ALTER TABLE `work_submissions`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_client_status` (`client_id`,`review_status`),
  ADD KEY `idx_staff_status` (`staff_email`,`review_status`),
  ADD KEY `idx_source` (`source_table`,`source_id`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `admin_profiles`
--
ALTER TABLE `admin_profiles`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT for table `admin_schedules`
--
ALTER TABLE `admin_schedules`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT for table `attendance`
--
ALTER TABLE `attendance`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=27;

--
-- AUTO_INCREMENT for table `boards`
--
ALTER TABLE `boards`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT for table `career_applications`
--
ALTER TABLE `career_applications`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT for table `client_custom_groups`
--
ALTER TABLE `client_custom_groups`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=26;

--
-- AUTO_INCREMENT for table `client_documents`
--
ALTER TABLE `client_documents`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=58;

--
-- AUTO_INCREMENT for table `client_files`
--
ALTER TABLE `client_files`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=43;

--
-- AUTO_INCREMENT for table `client_profiles`
--
ALTER TABLE `client_profiles`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT for table `client_subfolders`
--
ALTER TABLE `client_subfolders`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=10;

--
-- AUTO_INCREMENT for table `contact_leads`
--
ALTER TABLE `contact_leads`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `contact_messages`
--
ALTER TABLE `contact_messages`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT for table `darpan_clients`
--
ALTER TABLE `darpan_clients`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT for table `dsc_register`
--
ALTER TABLE `dsc_register`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- AUTO_INCREMENT for table `employee_profiles`
--
ALTER TABLE `employee_profiles`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT for table `gem_portal_clients`
--
ALTER TABLE `gem_portal_clients`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

--
-- AUTO_INCREMENT for table `gst_client_records`
--
ALTER TABLE `gst_client_records`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=108;

--
-- AUTO_INCREMENT for table `gst_compliance_records`
--
ALTER TABLE `gst_compliance_records`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=260;

--
-- AUTO_INCREMENT for table `invoices`
--
ALTER TABLE `invoices`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=191;

--
-- AUTO_INCREMENT for table `invoice_items`
--
ALTER TABLE `invoice_items`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=136;

--
-- AUTO_INCREMENT for table `itr_compliance_records`
--
ALTER TABLE `itr_compliance_records`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=683;

--
-- AUTO_INCREMENT for table `msme_client_records`
--
ALTER TABLE `msme_client_records`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT for table `quotations`
--
ALTER TABLE `quotations`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=98;

--
-- AUTO_INCREMENT for table `quotation_items`
--
ALTER TABLE `quotation_items`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=41;

--
-- AUTO_INCREMENT for table `receipts`
--
ALTER TABLE `receipts`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=103;

--
-- AUTO_INCREMENT for table `salaries`
--
ALTER TABLE `salaries`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT for table `service_categories`
--
ALTER TABLE `service_categories`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT for table `service_requests`
--
ALTER TABLE `service_requests`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=46;

--
-- AUTO_INCREMENT for table `upload_docs`
--
ALTER TABLE `upload_docs`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT for table `users`
--
ALTER TABLE `users`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=75;

--
-- AUTO_INCREMENT for table `work_submissions`
--
ALTER TABLE `work_submissions`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=12;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `employee_profiles`
--
ALTER TABLE `employee_profiles`
  ADD CONSTRAINT `employee_profiles_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `invoice_items`
--
ALTER TABLE `invoice_items`
  ADD CONSTRAINT `invoice_items_ibfk_1` FOREIGN KEY (`invoice_id`) REFERENCES `invoices` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `quotation_items`
--
ALTER TABLE `quotation_items`
  ADD CONSTRAINT `quotation_items_ibfk_1` FOREIGN KEY (`quotation_id`) REFERENCES `quotations` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `salaries`
--
ALTER TABLE `salaries`
  ADD CONSTRAINT `salaries_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
