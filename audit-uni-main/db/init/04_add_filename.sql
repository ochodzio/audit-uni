-- Add filename column to attachment table
ALTER TABLE attachment ADD COLUMN IF NOT EXISTS filename text NOT NULL DEFAULT 'unknown';