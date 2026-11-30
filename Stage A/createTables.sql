-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1:3307
-- Generation Time: דצמבר 01, 2026 בזמן 12:44 AM
-- גרסת שרת: 10.4.32-MariaDB
-- PHP Version: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `maternity_ward_db`
--

-- --------------------------------------------------------

--
-- מבנה טבלה עבור טבלה `admission`
--

CREATE TABLE `admission` (
  `admission_id` int(11) NOT NULL,
  `admission_date` date NOT NULL,
  `expected_discharge_date` date NOT NULL,
  `actual_discharge_date` date DEFAULT NULL,
  `ward_room_number` varchar(20) NOT NULL,
  `bed_number` varchar(20) NOT NULL,
  `admission_status` varchar(30) NOT NULL,
  `discharge_notes` varchar(500) DEFAULT NULL,
  `patient_id` int(20) NOT NULL
) ;

-- --------------------------------------------------------

--
-- מבנה טבלה עבור טבלה `assigned_to`
--

CREATE TABLE `assigned_to` (
  `assignment_date` date NOT NULL,
  `shift_type` varchar(30) NOT NULL,
  `role_in_care` varchar(30) NOT NULL,
  `admission_id` int(11) NOT NULL,
  `staff_id` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- מבנה טבלה עבור טבלה `birth_event`
--

CREATE TABLE `birth_event` (
  `birth_id` int(11) NOT NULL,
  `birth_date` date NOT NULL,
  `birth_time` varchar(8) NOT NULL,
  `delivery_method` varchar(40) NOT NULL,
  `gestational_week` int(11) NOT NULL,
  `clinical_notes` varchar(500) DEFAULT NULL,
  `admission_id` int(11) NOT NULL,
  `room_id` int(11) NOT NULL
) ;

-- --------------------------------------------------------

--
-- מבנה טבלה עבור טבלה `delivery_room`
--

CREATE TABLE `delivery_room` (
  `room_id` int(11) NOT NULL,
  `room_number` varchar(20) NOT NULL,
  `floor_wing` varchar(40) NOT NULL,
  `room_type` varchar(40) NOT NULL,
  `room_status` varchar(30) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- מבנה טבלה עבור טבלה `midwife`
--

CREATE TABLE `midwife` (
  `certification_level` varchar(50) NOT NULL,
  `shift_preference` varchar(40) NOT NULL,
  `staff_id` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- מבנה טבלה עבור טבלה `newborn`
--

CREATE TABLE `newborn` (
  `newborn_seq` int(11) NOT NULL,
  `temp_tag_number` varchar(20) NOT NULL,
  `gender` varchar(20) NOT NULL,
  `birth_weight_grams` int(11) NOT NULL,
  `apgar_score` int(11) NOT NULL,
  `pediatric_check_date` date NOT NULL,
  `birth_id` int(11) NOT NULL
) ;

-- --------------------------------------------------------

--
-- מבנה טבלה עבור טבלה `patient`
--

CREATE TABLE `patient` (
  `patient_id` int(20) NOT NULL,
  `first_name` varchar(50) NOT NULL,
  `last_name` varchar(50) NOT NULL,
  `date_of_birth` date NOT NULL,
  `phone_number` varchar(20) NOT NULL,
  `health_fund` varchar(50) NOT NULL,
  `blood_type` varchar(5) NOT NULL,
  `national_id` varchar(20) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- מבנה טבלה עבור טבלה `physician`
--

CREATE TABLE `physician` (
  `specialty` varchar(30) NOT NULL,
  `seniority_rank` varchar(40) NOT NULL,
  `staff_id` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- מבנה טבלה עבור טבלה `staff_member`
--

CREATE TABLE `staff_member` (
  `staff_id` int(11) NOT NULL,
  `full_name` varchar(80) NOT NULL,
  `license_number` varchar(20) NOT NULL,
  `phone_number` varchar(20) NOT NULL,
  `hire_date` date NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Indexes for dumped tables
--

--
-- אינדקסים לטבלה `admission`
--
ALTER TABLE `admission`
  ADD PRIMARY KEY (`admission_id`),
  ADD KEY `patient_id` (`patient_id`);

--
-- אינדקסים לטבלה `assigned_to`
--
ALTER TABLE `assigned_to`
  ADD PRIMARY KEY (`admission_id`,`staff_id`),
  ADD KEY `staff_id` (`staff_id`);

--
-- אינדקסים לטבלה `birth_event`
--
ALTER TABLE `birth_event`
  ADD PRIMARY KEY (`birth_id`),
  ADD KEY `admission_id` (`admission_id`),
  ADD KEY `room_id` (`room_id`);

--
-- אינדקסים לטבלה `delivery_room`
--
ALTER TABLE `delivery_room`
  ADD PRIMARY KEY (`room_id`),
  ADD UNIQUE KEY `room_number` (`room_number`);

--
-- אינדקסים לטבלה `midwife`
--
ALTER TABLE `midwife`
  ADD PRIMARY KEY (`staff_id`);

--
-- אינדקסים לטבלה `newborn`
--
ALTER TABLE `newborn`
  ADD PRIMARY KEY (`newborn_seq`,`birth_id`),
  ADD UNIQUE KEY `temp_tag_number` (`temp_tag_number`),
  ADD KEY `birth_id` (`birth_id`);

--
-- אינדקסים לטבלה `patient`
--
ALTER TABLE `patient`
  ADD PRIMARY KEY (`patient_id`),
  ADD UNIQUE KEY `national_id` (`national_id`);

--
-- אינדקסים לטבלה `physician`
--
ALTER TABLE `physician`
  ADD PRIMARY KEY (`staff_id`);

--
-- אינדקסים לטבלה `staff_member`
--
ALTER TABLE `staff_member`
  ADD PRIMARY KEY (`staff_id`),
  ADD UNIQUE KEY `license_number` (`license_number`);

--
-- הגבלות לטבלאות שהוצאו
--

--
-- הגבלות לטבלה `admission`
--
ALTER TABLE `admission`
  ADD CONSTRAINT `admission_ibfk_1` FOREIGN KEY (`patient_id`) REFERENCES `patient` (`patient_id`);

--
-- הגבלות לטבלה `assigned_to`
--
ALTER TABLE `assigned_to`
  ADD CONSTRAINT `assigned_to_ibfk_1` FOREIGN KEY (`admission_id`) REFERENCES `admission` (`admission_id`),
  ADD CONSTRAINT `assigned_to_ibfk_2` FOREIGN KEY (`staff_id`) REFERENCES `staff_member` (`staff_id`);

--
-- הגבלות לטבלה `birth_event`
--
ALTER TABLE `birth_event`
  ADD CONSTRAINT `birth_event_ibfk_1` FOREIGN KEY (`admission_id`) REFERENCES `admission` (`admission_id`),
  ADD CONSTRAINT `birth_event_ibfk_2` FOREIGN KEY (`room_id`) REFERENCES `delivery_room` (`room_id`);

--
-- הגבלות לטבלה `midwife`
--
ALTER TABLE `midwife`
  ADD CONSTRAINT `midwife_ibfk_1` FOREIGN KEY (`staff_id`) REFERENCES `staff_member` (`staff_id`);

--
-- הגבלות לטבלה `newborn`
--
ALTER TABLE `newborn`
  ADD CONSTRAINT `newborn_ibfk_1` FOREIGN KEY (`birth_id`) REFERENCES `birth_event` (`birth_id`);

--
-- הגבלות לטבלה `physician`
--
ALTER TABLE `physician`
  ADD CONSTRAINT `physician_ibfk_1` FOREIGN KEY (`staff_id`) REFERENCES `staff_member` (`staff_id`);
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
