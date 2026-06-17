# Getting Started

## Prerequisites

| Tool | Minimum version | Check |
|---|---|---|
| Flutter | 3.x (Dart SDK ^3.11.5) | `flutter --version` |
| Dart | 3.11.5 | `dart --version` |
| Android Studio / Xcode | Latest stable | — |
| Android SDK | API 21+ (minSdk) | Android Studio SDK Manager |
| Xcode | 14+ | macOS only |
| Git | Any recent | `git --version` |

Run `flutter doctor` to verify your environment before continuing.

---

## 1. Install dependencies

From the `app/` directory:

```bash
cd app
flutter pub get
```

---

## 2. Configure Firebase

### Android

`google-services.json` is already committed under `app/android/app/`. No extra step is needed for the development build.

### iOS / macOS

`GoogleService-Info.plist` is **gitignored** and must be added manually:

1. Open [Firebase Console](https://console.firebase.google.com) → project **ingesoft2-b0ef3**
2. Go to **Project Settings** → **Your apps** → select the iOS app
3. Download `GoogleService-Info.plist`
4. Place it at `app/ios/Runner/GoogleService-Info.plist` (and `app/macos/Runner/GoogleService-Info.plist` for macOS)

---

## 3. Configure the backend URL

The app resolves the backend URL automatically:

| Platform | Default URL |
|---|---|
| Android emulator | `http://10.0.2.2:3000/api/v1` |
| iOS simulator / macOS / Windows | `http://localhost:3000/api/v1` |
| Physical device or custom host | set via `--dart-define` |

To point at a specific host (e.g. a physical device or a remote server):

```bash
flutter run --dart-define=API_BASE_URL=http://192.168.1.100:3000/api/v1
```

Make sure the backend server is running and reachable before launching the app.

---

## 4. Run the app

**On a connected device or running emulator:**

```bash
cd app
flutter run
```

**Target a specific device:**

```bash
flutter devices          # list available devices
flutter run -d <device-id>
```

**Release build (Android APK):**

```bash
flutter build apk
```

---

## 5. Run tests and analysis

```bash
# All tests
flutter test

# Single test file
flutter test test/widget_test.dart

# Static analysis
flutter analyze

# Format code
dart format lib/
```

---

## 6. Get a Firebase ID Token for API testing

### Option A — from the running Flutter app

Add a temporary print in `auth_controller.dart` or any screen `initState`:

```dart
final token = await authController.requireIdToken();
print(token); // paste as Authorization: Bearer <token>
```

### Option B — Firebase REST API (email/password)

Replace `YOUR_WEB_API_KEY` with the value from Firebase Console → Project Settings → General → **Web API Key**.

```bash
curl -X POST \
  "https://identitytoolkit.googleapis.com/v1/accounts:signInWithPassword?key=YOUR_WEB_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"email":"test@example.com","password":"yourpassword","returnSecureToken":true}'
```

Copy the `idToken` from the response and use it as the `Authorization: Bearer` value when calling any protected backend endpoint.

---

*For architecture details see [Architecture](../architecture/architecture.md).*  
*For platform-specific notes see [App Modules](../app-modules/app-modules.md).*