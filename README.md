# want2dance

Offline-first personal ballroom dance learning app built with **Flutter** and **Dart**, targeting **Android** and **iOS**.

All data is stored locally on the device using **SQLite (Drift)**. Attached videos are copied into app-private storage (`ApplicationSupport/videos/`) with relative paths and metadata persisted in SQLite.

## Features

1. **Choreo**
   - Hierarchy: `DanceCategory` (`Standard` / `Łacina`) → `DanceStyle` (5 dances each) → choreographies → ordered sequence of steps.
   - Create, rename, delete, and drag-and-drop reorder choreographies (`sort_order`).
   - Build ordered sequences from the shared step catalog (drag-and-drop reorder, duplicate steps allowed, strictly scoped to the choreography's dance style).
   - Tap any step tile to open its details in the **Kroki** section.
2. **Kroki (Steps)**
   - Shared catalog organized by category and dance style (`Standard`: Walc wiedeński, Walc angielski, Tango, Quickstep, Foxtrot; `Łacina`: Cha-cha, Samba, Jive, Rumba, Paso doble).
   - Case-insensitive offline search (including Polish diacritics).
   - Rich-text notes powered by **`flutter_quill`** (Quill Delta JSON + trimmed plain-text mirror for search).
   - Multiple local video attachments per step selected from the gallery (`image_picker`), copied to private app storage, and played inside the app using **`video_player` + `chewie`** with pause/resume, scrubbing, fullscreen, and slow-motion playback speeds (`0.25x` – `2.0x`).
   - Deleting a step shows a confirmation dialog listing affected choreographies and occurrence counts, then cascades removal in SQLite and deletes physical video files after commit.
3. **KTT (MultiSport Tracker)**
   - Editable integer base monthly price (`10`–`500 PLN`) that carries forward to subsequent months without altering history.
   - Manual check-in counter (`>= 0`); each check-in subtracts `10 PLN`.
   - Formula: `amount_payable = max(0, base_price_pln - check_ins * 10)`.
   - Manual paid/unpaid toggle per calendar month (`YYYY-MM`). While marked paid, edits to that month are locked until the status is explicitly undone.
   - Persistent scrollable history of all months.

## Architecture

Feature-first layout using **`flutter_riverpod`** (no codegen), **`go_router`** (`StatefulShellRoute.indexedStack`), and **`drift`**:

```text
lib/
├── main.dart
├── core/
│   ├── database/          # Drift tables, AppDatabase, migrations, seed loader
│   ├── media/             # VideoStorageService (copy, resolve, delete, orphan cleanup)
│   ├── models/            # DanceCategory and DanceStyle enums
│   ├── providers.dart     # Riverpod DI providers (DB, media service, repositories)
│   ├── router/            # go_router routes and navigation shell wiring
│   ├── theme/             # Dark Material 3 theme using bundled Lato font
│   └── widgets/           # MainShell, StyleCard, DanceStyleListScreen, dialogs, empty state
└── features/
    ├── choreo/            # data/, state/, presentation/
    ├── steps/             # data/, state/, presentation/ (incl. StepVideoPlayer)
    └── ktt/               # data/, state/, presentation/
```

## Database & Migrations

- Engine: SQLite via **Drift** (`PRAGMA foreign_keys = ON`), database file stored in the platform's application support directory (`want2dance`).
- Current `schemaVersion`: `1`.
- Tables: `dance_steps`, `step_videos`, `choreographies`, `choreography_steps` (own `id` PK to allow duplicate steps), `ktt_months` (`CHECK` constraints for `base_price_pln` `10..500` and `check_ins >= 0`), `app_settings`.
- Both `category` (`DanceCategory`) and `dance_style` (`DanceStyle`) are stored via Drift `textEnum<...>()`.
- Pre-seeded step catalog lives in `lib/core/database/seed_steps.dart` (curated ISTD International Standard & Latin figures merged flat per dance, seeded once via `app_settings` flag `initial_steps_seeded_v1` so deleted seeded steps are never re-inserted).

Regenerate Drift code after modifying `tables.dart` or `app_database.dart`:

```bash
dart run build_runner build
```

## Development

Requirements: Flutter `3.38.x` / Dart `3.10.x`.

```bash
flutter pub get
dart run build_runner build
dart format lib test
flutter analyze
flutter test
```

## Build

```bash
flutter build apk --debug
flutter build ios --no-codesign
```

## CI/CD & Android Releases

- **App ID (Android & iOS):** `pl.bklinowski.wantodance` (`RunnerTests`: `pl.bklinowski.wantodance.RunnerTests`).
- **CI (`.github/workflows/ci.yml`):** runs `dart format` check, `flutter analyze`, `flutter test`, and `flutter build apk --debug` on every push and pull request to `dev` and `main`.
- **Android Release (`.github/workflows/release-android.yml`):** triggered by pushing a `v*` tag (e.g. `v1.0.0`, or pre-release `v1.0.0-beta.1`) or manually via `workflow_dispatch`. Publishes a single signed universal APK (`want2dance-<tag>.apk`) to GitHub Releases with auto-generated notes.

### One-time Android signing setup

Generate a release keystore **outside the repository** and keep a safe backup:

```bash
keytool -genkey -v -keystore ~/want2dance-upload-keystore.jks \
  -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

Encode it to base64 and copy it (do not commit it):

```bash
base64 -i ~/want2dance-upload-keystore.jks | pbcopy
```

Add these 4 repository secrets under **GitHub → Settings → Secrets and variables → Actions**:
- `ANDROID_KEYSTORE_BASE64` — base64-encoded keystore
- `ANDROID_KEYSTORE_PASSWORD` — keystore password
- `ANDROID_KEY_ALIAS` — key alias (e.g. `upload`)
- `ANDROID_KEY_PASSWORD` — key password

For local signed builds, create `android/key.properties` (already ignored by Git):

```properties
storeFile=/absolute/path/to/want2dance-upload-keystore.jks
storePassword=YOUR_STORE_PASSWORD
keyAlias=upload
keyPassword=YOUR_KEY_PASSWORD
```

To publish a release: bump `version:` in `pubspec.yaml`, commit, then push a tag:

```bash
git tag v1.0.0
git push origin v1.0.0
```

## Offline & Platform Configuration

- **Typography:** Lato `.ttf` files are bundled locally under `assets/fonts/` (`google_fonts` removed so no runtime network requests occur).
- **Android:** `android:allowBackup="false"` prevents oversized video files from overflowing Auto Backup.
- **iOS:** `platform :ios, '13.0'` in `ios/Podfile` and `NSPhotoLibraryUsageDescription` in `ios/Runner/Info.plist`.
- **Language:** Source code, identifiers, comments, and technical documentation are in English; UI copy is in Polish (step names remain untranslated).

## Outstanding Items

- Optionally add iOS `isExcludedFromBackup` native flag for the `videos/` directory if iCloud backup exclusion is desired.
