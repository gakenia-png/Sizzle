-- Run once in phpMyAdmin (database: sizzle -> SQL tab).
-- Adds profile fields to the users table so name/phone/address can be saved.
ALTER TABLE users
  ADD COLUMN IF NOT EXISTS name VARCHAR(120) NULL,
  ADD COLUMN IF NOT EXISTS phone VARCHAR(30) NULL,
  ADD COLUMN IF NOT EXISTS address TEXT NULL;
