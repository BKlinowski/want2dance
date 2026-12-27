# want2dance

Offline-first personal ballroom dance learning app built with **Flutter** and **Dart** for **Android** and **iOS**.

All data is stored locally on the device using **SQLite (Drift)**. Video recordings are copied into app-private storage so they remain available offline.

## Features

- **Choreo** — organize choreographies by category (`Standard` / `Łacina`) and dance style, arrange ordered step sequences via drag-and-drop (with duplicate steps supported), add rich-text notes (`flutter_quill`), and attach local video recordings for the entire routine.
- **Kroki (Steps)** — searchable catalog of ballroom figures pre-seeded with 258 ISTD International Standard and Latin steps (merged flat per dance), rich-text notes, and multiple local video attachments with in-app slow-motion playback (`0.25×` – `2.0×`) and custom video naming.
- **KTT** — monthly MultiSport check-in tracker with editable base price (`10–500 PLN`), automatic payable calculation (`max(0, base_price - check_ins * 10)`), manual paid/unpaid status locking, and monthly history.
- **Backup & Restore** — export and restore your data locally as a `.zip` archive (with or without attached videos) via the settings icon.

## Download (Android)

Grab the latest signed APK from [GitHub Releases](https://github.com/BKlinowski/want2dance/releases/latest).

## Tech Stack

- **Flutter / Dart** (`3.38.x` / `3.10.x`)
- **State management:** `flutter_riverpod`
- **Navigation:** `go_router` (`StatefulShellRoute.indexedStack`)
- **Local database:** `drift` (SQLite, schema v2 with `PRAGMA foreign_keys = ON`)
- **Rich-text editor:** `flutter_quill`
- **Media:** `image_picker`, `video_player`, `chewie`, `path_provider`
- **Backup:** `archive`, `file_picker`, `share_plus`
- **Typography:** bundled local **Lato** font

## Running Locally

```bash
flutter pub get
dart run build_runner build
flutter analyze
flutter test
flutter run
```
