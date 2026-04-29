# Flutter Development Environment

## Required Flutter Version
```bash
flutter --version
# Should be: Flutter 3.24.0
```

## Setup Instructions
1. Install Flutter SDK 3.24.0
2. Run `flutter pub get`
3. Start backend: `cd audit-uni-main && docker compose up`
4. Run app: `flutter run`

## Environment Consistency
- Flutter: 3.24.0 (specified in .flutter-version)
- Dart: Auto-managed by Flutter
- Backend: Containerized (consistent across environments)

## Alternative: Containerized Development
For teams preferring full containerization, see `docker/flutter.dockerfile` (optional)