# Audit Backend (srv/) + DB Migrations (db/)

## Quick start (Docker)
```bash
docker compose up --build
```

## Running Tests (Docker)

- One-shot build-gated tests (fail build if tests fail):
  - Build the test stage: `docker build --target test -t audit-api:test ./srv`
  - Or via Compose service: `docker compose build api-tests`

- Local dev loop (no rebuild, live code mount):
  - `docker compose run --rm api-tests`

- CI suggestion:
  - `docker compose build api-tests`  # runs tests during build
  - `docker compose build api`        # build runtime image only if tests pass
