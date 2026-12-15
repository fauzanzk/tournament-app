-- phpMyAdmin SQL Dump
-- version 5.2.3
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: Dec 15, 2026 at 06:52 PM
-- Server version: 10.11.16-MariaDB
-- PHP Version: 8.5.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `tourney_maker`
--

-- --------------------------------------------------------

--
-- Table structure for table `matches`
--

CREATE TABLE `matches` (
  `id` varchar(64) NOT NULL,
  `tournament_id` varchar(64) NOT NULL,
  `round_label` varchar(80) NOT NULL,
  `player_a` varchar(120) NOT NULL,
  `player_b` varchar(120) NOT NULL,
  `score_a` int(11) NOT NULL DEFAULT 0,
  `score_b` int(11) NOT NULL DEFAULT 0,
  `is_finished` tinyint(1) NOT NULL DEFAULT 0,
  `created_at` timestamp NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `matches`
--

INSERT INTO `matches` (`id`, `tournament_id`, `round_label`, `player_a`, `player_b`, `score_a`, `score_b`, `is_finished`, `created_at`) VALUES
('1797318168604_1797321063001_r1_m1', '1797318168604', 'Round 1 #1 • Court 1 (15/12 20:49)', 'elang', 'BYE', 0, 0, 1, '2026-12-15 07:51:03'),
('1797318168604_1797321063001_r1_m2', '1797318168604', 'Round 1 #2 • Court 2 (15/12 20:49)', 'macam', 'ular', 0, 0, 0, '2026-12-15 07:51:03'),
('1797318168604_1797321063001_r1_m3', '1797318168604', 'Round 1 #3 • Court 3 (15/12 20:49)', 'rusa', 'gajah', 0, 0, 0, '2026-12-15 07:51:03'),
('1797318168604_1797321065731_r2_m1', '1797318168604', 'Round 2 #1 • Court 1 (15/12 21:29)', 'macam', 'BYE', 0, 0, 1, '2026-12-15 07:51:05'),
('1797318168604_1797321065731_r2_m2', '1797318168604', 'Round 2 #2 • Court 2 (15/12 21:29)', 'elang', 'gajah', 0, 0, 0, '2026-12-15 07:51:05'),
('1797318168604_1797321065731_r2_m3', '1797318168604', 'Round 2 #3 • Court 3 (15/12 21:29)', 'rusa', 'ular', 0, 0, 0, '2026-12-15 07:51:05'),
('1797318168604_1797321069890_r3_m1', '1797318168604', 'Round 3 #1 • Court 1 (15/12 22:09)', 'ular', 'BYE', 0, 0, 1, '2026-12-15 07:51:09'),
('1797318168604_1797321069890_r3_m2', '1797318168604', 'Round 3 #2 • Court 2 (15/12 22:09)', 'macam', 'elang', 0, 0, 0, '2026-12-15 07:51:09'),
('1797318168604_1797321069890_r3_m3', '1797318168604', 'Round 3 #3 • Court 3 (15/12 22:09)', 'rusa', 'gajah', 0, 0, 0, '2026-12-15 07:51:10'),
('1797336544759_1797337937723_r1_m1', '1797336544759', 'Babak 1 #1 • Court 1 (15/12 19:32)', 'evos', 'prx', 1, 0, 1, '2026-12-15 12:32:18'),
('1797336544759_1797337937723_r1_m2', '1797336544759', 'Babak 1 #2 • BYE (Lolos Otomatis)', 'tl', 'BYE', 0, 0, 1, '2026-12-15 12:32:18'),
('1797336544759_1797337937723_r1_m3', '1797336544759', 'Babak 1 #3 • BYE (Lolos Otomatis)', 'van', 'BYE', 0, 0, 1, '2026-12-15 12:32:18'),
('1797336544759_1797337937723_r1_m4', '1797336544759', 'Babak 1 #4 • BYE (Lolos Otomatis)', 'rrq', 'BYE', 0, 0, 1, '2026-12-15 12:32:18'),
('1797336544759_1797337957791_r2_m1', '1797336544759', 'Babak 2 #1 • Court 1 (15/12 20:12)', 'evos', 'tl', 1, 0, 1, '2026-12-15 12:32:37'),
('1797336544759_1797337957791_r2_m2', '1797336544759', 'Babak 2 #2 • Court 1 (15/12 20:52)', 'van', 'rrq', 1, 0, 1, '2026-12-15 12:32:37'),
('1797336544759_1797337973205_r3_m1', '1797336544759', 'Babak 3 #1 • Court 1 (15/12 21:32)', 'evos', 'van', 1, 0, 1, '2026-12-15 12:32:53');

-- --------------------------------------------------------

--
-- Table structure for table `tournaments`
--

CREATE TABLE `tournaments` (
  `id` varchar(64) NOT NULL,
  `name` varchar(150) NOT NULL,
  `category` varchar(80) NOT NULL,
  `format` varchar(80) NOT NULL,
  `is_live` tinyint(1) NOT NULL DEFAULT 0,
  `live_stream_url` text DEFAULT NULL,
  `schedule_info` text NOT NULL,
  `detail_info` text NOT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `tournaments`
--

INSERT INTO `tournaments` (`id`, `name`, `category`, `format`, `is_live`, `live_stream_url`, `schedule_info`, `detail_info`, `created_at`) VALUES
('1797318168604', 'catur', 'Catur', 'Swiss', 1, 'https://www.youtube.com/live/YfJNT9NjOo4?si=Qb89hdrFQa6KrYbN', 'Jadwal akan segera diumumkan.', 'Turnamen dibuat melalui Tourney Maker.', '2026-12-15 07:02:48'),
('1797336544759', 'valorant', 'Esports', 'Single Elimination', 0, NULL, 'Jadwal akan segera diumumkan.', 'Turnamen dibuat melalui Tourney Maker.', '2026-12-15 12:09:04');

-- --------------------------------------------------------

--
-- Table structure for table `tournament_participants`
--

CREATE TABLE `tournament_participants` (
  `id` varchar(64) NOT NULL,
  `tournament_id` varchar(64) NOT NULL,
  `name` varchar(120) NOT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `tournament_participants`
--

INSERT INTO `tournament_participants` (`id`, `tournament_id`, `name`, `created_at`) VALUES
('0081c528-f79a-4e36-b4c1-b09ce9c484ab', '1797336544759', 'prx', '2026-12-15 12:09:58'),
('797f5890-5838-4402-a391-e05699a6e474', '1797318168604', 'rusa', '2026-12-15 07:40:44'),
('8694efe7-478a-44df-892f-801c7310ee16', '1797318168604', 'macam', '2026-12-15 07:40:22'),
('892f9bb9-b130-48e5-b7a4-8fc45012ce62', '1797318168604', 'elang', '2026-12-15 07:40:22'),
('a29448a7-c89b-421d-862c-33230e707281', '1797336544759', 'evos', '2026-12-15 12:09:58'),
('af166b39-7d4c-44f8-94ea-33acf8a38b8c', '1797336544759', 'rrq', '2026-12-15 12:09:58'),
('b489c126-4672-45f2-af18-e1713548e4fd', '1797336544759', 'van', '2026-12-15 12:09:58'),
('db921c46-a437-42dd-9e13-2823beffddc5', '1797336544759', 'tl', '2026-12-15 12:09:58'),
('eea7f43b-bd38-46d3-89b8-df66d4244963', '1797318168604', 'ular', '2026-12-15 07:40:22'),
('fd49a08d-ce8c-4d8b-8086-5e7461f19891', '1797318168604', 'gajah', '2026-12-15 07:40:22');

-- --------------------------------------------------------

--
-- Table structure for table `users`
--

CREATE TABLE `users` (
  `id` int(11) NOT NULL,
  `name` varchar(100) NOT NULL,
  `email` varchar(150) NOT NULL,
  `password_hash` varchar(255) NOT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `users`
--

INSERT INTO `users` (`id`, `name`, `email`, `password_hash`, `created_at`) VALUES
(1, 'patriot', 'patriot@gmail.com', '$2b$10$Y4a1GkFeNyyl07uprseA4O6W3cI8jV6TVWQQdV0kQakjxtTlI0LaK', '2026-12-13 22:20:03');

--
-- Indexes for dumped tables
--

--
-- Indexes for table `matches`
--
ALTER TABLE `matches`
  ADD PRIMARY KEY (`id`),
  ADD KEY `fk_matches_tournament` (`tournament_id`);

--
-- Indexes for table `tournaments`
--
ALTER TABLE `tournaments`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `tournament_participants`
--
ALTER TABLE `tournament_participants`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_tournament_participant_name` (`tournament_id`,`name`);

--
-- Indexes for table `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `email` (`email`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `users`
--
ALTER TABLE `users`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `matches`
--
ALTER TABLE `matches`
  ADD CONSTRAINT `fk_matches_tournament` FOREIGN KEY (`tournament_id`) REFERENCES `tournaments` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `tournament_participants`
--
ALTER TABLE `tournament_participants`
  ADD CONSTRAINT `fk_tp_tournament` FOREIGN KEY (`tournament_id`) REFERENCES `tournaments` (`id`) ON DELETE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
