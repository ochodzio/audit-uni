# Production Deployment Pipeline

## Mobile App (Primary target)
```yaml
# .github/workflows/deploy.yml
build_android:
  runs-on: ubuntu-latest
  container: 
    image: cirrusci/flutter:3.24.0
  steps:
    - uses: actions/checkout@v3
    - run: flutter pub get
    - run: flutter build apk --release
    - run: flutter build appbundle --release
```

## Web App (Optional secondary target)
```yaml
build_web:
  runs-on: ubuntu-latest
  container:
    image: cirrusci/flutter:3.24.0
  steps:
    - uses: actions/checkout@v3
    - run: flutter pub get
    - run: flutter build web --release
    - name: Build Docker image
      run: |
        cat > Dockerfile << EOF
        FROM nginx:alpine
        COPY build/web /usr/share/nginx/html
        EXPOSE 80
        EOF
        docker build -t audit-app-web .
```

## Backend (Already containerized)
- ✅ Development: `docker compose up`
- ✅ Production: Same containers, different config