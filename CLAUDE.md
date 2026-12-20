# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

Flutter Android application for Inmobarco Real Estate Company. Android-only target. Primary markets: Colombian cities (Medellín metro area). All user-facing text is in Spanish.

## Common Commands

```bash
flutter pub get          # Install dependencies
flutter run              # Run app (select device)
flutter analyze          # Static analysis / linting
flutter test             # Run all tests
flutter test test/widget_test.dart  # Run specific test file
flutter build apk        # Build Android APK

dart run build_runner build --delete-conflicting-outputs  # Regenerate *.mocks.dart
```

Run `build_runner` after changing any class that a test mocks (`CacheService`,
`SyncService`, `WasiApiService`, `AppointmentRepository`, `NotificationService`).
Stale mocks still compile — they fail at runtime with `MissingStubError`.

## Architecture

The project follows Clean Architecture with these layers:

- **`lib/core/`** — Cross-cutting concerns: constants, services (global data singleton, notifications), and theme
- **`lib/data/`** — External communication: API clients, cache, auth, and sync services
- **`lib/domain/`** — Business models: `Apartment`, `Appointment`, `PropertyFilter`, `User`
- **`lib/ui/providers/`** — State (Provider/ChangeNotifier): `AuthProvider`, `PropertyProvider`, `AppointmentProvider`
- **`lib/ui/screens/`** — Screens navigated via bottom tabs in `HomeScreen`
- **`lib/ui/widgets/`** — Reusable UI components

## State Management

Uses the `provider` package with `ChangeNotifier`. The three main providers are registered at the root in `main.dart`:

- **`AuthProvider`** — Login/logout, JWT token, session persistence
- **`PropertyProvider`** — Property list with pagination (100/page), search debounce (350ms), filter persistence via SharedPreferences
- **`AppointmentProvider`** — Local-first CRUD; `SyncService` handles async server sync

## Dual API Integration

**WASI API** (`WasiApiService`) — Read-only property data from `https://api.wasi.co/v1`; uses an API token configured in `.env`.

**Custom Backend** (`ApiService`) — Appointment CRUD at `http://194.163.147.243:8080`. Login returns an `access_token` + `refresh_token` pair, kept in `TokenStorage` (`flutter_secure_storage`, with an in-memory copy). `AuthInterceptor` (a Dio `QueuedInterceptor`) attaches the access token and, on a 401 with `detail: token_expired`, calls `POST /auth/refresh` once and retries; queued requests whose token was already rotated just retry. Refresh and retries go through a separate Dio without the interceptor. `token_invalid` / `user_inactive` / a rejected refresh clear the tokens and fire `ApiService.onSessionEnded`, which `main.dart` wires to `endSession(expired: true)` (`lib/ui/session_flow.dart`) and the login screen. Never log login/refresh responses — they contain the tokens.

Credentials and API keys are stored in `assets/config/.env` (loaded via `flutter_dotenv`). Never hardcode secrets.

## Offline Sync (`SyncService`)

Singleton with three sync triggers:
1. **App startup** — immediate full sync
2. **Timer** — every 5 minutes
3. **Connectivity** — triggers on offline→online transition (via `connectivity_plus`)

Appointments use a local queue for offline mutations; the queue is compacted before each sync to avoid inconsistencies.

## Caching (`CacheService`)

- Properties: file-based JSON cache (via `path_provider`) with 6-hour expiration
- Appointments: SharedPreferences-based cache
- Auth session: user profile in `auth_session.json`; tokens only in `TokenStorage` (secure storage). Android auto-backup is disabled so a restore can't bring back a profile without its Keystore keys

## Local Database (Drift)

`AppDatabase` (`lib/data/local/`, file `inmobarco_local.sqlite`) holds the property inspections ("Inventarios"). Dates are stored as UTC ISO text (`build.yaml`). Schema v2 adds the per-section checklist; v3 replaces the utility meters with three service checks on the report (`has_water`, `has_energy`, `has_gas`). v5 adds the signoff (`docs/inspections/api_firma.md`): `inspection_signoffs` holds the signer (`InspectionSignerInput` normalizes and validates it) or the reason there is no signature; `inspection_signoff_files` holds the signature and the optional signer photo (JPEG, in `inspections/{report_id}/signoff/`), sent like photos and deleted on delivery; `inspection_consents` caches the consent text. "Enviar" needs a signoff (`InspectionError.notSignedOff`), and reopening drops it. After "Finalizar" the editor opens `InspectionSignoffScreen` (signer data, consent, `InspectionSignaturePadScreen`, optional front-camera photo, or the reason there is no signature); `InspectionProvider.signReport` / `markUnsigned` save it. `InspectionConsentService` caches the consent text (`GET /inspections/consent/current`), refreshed at startup, on login, when the network comes back while none is cached, and when the list opens; without a cached text the report cannot be signed. `listReportFiles` skips `signoff/`: opening the editor runs `cleanSignoffOrphans`, which deletes signoff files no saved signoff uses (never while `signReport` runs). The stage `unsigned` ("Falta firma") replaces "Listo para enviar" until there is a signoff. Location is not captured (lat/lng stay null). PDF (`docs/inspections/api_pdf.md`): the server builds it after `submit`; `InspectionPdfService` reads `GET /inspections/{id}/pdf` (polls while `pending`/`generating`), downloads it from R2 with its own Dio (never the token) into `<cache>/inspection_pdf/` (one file at a time, cleared on logout) and `ui/widgets/inspection_pdf.dart` shares or opens it. The "PDF" button shows on delivered reports for 10 days after `synced_at` (`InspectionPdfService.availableFor`); after that the office has it (403 `officeOnly`). Never log the PDF URLs either. Up to 150 photos per report. The item catalog, shot slots, services and API limits live in `core/constants/inspection_checklist.dart` (slugs are sent to the server: never rename or reuse one, bump `kChecklistVersion` instead). `InspectionValidation` (`inspection_snapshot.dart`) is the single source of what "Finalizar" requires; `completeReport` throws `InspectionError.incomplete` with it. Field names and limits follow `docs/inspections/api_sincronizacion.md`. Sync (stage 4): schema v4 keeps the send state. `sync_status` is one of `local`, `queued` ("Enviar" tapped), `receiving`, `submitted` or `withdrawn`, with attempts and the last error. Each photo has an `upload_status` of `local` or `confirmed`. `InspectionPayload` builds the `PUT` body. `InspectionApiService` wraps the four endpoints with typed errors. `InspectionUploader` PUTs the raw bytes to R2 with its own Dio, never with the token. `InspectionSender` runs one send: PUT, batches of 20, confirm, submit, and deleting the photos once delivered. `InspectionSendProvider` owns the queue. It sends on "Enviar" right away, and retries on its own at startup, when the session loads, when the network comes back and every 5 min in the foreground, with backoff (`retryDelays`). It sends only for the session's advisor. Errors that retrying won't fix take the report out of the queue (`local` plus `sync_error`). The UI shows each report's stage (`InspectionSendStage`, `ui/widgets/inspection_send_status.dart`) and a per-photo progress bar while it sends; photos of a delivered report show an "En el servidor" placeholder. Mobile data is allowed. Never log the signed R2 URLs. "Salir" warns first if the advisor has inventories that have not been delivered. The app is in production, so every schema change bumps `schemaVersion`, runs `dart run drift_dev make-migrations` (saves `drift_schemas/` and regenerates `test/drift/`), and adds a step-by-step migration with its test. `drift` is pinned to match `drift_dev` 2.34.0, the newest the current Flutter SDK's analyzer allows. Photos live in `<documents>/inspections/{report_id}/{media_id}.jpg`; only relative paths go in the DB. Photos from the in-app camera (`camera`) are first moved to `inspections/{report_id}/incoming/` (data in the file name, see `PendingShot`) and compressed one at a time by the queue in `InspectionProvider`; `resumePending` picks them up after a crash. A voluntary logout deletes the advisor's inspections and files; an expired session keeps them. Free space is read through the `com.inmobarco.app/storage` channel (`StatFs`, no permission).

## Navigation

`HomeScreen` owns a bottom `NavigationBar` with two tabs: Properties and Calendar. There is no named route system — screens are navigated using `Navigator.push()` directly. Authentication state determines which tabs render.

## Key Constants (`core/constants/app_constants.dart`)

- Allowed cities: Envigado, Medellín, Sabaneta, La Estrella, Itagüí, Bello
- API timeouts: 10s connect/send, 15s receive (standard); 120s send for webhooks
- Pagination: 100 items/page, load-more triggers at 200px scroll threshold
- Primary color: `#1B99D3`

## Localization

All date formatting uses `es_ES` locale via the `intl` package. Timezone is `America/Bogota`.

## Build Scripts

- `build_android.bat` — Android release build
