-- ============================================
-- ELECTRICITY FAILURE REPORTING SYSTEM
-- Database Schema
-- ============================================

CREATE DATABASE IF NOT EXISTS electricity_db;
USE electricity_db;

-- ─────────────────────────────────────────────
-- TABLE: users
-- Stores registered mobile app users
-- ─────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS users (
  id          INT AUTO_INCREMENT PRIMARY KEY,
  name        VARCHAR(100) NOT NULL,
  phone       VARCHAR(15)  UNIQUE NOT NULL,
  password    VARCHAR(255) NOT NULL,
  created_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ─────────────────────────────────────────────
-- TABLE: electricians
-- Stores available electricians
-- ─────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS electricians (
  id           INT AUTO_INCREMENT PRIMARY KEY,
  name         VARCHAR(100) NOT NULL,
  phone        VARCHAR(15)  UNIQUE NOT NULL,
  availability BOOLEAN DEFAULT TRUE,
  created_at   TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ─────────────────────────────────────────────
-- TABLE: government_offices
-- Stores electricity department offices
-- ─────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS government_offices (
  id             INT AUTO_INCREMENT PRIMARY KEY,
  name           VARCHAR(150) NOT NULL,
  location       VARCHAR(255) NOT NULL,
  contact_number VARCHAR(20)  NOT NULL
);

-- ─────────────────────────────────────────────
-- TABLE: complaints
-- Main table for all electricity complaints
-- ─────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS complaints (
  id         INT AUTO_INCREMENT PRIMARY KEY,
  user_id    INT NOT NULL,
  type       ENUM('PERSONAL', 'STREET') NOT NULL,
  location   VARCHAR(255) NOT NULL,
  photo_url  VARCHAR(500),
  status     ENUM('PENDING', 'ASSIGNED', 'IN_PROGRESS', 'RESOLVED', 'SENT_TO_OFFICE') DEFAULT 'PENDING',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- ─────────────────────────────────────────────
-- TABLE: job_assignments
-- Links complaints to electricians
-- Only used for PERSONAL complaints
-- ─────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS job_assignments (
  id             INT AUTO_INCREMENT PRIMARY KEY,
  complaint_id   INT NOT NULL,
  electrician_id INT NOT NULL,
  status         ENUM('PENDING', 'ACCEPTED', 'REJECTED', 'COMPLETED') DEFAULT 'PENDING',
  assigned_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (complaint_id)   REFERENCES complaints(id)   ON DELETE CASCADE,
  FOREIGN KEY (electrician_id) REFERENCES electricians(id) ON DELETE CASCADE
);

-- ─────────────────────────────────────────────
-- SEED DATA: Government Offices
-- ─────────────────────────────────────────────
INSERT IGNORE INTO government_offices (name, location, contact_number) VALUES
('Central Electricity Board - Main Office', 'City Center, MG Road',       '1800-111-0001'),
('North Zone Electricity Office',           'North District, Station Road', '1800-111-0002'),
('South Zone Electricity Office',           'South District, Park Lane',    '1800-111-0003'),
('East Zone Electricity Office',            'East District, Ring Road',     '1800-111-0004');

-- ─────────────────────────────────────────────
-- SEED DATA: Sample Electricians
-- (Passwords would not apply here; electricians
--  use a separate panel in a real system)
-- ─────────────────────────────────────────────
INSERT IGNORE INTO electricians (name, phone, availability) VALUES
('Rajesh Kumar',   '9876543210', TRUE),
('Suresh Patel',   '9876543211', TRUE),
('Mahesh Singh',   '9876543212', TRUE),
('Dinesh Sharma',  '9876543213', TRUE),
('Vijay Verma',    '9876543214', TRUE);
