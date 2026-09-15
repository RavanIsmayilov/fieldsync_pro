# FieldSync Pro

FieldSync Pro is an offline-first field service management application for technicians who manage work orders, checklists, evidence photos, customer signatures, and scheduling while working in areas with unstable or unavailable internet connectivity.

The application is designed so that a technician can start their day fully offline, complete an entire shift of work orders, capture evidence and signatures, and have everything synchronize automatically — or manually — once connectivity returns.

## Product overview

A technician using FieldSync Pro can:

- View today's, upcoming, and completed work orders, with search, filtering, and sorting by schedule, urgency, or distance.
- Walk a work order through its full lifecycle — assigned, travelling, arrived, in progress, paused, completed, or cancelled — with a state machine that rejects invalid transitions.
- Complete structured checklists (boolean, text, numeric, single choice, multiple choice, and photo-required items) with offline autosave.
- Capture evidence photos and documents with captions, compression, and location metadata.
- Collect a customer's signature on-device, with consent confirmation.
- Track travel, work, and break time per work order.
- View work orders and customer locations on an OpenStreetMap-based map.
- Monitor synchronization status from a dedicated Sync Center: pending operations, failures, conflicts, and manual retry.
- Resolve sync conflicts explicitly, per field, with a clear choice between the local and server version.
- Work entirely from local data when a backend is not configured, using a realistic demo dataset.

## Architecture

The codebase follows a feature-first clean architecture:

```
lib/
  app/                    Application shell, splash/session bootstrap
  core/
    database/             Drift schema, DAOs, migrations, demo data seeding
    networking/            Dio client, interceptors, API configuration, failure mapping
    sync/                  Sync engine, queue, conflict resolution, background scheduling
    security/               Secure token storage, biometric authentication
    routing/                GoRouter configuration and adaptive app shell
    theme/                  Design tokens, typography, Material 3 theme
    errors/                 Typed failures
    permissions/            Permission rationale and request handling
    location/               Geolocation service and providers
    widgets/                Shared, reusable UI components
    utilities/              Formatting, validation, result type, id generation
  features/
    authentication/        Login, demo login, biometric unlock, session restore
    dashboard/              Daily overview, active job, quick actions
    work_orders/             Work order list, detail, state transitions, time tracking, notes
    checklists/              Checklist rendering and response capture
    evidence/                 Photo/document capture, compression, upload state
    signature/                Signature canvas and persistence
    map/                       OpenStreetMap work order map
    customers/                 Customer directory and detail
    notifications/            In-app notification feed
    sync_center/               Sync status, failed operations, conflict resolution
    profile/                    Technician profile
    settings/                    Theme, locale, biometrics, background sync, demo reset
```

Within each feature, code is organized into `domain` (entities, repository interfaces, business rules), `data` (repository implementations, local/remote data sources, mappers), `application` (Riverpod providers and controllers), and `presentation` (screens and widgets) layers — with layers omitted where they would be purely ceremonial.

### State management and dependency injection

Riverpod is used throughout for both state management and dependency injection. Repositories are exposed as `Provider`s behind abstract interfaces, screens depend on those interfaces rather than concrete implementations, and there is no service locator or global mutable state.

### Local-first data layer

Drift (built on SQLite) is the single source of truth for all data on the device. Every syncable table carries sync metadata: a per-record `syncStatus`, `localRevision` and `serverRevision` counters, `lastModifiedAt` / `lastSyncedAt` timestamps, and a soft-delete (`isDeleted`) flag used as a tombstone for offline deletions.

### Synchronization model

Mutations are never sent directly to the network. Instead, every create, update, or delete is written to Drift immediately and enqueued as a durable operation with a client-generated idempotency key. A `SyncEngine` drains this queue — respecting connectivity, exponential backoff with jitter on failure, and per-operation retry limits — against a `RemoteSyncAdapter`. Two adapters are provided:

- A **demo adapter** that simulates a remote server in memory, including deterministic conflict scenarios, when no backend is configured.
- A **REST adapter** built on Dio, used once `DEMO_MODE=false` and `API_BASE_URL` point at a real backend.

The queue survives app restarts because it lives in Drift like everything else, and idempotency keys prevent an operation from being double-applied if a retry races a slow response.

### Conflict resolution

When the sync engine detects that a field was modified both locally and on the server since the last sync, it is resolved according to field ownership:

- Dispatcher-owned fields (status, priority, assignment, schedule) default to **server-wins**, since the technician cannot see conflicting dispatch decisions made elsewhere.
- Technician-authored content (notes, checklist responses, evidence captions, time entries, signatures) defaults to **local-wins**, since the technician's on-site record is authoritative for what actually happened.
- Any field that was genuinely touched by both sides in the same sync window is routed to **manual merge** regardless of its default, and surfaced in the Sync Center for the technician to resolve explicitly.

Each work order can override its default strategy from its detail screen, for cases where a dispatcher and technician have agreed on a different resolution policy for that job.

### Work order state machine

Work orders move through an explicit, validated state machine (`assigned → travelling → arrived → inProgress → {paused, completed}`, with `paused` returning to either `travelling` or `inProgress`). Completion is blocked, with a clear explanation, unless all required checklist items are complete, required evidence has been attached, a customer signature has been captured where required, and no timer is left running.

## Technology

- Flutter (stable channel) with sound null safety
- Material 3 with a custom design system (typography scale, spacing system, semantic color palette)
- Riverpod for state management and dependency injection
- GoRouter for declarative, adaptive navigation
- Drift over SQLite for local persistence
- Dio for networking, with a centrally configured client and typed failure mapping
- Freezed and json_serializable for immutable models and serialization
- flutter_secure_storage and local_auth for credential storage and biometric unlock
- connectivity_plus for network state
- workmanager for best-effort background sync (Android periodic work, iOS BGTaskScheduler-backed); the app never depends on background execution firing reliably, since manual and foreground sync are always available and prioritized
- geolocator and flutter_map (OpenStreetMap tiles) for location and mapping
- image_picker, camera, file_picker, flutter_image_compress, and signature for evidence and signature capture
- cached_network_image for remote thumbnails once evidence has been uploaded

## Visual design

The interface uses deep navy/slate surfaces with a blue primary accent, and consistent semantic colors for success (emerald), warning (amber), and urgent/error (red) states. Urgent items are never communicated by color alone — they always pair color with an icon and a text label. Layouts are responsive at a 600dp breakpoint: phones get a bottom `NavigationBar`, tablets get a `NavigationRail` with wider, intentional layouts rather than a stretched single column. All interactive targets meet the 48dp minimum touch size, text scaling is respected, and screens provide explicit loading, empty, and error states rather than silently showing nothing.

## Offline and demo mode

With no backend configured, `DEMO_MODE=true` (the default) keeps the app fully functional: a realistic seed dataset of technicians, customers, and work orders across every status and priority is generated on first launch, including checklist items of every response type, an evidence item with a failed upload, a pending time entry, and a pre-seeded sync conflict — so every screen, including the Sync Center and conflict resolution flow, is meaningfully populated without a network connection. Demo data can be erased and regenerated at any time from Settings.

When `DEMO_MODE=false`, the app talks to the REST API configured via `API_BASE_URL` instead, and no network activity is ever simulated as successful.

## Localization

The app ships with English (`en`) and Azerbaijani (`az`) as its two supported locales, using Flutter's standard ARB-based `gen-l10n` pipeline (`lib/l10n/arb/app_en.arb`, `lib/l10n/arb/app_az.arb`). The pipeline is structured so additional locales can be added by dropping in a new ARB file and adding it to `l10n.yaml`.

## Getting started

### Prerequisites

- Flutter SDK (stable channel) matching the constraint in `pubspec.yaml`
- A configured Android and/or iOS toolchain

### Setup

```bash
cp .env.example .env
flutter pub get
dart run build_runner build --delete-conflicting-outputs
```

`.env` controls whether the app runs in demo mode and, when it doesn't, where it looks for a backend:

```
API_BASE_URL=https://api.fieldsync.example.com/v1
API_TIMEOUT_MS=15000
DEMO_MODE=true
ENABLE_BACKGROUND_SYNC=true
```

### Running

```bash
flutter run
```

### Code generation

This project relies on code generation for Drift tables/DAOs, Freezed models, and json_serializable. After pulling changes that touch any `@freezed`, `@JsonSerializable`, or `@DriftDatabase`/`@DriftAccessor` annotated file, regenerate with:

```bash
dart run build_runner build --delete-conflicting-outputs
```

## Screenshots

_Add screenshots to `docs/screenshots/` and reference them here once available, for example:_

```
docs/screenshots/dashboard.png
docs/screenshots/work-order-detail.png
docs/screenshots/sync-center.png
```

## Project structure conventions

- Business logic lives in `domain` and `application` layers; widgets stay focused on presentation.
- Repositories are accessed through interfaces; concrete implementations are swapped via Riverpod providers, not constructed inline in widgets.
- All local persistence goes through Drift; no feature talks to SQLite directly.
- All outbound mutations go through the sync queue; no feature calls the network directly for a write.
