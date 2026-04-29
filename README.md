# AudIT — ISO 27001 Audit Management Application

A cross-platform mobile and desktop application for conducting information security audits in compliance with the **ISO 27001** standard. Built with Flutter (frontend) and FastAPI + PostgreSQL (backend).

---

## Features

- Create and manage audits based on the ISO 27001 template (11 sections, ~85 questions)
- Answer audit questions with compliance status and notes
- Attach photo evidence or files to individual audit items
- Generate PDF audit reports
- JWT-based authentication with secure token storage
- Light / Dark theme support
- Runs on Android, iOS, Windows, macOS, and Web

---

## Tech Stack

| Layer | Technology |
|-------|-----------|
| Frontend | Flutter 3.24 (Dart) |
| Backend | FastAPI + Uvicorn (Python 3.11) |
| Database | PostgreSQL 16 |
| Auth | JWT (PyJWT) + Argon2id password hashing |
| Containerization | Docker & Docker Compose |

---

## Project Structure

```
audit-uni/
├── lib/                        # Flutter source code
│   ├── main.dart               # App entry point
│   ├── models/                 # Data models
│   ├── screens/                # UI screens (12 screens)
│   ├── services/               # API, Auth, PDF services
│   └── utils/                  # UI helpers and dialogs
├── audit-uni-main/
│   ├── srv/                    # FastAPI backend
│   │   ├── main.py             # App factory
│   │   ├── routers/            # Auth, audits, attachments, health
│   │   ├── services/           # Business logic
│   │   ├── schemas/            # Pydantic request/response models
│   │   ├── auth/               # JWT + password hashing
│   │   ├── tests/              # pytest test suite
│   │   └── requirements.txt
│   ├── db/
│   │   └── init/               # SQL init scripts (schema + ISO 27001 seed data)
│   └── compose.yaml            # Docker Compose (db, api, api-tests)
├── android/
├── ios/
├── windows/
├── pubspec.yaml                # Flutter dependencies
└── compose.yaml                # Root Docker Compose
```

---

## Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) 3.24.0+
- [Docker](https://www.docker.com/) & Docker Compose
- A connected device, emulator, or desktop target

---

## Getting Started

### 1. Clone the repository

```bash
git clone git@github.com:ochodzio/audit-uni.git
cd audit-uni
```

### 2. Start the backend

```bash
cd audit-uni-main
docker compose up --build
```

This starts three containers:
- **db** — PostgreSQL 16 on port `5432`, seeded with the ISO 27001 template
- **api** — FastAPI on port `8080` (API docs at `http://localhost:8080/docs`)
- **api-tests** — Runs the pytest suite and exits

### 3. Configure the Flutter app

Set the backend URL in [lib/services/api_service.dart](lib/services/api_service.dart) and [lib/services/auth_service.dart](lib/services/auth_service.dart):

```dart
static const String baseUrl = 'http://<your-machine-ip>:8080';
```

### 4. Install Flutter dependencies and run

```bash
flutter pub get
flutter run                    # default connected device
flutter run -d windows         # Windows desktop
flutter run -d emulator        # Android emulator
flutter run -d iphone          # iOS simulator
```

---

## Environment Variables

Copy `audit-uni-main/.env` and adjust as needed:

| Variable | Default | Description |
|----------|---------|-------------|
| `POSTGRES_DB` | `audit` | Database name |
| `POSTGRES_USER` | `app` | Database user |
| `POSTGRES_PASSWORD` | `app_pass` | Database password |
| `PG_PORT` | `5432` | PostgreSQL port |
| `JWT_SECRET` | `test123` | JWT signing secret — **change in production** |
| `ACCESS_TOKEN_MIN` | `15` | Access token TTL (minutes) |
| `REFRESH_TOKEN_DAYS` | `7` | Refresh token TTL (days) |
| `API_PORT` | `8080` | FastAPI port |

---

## Running Tests

**Backend (pytest)**:

```bash
# Via Docker (recommended)
cd audit-uni-main
docker compose run api-tests pytest -v

# Locally
cd audit-uni-main/srv
pip install -r requirements.txt
pytest -q
```

Tests cover: registration, login, audit CRUD, and attachment management.

**Flutter analysis**:

```bash
flutter analyze
```

---

## API Documentation

When the backend is running, interactive API docs are available at:

- Swagger UI: `http://localhost:8080/docs`
- ReDoc: `http://localhost:8080/redoc`

---

## Security Notes

- Passwords are hashed with **Argon2id** (winner of the Password Hashing Competition)
- Tokens are stored using platform-native encrypted storage (Keychain on iOS, EncryptedSharedPreferences on Android)
- Access tokens expire after 15 minutes; refresh tokens after 7 days
- All SQL queries use parameterized statements via psycopg2
- Change `JWT_SECRET` and database credentials before any production deployment

---

## License

This project was developed as a university thesis project.
