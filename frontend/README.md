# Respira — Frontend

**Flutter** mobile app for **Respira**, a pediatric respiratory health assistant. It shows live air‑quality data (AQI, PM2.5, PM10, CO, O₃), maps nearby hospitals and clinics, runs the AI symptom‑triage chat, and tracks consultation history across multiple child profiles under one parent account.

Identity is handled by **Firebase Authentication**; all application data comes from the [main backend](../backend/main/readme.md).

---

## Documentation

| Document | Description |
|---|---|
| [Getting Started](docs/setup/getting-started.md) | Environment setup, dependencies, Firebase config, and running the app |
| [Architecture](docs/architecture/architecture.md) | Hybrid auth flow, MVVM pattern, folder structure, and design tokens |
| [App Modules](docs/app-modules/app-modules.md) | Per‑platform build notes (Android, iOS, macOS, Web, Windows) |

---

## Quick start

```bash
cd app
flutter pub get
flutter run
```

Run `flutter doctor` first to verify your toolchain. See [Getting Started](docs/setup/getting-started.md) for Firebase configuration and platform prerequisites.

---

## Commands

All commands run from `app/`:

| Command | Description |
|---|---|
| `flutter run` | Run on a connected device or emulator |
| `flutter test` | Run the test suite |
| `flutter analyze` | Static analysis / lint |
| `dart format lib/` | Format Dart sources |
| `flutter build apk` | Build the Android APK |
