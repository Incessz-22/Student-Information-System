-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: May 31, 2026 at 12:22 AM
-- Server version: 10.4.32-MariaDB
-- PHP Version: 8.5.6

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `pupitech_sis`
--

-- --------------------------------------------------------

--
-- Table structure for table `announcements`
--

CREATE TABLE `announcements` (
  `id` int(10) UNSIGNED NOT NULL,
  `author_id` int(10) UNSIGNED NOT NULL,
  `title` varchar(200) NOT NULL,
  `body` text NOT NULL,
  `audience` enum('all','students','faculty','registrar') NOT NULL DEFAULT 'all',
  `target_role` enum('All','Admin','Registrar','Faculty','Student') NOT NULL DEFAULT 'All',
  `is_pinned` tinyint(1) NOT NULL DEFAULT 0,
  `published_at` timestamp NULL DEFAULT NULL COMMENT 'NULL = draft',
  `expires_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `bin_items`
--

CREATE TABLE `bin_items` (
  `id` int(10) UNSIGNED NOT NULL,
  `entity_type` varchar(50) NOT NULL COMMENT 'user | program | subject | section | offering | enrollment | enrollment_period | grading_period | transcript_request | announcement | grade_sheet',
  `entity_id` int(10) UNSIGNED NOT NULL,
  `label` varchar(255) NOT NULL COMMENT 'Human-readable display name/title',
  `meta` text DEFAULT NULL COMMENT 'JSON: extra display info (subtitle, etc.)',
  `deleted_by` int(10) UNSIGNED NOT NULL COMMENT 'FK â†’ users.id of the actor',
  `deleted_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `expires_at` timestamp NOT NULL DEFAULT (current_timestamp() + interval 30 day)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='Recycle bin: soft-deleted records pending 30-day expiry';

-- --------------------------------------------------------

--
-- Table structure for table `class_offerings`
--

CREATE TABLE `class_offerings` (
  `id` int(10) UNSIGNED NOT NULL,
  `subject_id` int(10) UNSIGNED NOT NULL,
  `section_id` int(10) UNSIGNED NOT NULL,
  `faculty_id` int(10) UNSIGNED NOT NULL COMMENT 'users.id where role=faculty',
  `school_year` char(4) NOT NULL,
  `semester` enum('1st','2nd','Summer') NOT NULL,
  `room` varchar(30) DEFAULT NULL,
  `day_time` varchar(80) DEFAULT NULL COMMENT 'e.g. MWF 7:30-9:00 AM',
  `status` enum('active','cancelled') NOT NULL DEFAULT 'active',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `enrollments`
--

CREATE TABLE `enrollments` (
  `id` int(10) UNSIGNED NOT NULL,
  `student_id` int(10) UNSIGNED NOT NULL,
  `offering_id` int(10) UNSIGNED NOT NULL,
  `enrollment_period_id` int(10) UNSIGNED NOT NULL,
  `status` enum('pending','enrolled','waitlisted','dropped','rejected') NOT NULL DEFAULT 'pending',
  `enrolled_by` int(10) UNSIGNED DEFAULT NULL COMMENT 'NULL = self; registrar id if enrolled by registrar',
  `approved_by` int(10) UNSIGNED DEFAULT NULL COMMENT 'registrar user id',
  `approved_at` timestamp NULL DEFAULT NULL,
  `drop_requested_at` timestamp NULL DEFAULT NULL,
  `drop_processed_by` int(10) UNSIGNED DEFAULT NULL,
  `drop_processed_at` timestamp NULL DEFAULT NULL,
  `remarks` text DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `enrollment_periods`
--

CREATE TABLE `enrollment_periods` (
  `id` int(10) UNSIGNED NOT NULL,
  `school_year` char(4) NOT NULL,
  `semester` enum('1st','2nd','Summer') NOT NULL,
  `open_date` datetime NOT NULL,
  `close_date` datetime NOT NULL,
  `drop_deadline` datetime NOT NULL COMMENT 'Last date to request a drop',
  `is_open` tinyint(1) NOT NULL DEFAULT 0,
  `created_by` int(10) UNSIGNED NOT NULL COMMENT 'registrar user id',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `faculty_profiles`
--

CREATE TABLE `faculty_profiles` (
  `user_id` int(10) UNSIGNED NOT NULL,
  `department` varchar(100) DEFAULT NULL,
  `specialization` varchar(150) DEFAULT NULL,
  `employment_type` enum('full-time','part-time','visiting') NOT NULL DEFAULT 'full-time',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `faculty_profiles`
--

INSERT INTO `faculty_profiles` (`user_id`, `department`, `specialization`, `employment_type`, `created_at`, `updated_at`) VALUES
(4, 'Computer Engineering Technology', 'Web Technologies and Programming', 'full-time', '2026-05-23 09:16:24', '2026-05-23 09:16:24');

-- --------------------------------------------------------

--
-- Table structure for table `grades`
--

CREATE TABLE `grades` (
  `id` int(10) UNSIGNED NOT NULL,
  `enrollment_id` int(10) UNSIGNED NOT NULL,
  `grade_value` decimal(4,2) DEFAULT NULL COMMENT '1.00-3.00, 5.00, or NULL for INC/W',
  `grade_code` enum('1.00','1.25','1.50','1.75','2.00','2.25','2.50','2.75','3.00','5.00','INC','W') DEFAULT NULL,
  `remarks` enum('PASSED','FAILED','INCOMPLETE','WITHDRAWN') DEFAULT NULL,
  `status` enum('encoded','submitted','posted') NOT NULL DEFAULT 'encoded',
  `encoded_by` int(10) UNSIGNED NOT NULL COMMENT 'faculty user id',
  `encoded_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `submitted_at` timestamp NULL DEFAULT NULL,
  `posted_by` int(10) UNSIGNED DEFAULT NULL COMMENT 'registrar user id',
  `posted_at` timestamp NULL DEFAULT NULL,
  `faculty_remarks` text DEFAULT NULL,
  `registrar_remarks` text DEFAULT NULL,
  `inc_resolved` tinyint(1) NOT NULL DEFAULT 0,
  `inc_resolved_at` timestamp NULL DEFAULT NULL,
  `inc_resolved_by` int(10) UNSIGNED DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `grading_periods`
--

CREATE TABLE `grading_periods` (
  `id` int(10) UNSIGNED NOT NULL,
  `school_year` char(4) NOT NULL,
  `semester` enum('1st','2nd','Summer') NOT NULL,
  `open_date` datetime NOT NULL,
  `close_date` datetime NOT NULL,
  `is_open` tinyint(1) NOT NULL DEFAULT 0,
  `created_by` int(10) UNSIGNED NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `programs`
--

CREATE TABLE `programs` (
  `id` int(10) UNSIGNED NOT NULL,
  `code` varchar(20) NOT NULL,
  `title` varchar(120) NOT NULL,
  `abbreviation` varchar(20) NOT NULL,
  `duration_years` tinyint(3) UNSIGNED NOT NULL DEFAULT 3,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `programs`
--

INSERT INTO `programs` (`id`, `code`, `title`, `abbreviation`, `duration_years`, `is_active`, `created_at`, `updated_at`) VALUES
(1, 'DCPET', 'Diploma in Computer Engineering Technology', 'DCPET', 3, 1, '2026-05-23 09:16:23', '2026-05-23 09:16:23'),
(2, 'DEET', 'Diploma in Electrical Engineering Technology', 'DEET', 3, 1, '2026-05-23 09:16:23', '2026-05-23 09:16:23'),
(3, 'DMET', 'Diploma in Mechanical Engineering Technology', 'DMET', 3, 1, '2026-05-23 09:16:23', '2026-05-23 09:16:23'),
(4, 'DECET', 'Diploma in Electronics Engineering Technology', 'DECET', 3, 1, '2026-05-23 09:16:23', '2026-05-23 09:16:23'),
(5, 'DCVET', 'Diploma in Civil Engineering Technology', 'DCVET', 3, 1, '2026-05-23 09:16:23', '2026-05-23 09:16:23'),
(6, 'DREMT', 'Diploma in Railway Engineering Management Technology', 'DREMT', 3, 1, '2026-05-23 09:16:23', '2026-05-23 09:16:23'),
(7, 'DOMT', 'Diploma in Office Management Technology', 'DOMT', 3, 1, '2026-05-23 09:16:23', '2026-05-23 09:16:23'),
(8, 'DOMTLM', 'Diploma in Office Management Technology with Specialization in Legal Office Management', 'DOMT-LM', 3, 1, '2026-05-23 09:16:23', '2026-05-23 09:16:23'),
(9, 'DIT', 'Diploma in Information Technology', 'DIT', 3, 1, '2026-05-23 09:16:23', '2026-05-23 09:16:23');

-- --------------------------------------------------------

--
-- Table structure for table `sections`
--

CREATE TABLE `sections` (
  `id` int(10) UNSIGNED NOT NULL,
  `program_id` int(10) UNSIGNED NOT NULL,
  `year_level` tinyint(3) UNSIGNED NOT NULL,
  `block` varchar(5) NOT NULL COMMENT 'e.g. A, B, C',
  `school_year` char(4) NOT NULL COMMENT '4-digit compact e.g. 2526',
  `semester` enum('1st','2nd','Summer') NOT NULL,
  `max_capacity` smallint(5) UNSIGNED NOT NULL DEFAULT 40,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `student_profiles`
--

CREATE TABLE `student_profiles` (
  `user_id` int(10) UNSIGNED NOT NULL,
  `program_id` int(10) UNSIGNED NOT NULL,
  `year_level` tinyint(3) UNSIGNED NOT NULL DEFAULT 1,
  `section_code` varchar(10) DEFAULT NULL COMMENT 'Block label e.g. A, B â€” not a FK, use section_id in offerings',
  `student_type` enum('new','returning','transferee','irregular') NOT NULL DEFAULT 'new',
  `admission_year` char(4) NOT NULL COMMENT '4-digit compact e.g. 2526',
  `has_disciplinary_case` tinyint(1) NOT NULL DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `student_profiles`
--

INSERT INTO `student_profiles` (`user_id`, `program_id`, `year_level`, `section_code`, `student_type`, `admission_year`, `has_disciplinary_case`, `created_at`, `updated_at`) VALUES
(5, 1, 1, '1', 'new', '2526', 0, '2026-05-23 09:16:24', '2026-05-30 11:11:35');

-- --------------------------------------------------------

--
-- Table structure for table `subjects`
--

CREATE TABLE `subjects` (
  `id` int(10) UNSIGNED NOT NULL,
  `program_id` int(10) UNSIGNED NOT NULL,
  `subject_code` varchar(20) NOT NULL,
  `equiv_code` varchar(20) DEFAULT NULL,
  `title` varchar(150) NOT NULL,
  `units` decimal(3,1) NOT NULL,
  `year_level` tinyint(3) UNSIGNED NOT NULL COMMENT '1, 2, 3',
  `semester` enum('1st','2nd','Summer') NOT NULL,
  `is_nstp` tinyint(1) NOT NULL DEFAULT 0 COMMENT 'Exclude from GWA and honors',
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `subjects`
--

INSERT INTO `subjects` (`id`, `program_id`, `subject_code`, `equiv_code`, `title`, `units`, `year_level`, `semester`, `is_nstp`, `is_active`, `created_at`, `updated_at`) VALUES
(1, 1, 'MATH 003', 'MATH 003', 'Basic Calculus', 4.0, 1, '1st', 0, 1, '2026-05-23 09:16:23', '2026-05-23 09:16:23'),
(2, 1, 'CMPE 105', 'CMPE 105', 'Computer Hardware Fundamentals', 2.0, 1, '1st', 0, 1, '2026-05-23 09:16:23', '2026-05-23 09:16:23'),
(3, 1, 'ENSC 013', 'ENSC 013', 'Engineering Drawing', 2.0, 1, '1st', 0, 1, '2026-05-23 09:16:23', '2026-05-23 09:16:23'),
(4, 1, 'PHYS 001', 'PHYS 001', 'General Physics', 4.0, 1, '1st', 0, 1, '2026-05-23 09:16:23', '2026-05-23 09:16:23'),
(5, 1, 'NSTP 001', NULL, 'National Service Training Program 1', 3.0, 1, '1st', 1, 1, '2026-05-23 09:16:23', '2026-05-23 09:16:23'),
(6, 1, 'PATHFIT 1', 'PATHFIT 1', 'Physical Activity Towards Health and Fitness 1', 2.0, 1, '1st', 0, 1, '2026-05-23 09:16:23', '2026-05-23 09:16:23'),
(7, 1, 'CMPE 102', 'CMPE 102', 'Programming Logic and Design', 2.0, 1, '1st', 0, 1, '2026-05-23 09:16:23', '2026-05-23 09:16:23'),
(8, 1, 'CPET 102', 'CPET 102', 'Web Technology and Programming', 3.0, 1, '1st', 0, 1, '2026-05-23 09:16:23', '2026-05-23 09:16:23'),
(9, 1, 'MATH 101', 'MATH 101', 'Calculus 1', 3.0, 1, '2nd', 0, 1, '2026-05-23 09:16:23', '2026-05-23 09:16:23'),
(10, 1, 'CHEM 015', 'CHEM 015', 'Chemistry for Engineers', 4.0, 1, '2nd', 0, 1, '2026-05-23 09:16:23', '2026-05-23 09:16:23'),
(11, 1, 'ENSC 014', 'ENSC 014', 'Computer-Aided Drafting', 1.0, 1, '2nd', 0, 1, '2026-05-23 09:16:23', '2026-05-23 09:16:23'),
(12, 1, 'NSTP 002', NULL, 'National Service Training Program 2', 3.0, 1, '2nd', 1, 1, '2026-05-23 09:16:23', '2026-05-23 09:16:23'),
(13, 1, 'CMPE 103', 'CMPE 103', 'Object Oriented Programming', 2.0, 1, '2nd', 0, 1, '2026-05-23 09:16:23', '2026-05-23 09:16:23'),
(14, 1, 'PATHFIT 2', 'PATHFIT 2', 'Physical Activity Towards Health and Fitness 2', 2.0, 1, '2nd', 0, 1, '2026-05-23 09:16:23', '2026-05-23 09:16:23'),
(15, 1, 'GEED 005', 'GEED 005', 'Purposive Communication / Malayuning Komunikasyon', 3.0, 1, '2nd', 0, 1, '2026-05-23 09:16:23', '2026-05-23 09:16:23'),
(16, 1, 'CPET 101', 'CPET 101', 'Visual Graphic Design', 2.0, 1, '2nd', 0, 1, '2026-05-23 09:16:23', '2026-05-23 09:16:23'),
(17, 1, 'CPET 103', 'CPET 103', 'Web Technology and Programming 2', 3.0, 1, '2nd', 0, 1, '2026-05-23 09:16:23', '2026-05-23 09:16:23'),
(18, 1, 'MATH 103', NULL, 'Calculus 2', 3.0, 1, 'Summer', 0, 1, '2026-05-23 09:16:23', '2026-05-23 09:16:23'),
(19, 1, 'PHYS 013', NULL, 'Physics for Engineers (Calculus-based)', 4.0, 1, 'Summer', 0, 1, '2026-05-23 09:16:23', '2026-05-23 09:16:23'),
(20, 1, 'CPET 201', NULL, '2D Animation', 2.0, 2, '1st', 0, 1, '2026-05-23 09:16:23', '2026-05-23 09:16:23'),
(21, 1, 'CMPE 101', NULL, 'Computer Engineering as a Discipline', 1.0, 2, '1st', 0, 1, '2026-05-23 09:16:23', '2026-05-23 09:16:23'),
(22, 1, 'CMPE-PC1', NULL, 'CPE Professional Course 1', 3.0, 2, '1st', 0, 1, '2026-05-23 09:16:23', '2026-05-23 09:16:23'),
(23, 1, 'CMPE 201', NULL, 'Data Structures and Algorithms', 2.0, 2, '1st', 0, 1, '2026-05-23 09:16:23', '2026-05-23 09:16:23'),
(24, 1, 'CMPE 104', NULL, 'Discrete Mathematics', 3.0, 2, '1st', 0, 1, '2026-05-23 09:16:23', '2026-05-23 09:16:23'),
(25, 1, 'GEED 032', NULL, 'Filipinolohiya at Pambansang Kaunlaran', 3.0, 2, '1st', 0, 1, '2026-05-23 09:16:23', '2026-05-23 09:16:23'),
(26, 1, 'ELEN 012', NULL, 'Fundamentals of Electrical Circuits', 4.0, 2, '1st', 0, 1, '2026-05-23 09:16:23', '2026-05-23 09:16:23'),
(27, 1, 'ECEN 011', NULL, 'Fundamentals of Electronic Circuits', 4.0, 2, '1st', 0, 1, '2026-05-23 09:16:23', '2026-05-23 09:16:23'),
(28, 1, 'PATHFIT 3', NULL, 'Physical Activity Towards Health and Fitness 3', 2.0, 2, '1st', 0, 1, '2026-05-23 09:16:23', '2026-05-23 09:16:23'),
(29, 1, 'CPET 202', NULL, 'Computer Programming (JAVA)', 2.0, 2, '2nd', 0, 1, '2026-05-23 09:16:23', '2026-05-23 09:16:23'),
(30, 1, 'CMPE-PC2', NULL, 'CPE Professional Course 2', 3.0, 2, '2nd', 0, 1, '2026-05-23 09:16:23', '2026-05-23 09:16:23'),
(31, 1, 'CMPE 401', NULL, 'Database Management Systems', 2.0, 2, '2nd', 0, 1, '2026-05-23 09:16:23', '2026-05-23 09:16:23'),
(32, 1, 'STAT 012', NULL, 'Engineering Data Analysis', 3.0, 2, '2nd', 0, 1, '2026-05-23 09:16:23', '2026-05-23 09:16:23'),
(33, 1, 'GEED 008', NULL, 'Ethics / Etika', 3.0, 2, '2nd', 0, 1, '2026-05-23 09:16:23', '2026-05-23 09:16:23'),
(34, 1, 'CMPE 306', NULL, 'Fundamentals of Mixed Signals and Sensors', 3.0, 2, '2nd', 0, 1, '2026-05-23 09:16:23', '2026-05-23 09:16:23'),
(35, 1, 'CMPE 304', NULL, 'Logic Circuits and Design', 4.0, 2, '2nd', 0, 1, '2026-05-23 09:16:23', '2026-05-23 09:16:23'),
(36, 1, 'CMPE 202', NULL, 'Operating Systems', 3.0, 2, '2nd', 0, 1, '2026-05-23 09:16:23', '2026-05-23 09:16:23'),
(37, 1, 'PATHFIT 4', NULL, 'Physical Activity Towards Health and Fitness 4', 2.0, 2, '2nd', 0, 1, '2026-05-23 09:16:23', '2026-05-23 09:16:23'),
(38, 1, 'CPET 203', NULL, 'Practicum 1 (300 hours)', 3.0, 2, 'Summer', 0, 1, '2026-05-23 09:16:23', '2026-05-23 09:16:23'),
(39, 1, 'CMPE 303', NULL, 'Computer Engineering Drafting and Design', 1.0, 3, '1st', 0, 1, '2026-05-23 09:16:23', '2026-05-23 09:16:23'),
(40, 1, 'CMPE 308', NULL, 'CPE Laws and Professional Practice', 2.0, 3, '1st', 0, 1, '2026-05-23 09:16:23', '2026-05-23 09:16:23'),
(41, 1, 'CMPE-PC3', NULL, 'CPE Professional Course 3', 3.0, 3, '1st', 0, 1, '2026-05-23 09:16:23', '2026-05-23 09:16:23'),
(42, 1, 'CPET 301', NULL, 'CpET Project Development 1', 2.0, 3, '1st', 0, 1, '2026-05-23 09:16:23', '2026-05-23 09:16:23'),
(43, 1, 'CMPE 305', NULL, 'Data and Digital Communications', 4.0, 3, '1st', 0, 1, '2026-05-23 09:16:23', '2026-05-23 09:16:23'),
(44, 1, 'CPET 302', NULL, 'Database Management System 2', 2.0, 3, '1st', 0, 1, '2026-05-23 09:16:23', '2026-05-23 09:16:23'),
(45, 1, 'CMPE 311', NULL, 'Microprocessors', 4.0, 3, '1st', 0, 1, '2026-05-23 09:16:23', '2026-05-23 09:16:23'),
(46, 1, 'ENGL 012', NULL, 'Technical Communication', 3.0, 3, '1st', 0, 1, '2026-05-23 09:16:23', '2026-05-23 09:16:23'),
(47, 1, 'CPET 305', NULL, 'CpET Project Development 2', 2.0, 3, '2nd', 0, 1, '2026-05-23 09:16:23', '2026-05-23 09:16:23'),
(48, 1, 'CPET 303', NULL, 'Practicum 2 (300 hours)', 3.0, 3, '2nd', 0, 1, '2026-05-23 09:16:23', '2026-05-23 09:16:23'),
(49, 1, 'CPET 304', NULL, 'Seminars on Issues and Trends in CpET', 2.0, 3, '2nd', 0, 1, '2026-05-23 09:16:23', '2026-05-23 09:16:23'),
(50, 1, 'ENSC 029', NULL, 'Technopreneurship 101', 3.0, 3, '2nd', 0, 1, '2026-05-23 09:16:23', '2026-05-23 09:16:23');

-- --------------------------------------------------------

--
-- Table structure for table `subject_prerequisites`
--

CREATE TABLE `subject_prerequisites` (
  `subject_id` int(10) UNSIGNED NOT NULL,
  `prereq_id` int(10) UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `subject_prerequisites`
--

INSERT INTO `subject_prerequisites` (`subject_id`, `prereq_id`) VALUES
(9, 1),
(13, 7),
(14, 6),
(17, 8),
(18, 9),
(19, 10),
(23, 7),
(23, 13),
(26, 18),
(26, 19),
(27, 18),
(28, 14),
(29, 13),
(30, 22),
(31, 23),
(32, 9),
(34, 27),
(35, 27),
(36, 23),
(37, 28),
(39, 27),
(41, 22),
(41, 30),
(43, 27),
(44, 31),
(45, 35),
(47, 42),
(48, 38);

-- --------------------------------------------------------

--
-- Table structure for table `system_settings`
--

CREATE TABLE `system_settings` (
  `setting_key` varchar(60) NOT NULL,
  `setting_value` text NOT NULL,
  `description` varchar(200) DEFAULT NULL,
  `updated_by` int(10) UNSIGNED DEFAULT NULL,
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `system_settings`
--

INSERT INTO `system_settings` (`setting_key`, `setting_value`, `description`, `updated_by`, `updated_at`) VALUES
('active_school_year', '2526', '4-digit compact active school year', 1, '2026-05-30 13:06:05'),
('active_semester', '1st', 'Currently active semester', 1, '2026-05-30 13:06:05'),
('deans_list_max', '1.7500', 'Maximum GWA for Dean\'s Lister', 1, '2026-05-30 13:06:05'),
('deans_list_min', '1.4501', 'Minimum GWA for Dean\'s Lister', 1, '2026-05-30 13:06:05'),
('max_units_irregular', '30', 'Maximum active term units for irregular students', 1, '2026-05-30 13:06:05'),
('max_units_regular', '35', 'Maximum active term units for regular students', 1, '2026-05-30 13:06:05'),
('presidents_list_max', '1.4500', 'Maximum GWA for President\'s Lister', 1, '2026-05-30 13:06:05'),
('presidents_list_min', '1.0000', 'Minimum GWA for President\'s Lister', 1, '2026-05-30 13:06:05'),
('president_name', 'Mark Luis Glorian', 'President / Dean signatory', 1, '2026-05-30 13:06:05'),
('registrar_name', 'Jerome T. de Guzman', 'University Registrar signatory', 1, '2026-05-30 13:06:05'),
('school_address', 'NDC Compound, Pureza St., Sta. Mesa, Manila, Philippines 1016', 'School address', 1, '2026-05-30 13:06:05'),
('school_institute', 'Institute of Technology (PUP iTech)', 'Institute name', 1, '2026-05-30 13:06:05'),
('school_name', 'Polytechnic University of the Philippines', 'Official school name', 1, '2026-05-30 13:06:05'),
('tor_request_cooldown_hours', '24', 'Minimum hours between official TOR requests', 1, '2026-05-30 13:06:05');

-- --------------------------------------------------------

--
-- Table structure for table `transcript_requests`
--

CREATE TABLE `transcript_requests` (
  `id` int(10) UNSIGNED NOT NULL,
  `student_id` int(10) UNSIGNED NOT NULL,
  `request_type` enum('official','unofficial') NOT NULL DEFAULT 'official',
  `status` enum('Pending','Approved','Denied','Fulfilled') NOT NULL DEFAULT 'Pending',
  `purpose` text DEFAULT NULL,
  `requested_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `processed_by` int(10) UNSIGNED DEFAULT NULL,
  `approved_at` timestamp NULL DEFAULT NULL,
  `denied_at` timestamp NULL DEFAULT NULL,
  `fulfilled_at` timestamp NULL DEFAULT NULL,
  `registrar_remarks` text DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `users`
--

CREATE TABLE `users` (
  `id` int(10) UNSIGNED NOT NULL,
  `student_number` varchar(20) DEFAULT NULL COMMENT 'Only for students e.g. 2024-00123',
  `first_name` varchar(60) NOT NULL,
  `middle_name` varchar(60) DEFAULT NULL,
  `last_name` varchar(60) NOT NULL,
  `suffix` varchar(10) DEFAULT NULL COMMENT 'Jr., III, etc.',
  `email` varchar(120) NOT NULL,
  `password_hash` varchar(255) NOT NULL,
  `role` enum('student','faculty','registrar','admin') NOT NULL,
  `gender` enum('Male','Female','Other') DEFAULT NULL,
  `birthdate` date DEFAULT NULL,
  `contact_number` varchar(20) DEFAULT NULL,
  `address` text DEFAULT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `last_login` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `users`
--

INSERT INTO `users` (`id`, `student_number`, `first_name`, `middle_name`, `last_name`, `suffix`, `email`, `password_hash`, `role`, `gender`, `birthdate`, `contact_number`, `address`, `is_active`, `last_login`, `created_at`, `updated_at`) VALUES
(1, NULL, 'Admin', NULL, 'User', NULL, 'admin@pupitech.edu.ph', '$2y$12$TPEK2UVxfcz/nJo9carKKuPVBg.3xIEIh9dEIx93MqifRNOmr2/US', 'admin', NULL, NULL, NULL, NULL, 1, '2026-05-30 15:11:59', '2026-05-23 09:16:24', '2026-05-30 15:11:59'),
(2, NULL, 'Jerome', 'T.', 'De Guzman', NULL, 'registrar@pupitech.edu.ph', '$2y$12$TPEK2UVxfcz/nJo9carKKuPVBg.3xIEIh9dEIx93MqifRNOmr2/US', 'registrar', '', NULL, NULL, NULL, 1, '2026-05-30 15:32:05', '2026-05-23 09:16:24', '2026-05-30 15:32:05'),
(3, NULL, 'Mark Luis', NULL, 'Glorian', NULL, 'president@pupitech.edu.ph', '$2y$12$TPEK2UVxfcz/nJo9carKKuPVBg.3xIEIh9dEIx93MqifRNOmr2/US', 'admin', NULL, NULL, NULL, NULL, 1, NULL, '2026-05-23 09:16:24', '2026-05-23 09:16:24'),
(4, NULL, 'Maria', 'S.', 'Santos', NULL, 'faculty@pupitech.edu.ph', '$2y$12$TPEK2UVxfcz/nJo9carKKuPVBg.3xIEIh9dEIx93MqifRNOmr2/US', 'faculty', 'Female', '1985-06-15', NULL, NULL, 1, '2026-05-30 15:26:38', '2026-05-23 09:16:24', '2026-05-30 15:26:38'),
(5, '2026-00001-AA-0', 'Andrie', 'S.', 'Alzaga', NULL, 'student@pupitech.edu.ph', '$2y$12$TPEK2UVxfcz/nJo9carKKuPVBg.3xIEIh9dEIx93MqifRNOmr2/US', 'student', 'Male', '2006-11-26', NULL, NULL, 1, '2026-05-30 15:26:36', '2026-05-23 09:16:24', '2026-05-30 15:26:36');

--
-- Indexes for dumped tables
--

--
-- Indexes for table `announcements`
--
ALTER TABLE `announcements`
  ADD PRIMARY KEY (`id`),
  ADD KEY `fk_ann_author` (`author_id`);

--
-- Indexes for table `bin_items`
--
ALTER TABLE `bin_items`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_entity` (`entity_type`,`entity_id`),
  ADD KEY `idx_expires` (`expires_at`),
  ADD KEY `fk_bin_actor` (`deleted_by`);

--
-- Indexes for table `class_offerings`
--
ALTER TABLE `class_offerings`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_offering` (`subject_id`,`section_id`,`school_year`,`semester`),
  ADD KEY `fk_co_section` (`section_id`),
  ADD KEY `fk_co_faculty` (`faculty_id`);

--
-- Indexes for table `enrollments`
--
ALTER TABLE `enrollments`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_enrollment` (`student_id`,`offering_id`),
  ADD KEY `fk_enr_offering` (`offering_id`),
  ADD KEY `fk_enr_period` (`enrollment_period_id`);

--
-- Indexes for table `enrollment_periods`
--
ALTER TABLE `enrollment_periods`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_ep` (`school_year`,`semester`),
  ADD KEY `fk_ep_creator` (`created_by`);

--
-- Indexes for table `faculty_profiles`
--
ALTER TABLE `faculty_profiles`
  ADD PRIMARY KEY (`user_id`);

--
-- Indexes for table `grades`
--
ALTER TABLE `grades`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `enrollment_id` (`enrollment_id`),
  ADD KEY `fk_gr_encoder` (`encoded_by`),
  ADD KEY `fk_gr_poster` (`posted_by`);

--
-- Indexes for table `grading_periods`
--
ALTER TABLE `grading_periods`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_gp` (`school_year`,`semester`),
  ADD KEY `fk_gp_creator` (`created_by`);

--
-- Indexes for table `programs`
--
ALTER TABLE `programs`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `code` (`code`);

--
-- Indexes for table `sections`
--
ALTER TABLE `sections`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_section` (`program_id`,`year_level`,`block`,`school_year`,`semester`);

--
-- Indexes for table `student_profiles`
--
ALTER TABLE `student_profiles`
  ADD PRIMARY KEY (`user_id`),
  ADD KEY `fk_sp_program` (`program_id`);

--
-- Indexes for table `subjects`
--
ALTER TABLE `subjects`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_subject_program` (`program_id`,`subject_code`);

--
-- Indexes for table `subject_prerequisites`
--
ALTER TABLE `subject_prerequisites`
  ADD PRIMARY KEY (`subject_id`,`prereq_id`),
  ADD KEY `fk_prereq_req` (`prereq_id`);

--
-- Indexes for table `system_settings`
--
ALTER TABLE `system_settings`
  ADD PRIMARY KEY (`setting_key`);

--
-- Indexes for table `transcript_requests`
--
ALTER TABLE `transcript_requests`
  ADD PRIMARY KEY (`id`),
  ADD KEY `fk_tr_student` (`student_id`),
  ADD KEY `fk_tr_processor` (`processed_by`);

--
-- Indexes for table `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `email` (`email`),
  ADD UNIQUE KEY `student_number` (`student_number`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `announcements`
--
ALTER TABLE `announcements`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT for table `bin_items`
--
ALTER TABLE `bin_items`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `class_offerings`
--
ALTER TABLE `class_offerings`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `enrollments`
--
ALTER TABLE `enrollments`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `enrollment_periods`
--
ALTER TABLE `enrollment_periods`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `grades`
--
ALTER TABLE `grades`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `grading_periods`
--
ALTER TABLE `grading_periods`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `programs`
--
ALTER TABLE `programs`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=10;

--
-- AUTO_INCREMENT for table `sections`
--
ALTER TABLE `sections`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `subjects`
--
ALTER TABLE `subjects`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=51;

--
-- AUTO_INCREMENT for table `transcript_requests`
--
ALTER TABLE `transcript_requests`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `users`
--
ALTER TABLE `users`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `announcements`
--
ALTER TABLE `announcements`
  ADD CONSTRAINT `fk_ann_author` FOREIGN KEY (`author_id`) REFERENCES `users` (`id`);

--
-- Constraints for table `bin_items`
--
ALTER TABLE `bin_items`
  ADD CONSTRAINT `fk_bin_actor` FOREIGN KEY (`deleted_by`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `class_offerings`
--
ALTER TABLE `class_offerings`
  ADD CONSTRAINT `fk_co_faculty` FOREIGN KEY (`faculty_id`) REFERENCES `users` (`id`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_co_section` FOREIGN KEY (`section_id`) REFERENCES `sections` (`id`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_co_subject` FOREIGN KEY (`subject_id`) REFERENCES `subjects` (`id`) ON UPDATE CASCADE;

--
-- Constraints for table `enrollments`
--
ALTER TABLE `enrollments`
  ADD CONSTRAINT `fk_enr_offering` FOREIGN KEY (`offering_id`) REFERENCES `class_offerings` (`id`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_enr_period` FOREIGN KEY (`enrollment_period_id`) REFERENCES `enrollment_periods` (`id`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_enr_student` FOREIGN KEY (`student_id`) REFERENCES `users` (`id`) ON UPDATE CASCADE;

--
-- Constraints for table `enrollment_periods`
--
ALTER TABLE `enrollment_periods`
  ADD CONSTRAINT `fk_ep_creator` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`);

--
-- Constraints for table `faculty_profiles`
--
ALTER TABLE `faculty_profiles`
  ADD CONSTRAINT `fk_fp_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `grades`
--
ALTER TABLE `grades`
  ADD CONSTRAINT `fk_gr_encoder` FOREIGN KEY (`encoded_by`) REFERENCES `users` (`id`),
  ADD CONSTRAINT `fk_gr_enrollment` FOREIGN KEY (`enrollment_id`) REFERENCES `enrollments` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `fk_gr_poster` FOREIGN KEY (`posted_by`) REFERENCES `users` (`id`);

--
-- Constraints for table `grading_periods`
--
ALTER TABLE `grading_periods`
  ADD CONSTRAINT `fk_gp_creator` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`);

--
-- Constraints for table `sections`
--
ALTER TABLE `sections`
  ADD CONSTRAINT `fk_sec_program` FOREIGN KEY (`program_id`) REFERENCES `programs` (`id`) ON UPDATE CASCADE;

--
-- Constraints for table `student_profiles`
--
ALTER TABLE `student_profiles`
  ADD CONSTRAINT `fk_sp_program` FOREIGN KEY (`program_id`) REFERENCES `programs` (`id`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_sp_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `subjects`
--
ALTER TABLE `subjects`
  ADD CONSTRAINT `fk_subject_program` FOREIGN KEY (`program_id`) REFERENCES `programs` (`id`) ON UPDATE CASCADE;

--
-- Constraints for table `subject_prerequisites`
--
ALTER TABLE `subject_prerequisites`
  ADD CONSTRAINT `fk_prereq_req` FOREIGN KEY (`prereq_id`) REFERENCES `subjects` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `fk_prereq_subject` FOREIGN KEY (`subject_id`) REFERENCES `subjects` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `transcript_requests`
--
ALTER TABLE `transcript_requests`
  ADD CONSTRAINT `fk_tr_processor` FOREIGN KEY (`processed_by`) REFERENCES `users` (`id`),
  ADD CONSTRAINT `fk_tr_student` FOREIGN KEY (`student_id`) REFERENCES `users` (`id`);
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
