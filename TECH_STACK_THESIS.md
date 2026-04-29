# Rozdział 4: Tech Stack

## 4.1 Wprowadzenie do architektury systemu

Aplikacja AudIT została zaprojektowana jako nowoczesne rozwiązanie mobilne wykorzystujące architekturę klient-serwer z wyraźnym podziałem na warstwy prezentacji, logiki biznesowej i danych. Wybór technologii był podyktowany wymaganiami funkcjonalnymi aplikacji mobilnej przeznaczonej do przeprowadzania audytów bezpieczeństwa informacji zgodnych ze standardem ISO 27001, jak również koniecznością zapewnienia wysokiej wydajności, bezpieczeństwa i skalowalności systemu.

Podstawowym założeniem projektowym było stworzenie aplikacji natywnie mobilnej, która mogłaby być uruchamiana na najpopularniejszych platformach mobilnych (Android i iOS) przy jednoczesnym zachowaniu możliwości rozszerzenia na platformy desktopowe (Windows, macOS) oraz webowe. Architektura została zaprojektowana z myślą o separacji odpowiedzialności między komponentami, co pozwala na niezależny rozwój poszczególnych warstw aplikacji.

## 4.2 Klient - Flutter Framework

### 4.2.1 Wybór technologii Flutter

Warstwa kliencka aplikacji AudIT została zaimplementowana przy użyciu frameworka Flutter w wersji 3.24.0, rozwijanego przez Google. Flutter to nowoczesny framework do tworzenia aplikacji wieloplatformowych, który wykorzystuje język programowania Dart w wersji 2.17.0+. Wybór tej technologii był podyktowany szeregiem kluczowych czynników:

**Specyfikacja techniczna Flutter:**
- Flutter SDK: 3.24.0
- Dart SDK: >=2.17.0 <4.0.0
- Minimalna wersja Flutter: >=1.17.0
- Target platforms: Android API 21+, iOS 11.0+, Windows 10+, macOS 10.14+

**Wieloplatformowość:** Flutter umożliwia tworzenie aplikacji na Android, iOS, Web, Windows, macOS i Linux z jednej bazy kodu, co znacząco redukuje koszty rozwoju i utrzymania aplikacji. Dla projektu aplikacji audytowej, gdzie kluczowe jest zapewnienie dostępności na różnych platformach mobilnych, ta cecha była decydująca.

**Wydajność:** Flutter kompiluje się do natywnego kodu maszynowego, co zapewnia wysoką wydajność aplikacji porównywalną z aplikacjami natywnymi. W kontekście aplikacji audytowej, gdzie użytkownicy mogą pracować z dużymi ilościami danych (pytania audytowe, załączniki, raporty), wydajność interfejsu użytkownika jest kluczowa.

**Hot Reload:** Funkcjonalność hot reload umożliwia natychmiastowe odświeżanie interfejsu podczas developmentu bez utraty stanu aplikacji, co znacząco przyspiesza proces tworzenia i testowania interfejsu użytkownika.

### 4.2.2 Architektura klienta

Aplikacja kliencka została zorganizowana zgodnie z wzorcem architektonicznym opartym na separacji warstw:

**Warstwa prezentacji (Screens):** Zawiera ekrany aplikacji takie jak `login_screen.dart`, `dashboard_screen.dart`, `new_audit_screen.dart`, `audits_in_progress_screen.dart`, `reports_screen.dart`, `profile_screen.dart` oraz `settings_screen.dart`. Każdy ekran implementuje konkretną funkcjonalność biznesową i zarządza stanem interfejsu użytkownika.

**Warstwa usług (Services):** Implementuje komunikację z backendem poprzez `api_service.dart`, który enkapsuluje logikę HTTP oraz zarządzanie tokenami autoryzacji. Usługi odpowiadają za transformację danych między formatami wykorzystywanymi przez interfejs użytkownika a API.

**Warstwa modeli (Models):** Definiuje struktury danych wykorzystywane w aplikacji, takie jak `audit.dart`, które mapują obiekty biznesowe na struktury danych używane przez Flutter.

### 4.2.3 System zarządzania stanem i motywem

Aplikacja implementuje zaawansowany system zarządzania motywem ciemnym/jasnym przy użyciu `SharedPreferences` do persystencji preferencji użytkownika. System został zaprojektowany z dwustopniowym podejściem:

- **Globalne zarządzanie motywem:** Dla głównych ekranów aplikacji, gdzie użytkownik może wybierać między motywem jasnym a ciemnym zgodnie z preferencjami
- **Wymuszone motywy dla konkretnych kontekstów:** Ekrany autoryzacji (logowanie, rejestracja, reset hasła) zawsze wykorzystują motyw jasny dla zapewnienia spójności z wytycznymi UX

### 4.2.4 Integracja z systemami mobilnymi

Flutter zapewnia bogate API do integracji z natywnymi funkcjonalnościami platform mobilnych:

**Bezpieczne przechowywanie danych:** Wykorzystanie `flutter_secure_storage` do szyfrowanego przechowywania tokenów autoryzacji i wrażliwych danych użytkownika, z wykorzystaniem Keychain na iOS i EncryptedSharedPreferences na Android.

**Komunikacja HTTP:** Implementacja bezpiecznej komunikacji z backendem poprzez bibliotekę `http`, z obsługą tokenów JWT i mechanizmów retry dla zwiększenia niezawodności.

**Internacjonalizacja:** Wsparcie dla różnych lokalizacji poprzez pakiet `intl` w wersji ^0.18.1, umożliwiające łatwe dodanie obsługi wielu języków w przyszłości.

### 4.2.5 Specyfikacja zależności i pakietów

Aplikacja wykorzystuje zestaw starannie dobranych pakietów Flutter, każdy spełniający konkretną funkcję:

**Podstawowe zależności:**
- `flutter`: Framework bazowy (SDK)
- `cupertino_icons` ^1.0.2: Ikony w stylu iOS dla spójności UI
- `http` ^0.13.5: Komunikacja HTTP z backendem API
- `intl` ^0.18.1: Wsparcie internacjonalizacji i formatowania dat
- `flutter_secure_storage` ^9.0.0: Bezpieczne przechowywanie wrażliwych danych
- `shared_preferences` ^2.2.2: Przechowywanie preferencji użytkownika

**Zależności deweloperskie:**
- `flutter_test`: Framework testowy (SDK)
- `flutter_lints` ^2.0.0: Statyczna analiza kodu i linting

**Konfiguracja platformy Android:**
- Namespace: `com.example.audit_application`
- Min SDK: zgodny z Flutter (API 21)
- Target SDK: najnowsza wersja
- Compile SDK: zarządzany przez Flutter
- Java compatibility: VERSION_11

## 4.3 Backend - FastAPI

### 4.3.1 Wybór technologii Python FastAPI

Warstwa serwerowa aplikacji została zaimplementowana przy użyciu frameworka FastAPI w najnowszej stabilnej wersji, w języku Python 3.11. FastAPI to nowoczesny, szybki framework webowy do budowania API, który łączy wydajność z łatwością rozwoju. Wybór tej technologii był podyktowany następującymi czynnikami:

**Specyfikacja techniczna backendu:**
- Python: 3.11-slim (obraz Docker)
- FastAPI: najnowsza stabilna wersja
- ASGI Server: Uvicorn z rozszerzeniami standard
- Baza danych: PostgreSQL 16 Alpine
- ORM: Natywne zapytania SQL z psycopg2-binary

**Kluczowe zależności Python:**
- `fastapi`: Framework webowy ASGI
- `uvicorn[standard]`: Serwer ASGI z pełnymi rozszerzeniami
- `psycopg2-binary`: Adapter PostgreSQL dla Python
- `python-dotenv`: Zarządzanie zmiennymi środowiskowymi
- `pyjwt`: Implementacja JSON Web Tokens
- `argon2-cffi`: Bezpieczne hashowanie haseł
- `pydantic[email]`: Walidacja danych z wsparciem email
- `python-multipart`: Obsługa form i file uploads

**Wydajność:** FastAPI jest jednym z najszybszych frameworków Pythona, porównywalnym z Node.js i Go, co jest kluczowe dla aplikacji obsługującej potencjalnie wielu użytkowników jednocześnie przeprowadzających audyty.

**Automatyczna dokumentacja API:** Framework automatycznie generuje dokumentację API zgodną ze standardami OpenAPI (Swagger), co znacząco ułatwia rozwój aplikacji klienckiej i integrację z systemami zewnętrznymi.

**Walidacja typów:** Wykorzystanie Python type hints do automatycznej walidacji danych wejściowych i wyjściowych, co redukuje ilość błędów i zwiększa bezpieczeństwo aplikacji.

**Asynchroniczność:** Natywne wsparcie dla programowania asynchronicznego, pozwalające na efektywne obsługiwanie wielu jednoczesnych połączeń, co jest kluczowe dla aplikacji audytowej gdzie użytkownicy mogą jednocześnie pracować nad różnymi audytami.

### 4.3.2 Architektura backendu

Backend został zorganizowany zgodnie z wzorcem architektonicznym opartym na routerach i usługach:

**Warstwa routingu (Routers):** Moduł `routers/audits.py` definiuje endpointy API odpowiedzialne za zarządzanie audytami, sekcjami audytów, elementami audytów oraz szablonami. Routing jest zorganizowany hierarchicznie, z szczególnym uwzględnieniem poprawnej kolejności definiowania endpointów aby uniknąć konfliktów (np. `/templates` przed `/{audit_id}`).

**Warstwa usług (Services):** Implementuje logikę biznesową aplikacji, separując ją od warstwy prezentacji. Usługi odpowiadają za operacje CRUD na audytach, zarządzanie szablonami ISO 27001, oraz implementację reguł biznesowych związanych z przeprowadzaniem audytów.

**Warstwa autoryzacji (Auth):** Implementuje mechanizmy JWT (JSON Web Tokens) dla bezpiecznej autoryzacji użytkowników, z podporą dla odświeżania tokenów i zarządzania sesjami.

**Warstwa schematów (Schemas):** Definiuje modele danych Pydantic wykorzystywane do walidacji i serializacji danych przesyłanych między klientem a serwerem.

### 4.3.3 Obsługa szablonów audytów

Szczególną cechą backendu jest zaawansowany system zarządzania szablonami audytów, w szczególności szablonem ISO 27001. System implementuje:

**Publiczne szablony:** Endpoint `/audits/templates` umożliwia dostęp do predefiniowanych szablonów audytów bez konieczności autoryzacji, co pozwala użytkownikom na przeglądanie dostępnych standardów przed rejestracją.

**Kopiowanie szablonów:** Mechanizm kopiowania kompletnych struktur szablonów (11 sekcji, 85 pytań dla ISO 27001) do nowych audytów użytkowników, z zachowaniem hierarchii sekcji i pytań audytowych.

**Elastyczność struktury:** Możliwość definiowania własnych szablonów audytów przez administratorów systemu, co pozwala na rozszerzenie aplikacji o dodatkowe standardy audytowe.

### 4.3.4 Konteneryzacja i deployment

Backend został zaprojektowany z myślą o konteneryzacji przy użyciu Docker:

**Dockerfile:** Zoptymalizowany obraz bazujący na `python:3.11-slim` z minimalnymi zależnościami, konfigurowany dla środowiska produkcyjnego z ustawieniami Unicode i buforowania.

**Zmienne środowiskowe:** Konfiguracja aplikacji poprzez zmienne środowiskowe umożliwia łatwe zarządzanie różnymi środowiskami (development, staging, production) bez konieczności modyfikacji kodu.

**Health checks:** Implementacja endpointów monitorowania zdrowia aplikacji dla systemów orkiestracji kontenerów.

### 4.3.5 Bezpieczeństwo i autentykacja

Backend implementuje zaawansowane mechanizmy bezpieczeństwa:

**JSON Web Tokens (JWT):** Wykorzystanie biblioteki `pyjwt` do generowania i weryfikacji tokenów dostępu oraz refresh tokenów, z konfigurowalnymi czasami wygaśnięcia.

**Hashowanie haseł:** Implementacja `argon2-cffi` - najnowocześniejszego algorytmu hashowania haseł, zwyciężcy Password Hashing Competition, zapewniającego ochronę przed atakami rainbow table i brute force.

**Walidacja danych:** Pydantic z rozszerzeniem email zapewnia automatyczną walidację wszystkich danych wejściowych, včetně sprawdzania formatów email i typów danych.

**CORS i middleware:** Konfiguracja Cross-Origin Resource Sharing dla bezpiecznej komunikacji między aplikacją mobilną a backendem.

### 4.3.6 Wydajność i skalowalność

**Asynchroniczne przetwarzanie:** Uvicorn z rozszerzeniami standard zapewnia pełne wsparcie dla asynchronicznego przetwarzania zapytań HTTP, wykorzystując Python asyncio.

**Connection pooling:** Psycopg2-binary z konfiguracją pool połączeń do bazy danych dla optymalnej wydajności.

**Monitoring i telemetria:** Możliwość integracji z systemami APM (Application Performance Monitoring) dla śledzenia wydajności w czasie rzeczywistym.

## 4.4 Baza danych - PostgreSQL

### 4.4.1 Wybór systemu zarządzania bazą danych

Jako system zarządzania bazą danych wybrano PostgreSQL w wersji 16 Alpine. PostgreSQL to zaawansowany, open-source obiektowo-relacyjny system bazy danych, który wyróżnia się wysoką niezawodnością, rozbudowanymi funkcjonalnościami i compliance z standardami SQL. Wybór ten był podyktowany następującymi czynnikami:

**Specyfikacja techniczna PostgreSQL:**
- Wersja: PostgreSQL 16 Alpine
- Obraz Docker: postgres:16-alpine
- Port: 5432 (mapowany na host)
- Encoding: UTF-8
- Collation: C.UTF-8
- Volume persistence: Tak (Docker volumes)

**Zgodność z ACID:** PostgreSQL zapewnia pełną zgodność z właściwościami ACID (Atomicity, Consistency, Isolation, Durability), co jest kluczowe dla aplikacji audytowej gdzie integralność danych jest priorytetem.

**Zaawansowane typy danych:** Wsparcie dla JSON, UUID, tablic i innych zaawansowanych typów danych, co pozwala na elastyczne modelowanie struktury audytów i ich elementów.

**Wydajność:** Zaawansowane mechanizmy indeksowania, optymalizator zapytań i wsparcie dla partycjonowania, co zapewnia wysoką wydajność nawet przy dużych ilościach danych audytowych.

**Bezpieczeństwo:** Rozbudowane mechanizmy autoryzacji na poziomie wierszy i kolumn, szyfrowanie danych oraz wsparcie dla SSL/TLS.

### 4.4.2 Model danych

Struktura bazy danych została zaprojektowana zgodnie z zasadami normalizacji i odzwierciedla domenę biznesową aplikacji audytowej:

**Tabela app_user:** Przechowuje dane użytkowników systemu z mechanizmami hashowania haseł i zarządzania sesjami.

**Tabela audit:** Centralna tabela przechowująca podstawowe informacje o audytach, włączając tytuł, opis, stan, daty rozpoczęcia i zakończenia, oraz powiązania z użytkownikami.

**Tabela audit_section:** Reprezentuje sekcje audytów (np. "Polityka bezpieczeństwa", "Zarządzanie dostępem" dla ISO 27001), umożliwiając hierarchiczną organizację pytań audytowych.

**Tabela audit_item:** Przechowuje poszczególne pytania/elementy audytowe z informacjami o statusie wypełnienia, komentarzach i ocenach.

**Tabela attachment:** Obsługuje załączniki do elementów audytowych, kluczowe dla dokumentowania dowodów w procesie audytowym.

### 4.4.3 Optymalizacja i indeksowanie

Baza danych została zoptymalizowana pod kątem charakterystycznych wzorców dostępu aplikacji audytowej:

**Indeksy funkcjonalne:** Specjalne indeksy na polach często używanych w filtrach (status audytu, daty, identyfikatory użytkowników).

**Klucze obce:** Pełna integralność referencyjna między tabelami zapewniająca spójność danych w kontekście relacji użytkownik-audit-sekcja-element.

**Partycjonowanie:** Możliwość partycjonowania dużych tabel audytów po datach dla zwiększenia wydajności w środowiskach produkcyjnych z dużą ilością historycznych danych.

### 4.4.4 Backup i disaster recovery

System implementuje mechanizmy zapewniające ciągłość działania:

**Volumeny Docker:** Persystentne przechowywanie danych poza kontenerami z automatycznym backup na poziomie systemu plików.

**Replikacja:** Możliwość konfiguracji master-slave replikacji dla środowisk wysokiej dostępności.

**Point-in-time recovery:** Wykorzystanie WAL (Write-Ahead Logging) PostgreSQL do odtwarzania stanu bazy danych z dowolnego momentu w czasie.

## 4.5 Środowiska wykonawcze i deployment

### 4.5.1 Środowisko Android

Aplikacja AudIT została przetestowana i zoptymalizowana dla systemu Android w wersjach od 5.0 (API level 21) wzwyż. Flutter kompiluje się do natywnego kodu ARM/x86, zapewniając wydajność porównywalną z aplikacjami natywnymi.

**Testowanie:** Aplikacja była testowana na fizycznych urządzeniach Android oraz emulatorach Android Studio, obejmując różne rozmiary ekranów (telefony, tablety) i wersje systemu.

**Optymalizacje Android:** Implementacja Android-specific optimizations takich jak wykorzystanie EncryptedSharedPreferences do bezpiecznego przechowywania danych oraz integracja z Android Keystore.

**Deployment Android:** Proces budowania dla Android wykorzystuje Gradle build system z możliwością generowania zarówno APK jak i Android App Bundle (AAB) dla dystrybucji przez Google Play Store.

### 4.5.2 Środowisko iOS

Wsparcie dla iOS obejmuje wersje od iOS 11.0 wzwyż, z pełną kompatybilnością z najnowszymi wersjami systemu Apple.

**Rozwój iOS:** Testowanie na symulatorach iOS oraz fizycznych urządzeniach iPhone i iPad z wykorzystaniem Xcode development environment.

**Bezpieczeństwo iOS:** Integracja z iOS Keychain Services do bezpiecznego przechowywania credentials oraz wykorzystanie iOS-specific security features.

**Deployment iOS:** Budowanie dla iOS wymaga środowiska macOS z Xcode, z możliwością dystrybucji przez App Store lub enterprise deployment.

### 4.5.3 Środowisko Windows

Flutter zapewnia natywne wsparcie dla Windows 10/11, umożliwiając uruchomienie aplikacji jako natywnej aplikacji desktopowej.

**Testowanie Windows:** Aplikacja była testowana na systemach Windows 10 i Windows 11, zarówno w architekturze x64 jak i ARM64.

**Integracja Windows:** Wykorzystanie Windows-specific APIs dla integracji z systemem operacyjnym, włączając native file dialogs i system notifications.

**Deployment Windows:** Możliwość tworzenia instalatorów MSI lub portable executables dla łatwej dystrybucji w środowiskach korporacyjnych.

### 4.5.4 Środowisko macOS

Wsparcie dla macOS 10.14 (Mojave) i nowszych wersji, z pełną kompatybilnością z procesorami Intel i Apple Silicon (M1/M2).

**Rozwój macOS:** Wykorzystanie Xcode dla natywnej kompilacji na macOS z pełnym wsparciem dla macOS-specific UI guidelines.

**Bezpieczeństwo macOS:** Integracja z macOS Keychain oraz wsparcie dla App Sandbox w przypadku dystrybucji przez Mac App Store.

**Deployment macOS:** Możliwość tworzenia standalone aplikacji .app oraz instalatorów PKG, z opcjonalnym code signing dla dystrybucji poza App Store.

### 4.5.5 Środowisko webowe (opcjonalne)

Chociaż AudIT jest przede wszystkim aplikacją mobilną, Flutter umożliwia również kompilację do Flutter Web:

**Ograniczenia Web:** Web version ma ograniczoną funkcjonalność w porównaniu do wersji mobilnych, szczególnie w zakresie bezpiecznego przechowywania danych i dostępu do natywnych funkcji urządzeń.

**Deployment Web:** Kompilacja do statycznych plików HTML/CSS/JavaScript z możliwością hostowania na dowolnym serwerze webowym lub CDN.

**Use case Web:** Wersja webowa może służyć jako preview lub dashboard do zarządzania audytami dla administratorów systemu.

### 4.5.6 Konteneryzacja środowiska backendowego

Backend aplikacji został w pełni skonteneryzowany przy użyciu Docker i Docker Compose:

**Development environment:** Kompletne środowisko rozwojowe uruchamiane jedną komendą `docker compose up`, obejmujące backend API (port 8080) i bazę danych PostgreSQL (port 5432).

**Production deployment:** Kontenery zoptymalizowane dla środowiska produkcyjnego z możliwością orkiestracji przy użyciu Kubernetes lub Docker Swarm.

**Skalowalność:** Architektura kontenerowa umożliwia horyzontalne skalowanie backendu poprzez replikację kontenerów API i implementację load balancingu.

**Monitoring:** Integracja z systemami monitorowania takimi jak Prometheus/Grafana dla śledzenia wydajności i zdrowia aplikacji w środowisku produkcyjnym.

### 4.5.7 Szczegółowa specyfikacja środowisk

**Środowisko development:**
- Host OS: Windows 11 (główne środowisko rozwojowe)
- Flutter: lokalnie zainstalowany SDK 3.24.0
- Backend: Docker containers (audit-api, audit-postgres)
- Network: 192.168.0.108:8080 (backend API endpoint)
- Database: localhost:5432 (PostgreSQL w kontenerze)

**Środowisko production (przykładowa konfiguracja):**
- Flutter mobile: APK/AAB dla Android, IPA dla iOS
- Backend: Kubernetes cluster lub Docker Swarm
- Database: Managed PostgreSQL (AWS RDS, Azure Database)
- Load balancer: Nginx lub cloud-native solutions
- SSL/TLS: Let's Encrypt lub certificates provider

### 4.5.8 Testowanie wieloplatformowe

**Środowiska testowe Flutter:**
- Android: Emulator API 21-34, fizyczne urządzenia Samsung, Google Pixel
- iOS: Simulator iOS 11.0-17.0, fizyczne urządzenia iPhone/iPad
- Windows: Native compilation x64/ARM64 na Windows 10/11
- macOS: Native compilation Intel/Apple Silicon na macOS 10.14+
- Web: Chrome, Firefox, Safari, Edge (ograniczona funkcjonalność)

**Metodologie testowania:**
- Unit testing: Flutter test framework
- Integration testing: Flutter integration tests
- UI testing: Flutter driver i platform-specific tools
- Performance testing: Flutter performance profiling
- Security testing: Static analysis i penetration testing

Podsumowując, aplikacja AudIT została zaprojektowana jako nowoczesne, wieloplatformowe rozwiązanie mobilne z naciskiem na bezpieczeństwo, wydajność i łatwość użytkowania. Wybrane technologie zapewniają solidną podstawę dla rozwoju aplikacji audytowej spełniającej wymagania profesjonalnych środowisk korporacyjnych, przy jednoczesnym zachowaniu elastyczności pozwalającej na przyszłe rozszerzenia funkcjonalności.