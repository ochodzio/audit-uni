-- Set client encoding to UTF-8
SET client_encoding = 'UTF8';

CREATE TABLE IF NOT EXISTS app_user (
  id            uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  email         citext NOT NULL UNIQUE,
  password_hash text   NOT NULL,      -- Argon2/bcrypt
  first_name    text,
  last_name     text,
  company       text,
  position      text,
  phone         text,
  is_active     boolean NOT NULL DEFAULT true,
  created_at    timestamptz NOT NULL DEFAULT now()
);
-- Dodatkowy indeks po email (UNIQUE już jest, ale zostawiamy przykład):
CREATE INDEX IF NOT EXISTS app_user_email_idx ON app_user (email);

-- =========================
--  AUDITS (nagłówki)
-- =========================
CREATE TABLE IF NOT EXISTS audit (
  id           uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  title        text NOT NULL,
  location     text,
  started_at   timestamptz NOT NULL,
  finished_at  timestamptz NOT NULL,
  notes        text,
  owner_id     uuid NOT NULL,
  created_at   timestamptz NOT NULL DEFAULT now(),
  CHECK (finished_at >= started_at)
);

-- FK do właściciela (idempotentnie – najpierw usuń o tej nazwie jeśli istnieje)
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_constraint
    WHERE conname = 'audit_owner_fk'
  ) THEN
    ALTER TABLE audit
      ADD CONSTRAINT audit_owner_fk
      FOREIGN KEY (owner_id) REFERENCES app_user(id) ON DELETE RESTRICT;
  END IF;
END$$;

CREATE INDEX IF NOT EXISTS audit_started_at_idx  ON audit (started_at);
CREATE INDEX IF NOT EXISTS audit_finished_at_idx ON audit (finished_at);
CREATE INDEX IF NOT EXISTS audit_owner_idx       ON audit (owner_id);
-- Opcjonalne indeksy do wyszukiwania:
-- CREATE INDEX IF NOT EXISTS audit_title_trgm    ON audit USING gin (title gin_trgm_ops);
-- CREATE INDEX IF NOT EXISTS audit_location_trgm ON audit USING gin (location gin_trgm_ops);

-- =========================
--  AUDIT SECTIONS (rozdziały)
-- =========================
CREATE TABLE IF NOT EXISTS audit_section (
  id             uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  audit_id       uuid NOT NULL REFERENCES audit(id) ON DELETE CASCADE,
  section_number integer NOT NULL CHECK (section_number >= 1),
  title          text NOT NULL,
  description    text,
  is_completed   boolean NOT NULL DEFAULT false,
  created_at     timestamptz NOT NULL DEFAULT now(),
  UNIQUE(audit_id, section_number)
);
CREATE INDEX IF NOT EXISTS audit_section_audit_id_idx ON audit_section (audit_id);

-- =========================
--  AUDIT ITEMS (pozycje/pytania)
-- =========================
CREATE TABLE IF NOT EXISTS audit_item (
  id                    uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  audit_id              uuid NOT NULL REFERENCES audit(id) ON DELETE CASCADE,
  section_id            uuid NOT NULL REFERENCES audit_section(id) ON DELETE CASCADE,
  question_number       integer NOT NULL CHECK (question_number >= 1),
  question_text         text NOT NULL,
  answer                text,
  answer_type          text DEFAULT 'yes_no' CHECK (answer_type IN ('text', 'yes_no', 'rating', 'multiple_choice')),
  comments             text,
  is_compliant         boolean,
  created_at           timestamptz NOT NULL DEFAULT now(),
  UNIQUE(section_id, question_number)
);
CREATE INDEX IF NOT EXISTS audit_item_audit_id_idx ON audit_item (audit_id);
CREATE INDEX IF NOT EXISTS audit_item_section_id_idx ON audit_item (section_id);
-- (opcjonalnie) wymuś unikalność numeru strony w ramach jednego audytu:
-- ALTER TABLE audit_item ADD CONSTRAINT audit_item_unique_page
--   UNIQUE NULLS NOT DISTINCT (audit_id, page);

-- =========================
--  ATTACHMENTS (binarnie, nie base64)
-- =========================
CREATE TABLE IF NOT EXISTS attachment (
  id          uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  item_id     uuid NOT NULL REFERENCES audit_item(id) ON DELETE CASCADE,
  mime_type   text NOT NULL CHECK (mime_type ~ '^[a-z]+/[a-z0-9+.-]+$'),
  bytes       bytea NOT NULL,
  size_bytes  integer NOT NULL CHECK (size_bytes > 0),
  sha256_hex  char(64) NOT NULL,
  created_at  timestamptz NOT NULL DEFAULT now(),
  UNIQUE (item_id, sha256_hex, size_bytes)  -- deduplikacja per item
);
CREATE INDEX IF NOT EXISTS attachment_item_id_idx ON attachment (item_id);
-- (opcjonalnie) globalna deduplikacja treści:
-- CREATE UNIQUE INDEX IF NOT EXISTS attachment_content_uidx
--   ON attachment (sha256_hex, size_bytes);

-- =========================
--  VIEW: listing audytów (lekki, na potrzeby menu)
-- =========================
CREATE OR REPLACE VIEW audit_listing AS
SELECT
  a.id,
  a.title,
  a.location,
  a.started_at,
  a.finished_at,
  a.owner_id,
  COALESCE(cnt.items_count, 0) AS items_count
FROM audit a
LEFT JOIN (
  SELECT audit_id, COUNT(*) AS items_count
  FROM audit_item
  GROUP BY audit_id
) cnt ON cnt.audit_id = a.id;

-- =========================
--  DEFAULT PRIVILEGES (opcjonalne)
--  Jeżeli chcesz mieć użytkownika aplikacyjnego o ograniczonych prawach:
-- =========================
-- CREATE USER app_rw WITH PASSWORD 'change_me';
-- GRANT CONNECT ON DATABASE current_database() TO app_rw;
-- GRANT USAGE ON SCHEMA public TO app_rw;
-- GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA public TO app_rw;
-- ALTER DEFAULT PRIVILEGES IN SCHEMA public
--   GRANT SELECT, INSERT, UPDATE, DELETE ON TABLES TO app_rw;