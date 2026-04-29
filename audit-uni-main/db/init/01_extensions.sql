-- =========================
--  EXTENSIONS (superuser)
-- =========================
CREATE EXTENSION IF NOT EXISTS pgcrypto;  -- gen_random_uuid()
CREATE EXTENSION IF NOT EXISTS citext;    -- case-insensitive email
-- Opcjonalnie dla pełnotekstowego wyszukiwania w tytułach/lokalizacjach:
-- CREATE EXTENSION IF NOT EXISTS pg_trgm;
