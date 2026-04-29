#!/bin/sh
set -e

# Zmienna środowiskowa z compose
APP_USER="${APP_DB_USER:-api}"
APP_PASS="${APP_DB_PASSWORD:-api_pass}"
DB_NAME="${POSTGRES_DB:-audit}"
DB_SUPER="${POSTGRES_USER:-postgres}"

echo ">> Creating app db user '${APP_USER}' and grants in database '${DB_NAME}'"

psql -v ON_ERROR_STOP=1 --username "$DB_SUPER" --dbname "$DB_NAME" <<-SQL
DO \$\$
BEGIN
  IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname = '${APP_USER}') THEN
    CREATE ROLE ${APP_USER} LOGIN PASSWORD '${APP_PASS}';
  END IF;
END
\$\$;

-- Podstawowe uprawnienia i domyślne przywileje dla przyszłych obiektów
GRANT CONNECT ON DATABASE ${DB_NAME} TO ${APP_USER};
GRANT USAGE ON SCHEMA public TO ${APP_USER};

-- Domyślne przywileje: każda nowa tabela w schema public dostanie CRUD dla APP_USER
ALTER DEFAULT PRIVILEGES IN SCHEMA public
  GRANT SELECT, INSERT, UPDATE, DELETE ON TABLES TO ${APP_USER};
ALTER DEFAULT PRIVILEGES IN SCHEMA public
  GRANT USAGE, SELECT, UPDATE ON SEQUENCES TO ${APP_USER};
SQL
