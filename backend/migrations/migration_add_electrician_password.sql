-- ============================================================
-- MIGRATION: Add password column to electricians table
-- Run this ONCE in your MySQL terminal:
--   mysql -u root -p electricity_db < migration_add_electrician_password.sql
-- ============================================================

USE electricity_db;

-- Add password column (nullable — seeded electricians use default password)
ALTER TABLE electricians
  ADD COLUMN IF NOT EXISTS password VARCHAR(255) NULL AFTER phone;

-- ─────────────────────────────────────────────────────────────────
-- Default password for all 5 seeded electricians = "electrician123"
-- They can change it via POST /api/electrician/set-password
-- In production, set proper hashed passwords here.
-- ─────────────────────────────────────────────────────────────────

-- Verify the change
DESCRIBE electricians;
SELECT id, name, phone, availability FROM electricians;
