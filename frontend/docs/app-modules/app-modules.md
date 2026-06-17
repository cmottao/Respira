# App Modules

## Platform Notes

### Android

- **Bundle ID:** `com.unal.pedia`, set in `build.gradle.kts` (`namespace` and `applicationId`) and the Kotlin source lives under `kotlin/com/unal/pedia/`.
- **Permissions declared in `AndroidManifest.xml`:** `ACCESS_FINE_LOCATION` and `ACCESS_COARSE_LOCATION` for the map module (geolocator), `READ_MEDIA_IMAGES` for the profile photo picker (API 33+), and `READ_EXTERNAL_STORAGE` with `maxSdkVersion="32"` for legacy media access on API ≤ 32.
- **Google Services:** `google-services.json` is committed under `android/app/` and the `com.google.gms.google-services` Gradle plugin is applied.
- **Backend URL:** `ApiConfig` defaults to `10.0.2.2:3000` on Android, which is the emulator loopback to the host machine.
- **Signing:** the release build currently signs with the debug key (`signingConfigs.debug`), so a real signing config must be added before publishing.

### iOS

- **Bundle ID:** `com.unal.pedia`, set in all three build configurations (Debug, Profile, Release) inside `project.pbxproj`.
- **Development Team:** `26H5PSC634`, set in Xcode project settings and required for code signing on a real device.
- **Entitlements (`Runner/Runner.entitlements`):** declares `keychain-access-groups` for `$(AppIdentifierPrefix)com.unal.pedia`, which was the fix for the keychain-access crash that appeared when Firebase Auth tried to persist credentials on device.
- **Google Sign-In:** `Info.plist` contains `GIDClientID` and a `CFBundleURLSchemes` entry (`com.googleusercontent.apps.324893784099-…`) for the OAuth redirect.
- **Permissions in `Info.plist`:** `NSLocationWhenInUseUsageDescription` and `NSLocationAlwaysAndWhenInUseUsageDescription` for the map module, and also `NSPhotoLibraryUsageDescription` for the profile photo picker.
- **Local networking:** `NSAppTransportSecurity → NSAllowsLocalNetworking: true` allows HTTP calls to `localhost` for the backend dev server.
- **`GoogleService-Info.plist`** is gitignored and must be added manually before building.

### macOS

- **Bundle ID:** resolved via `$(PRODUCT_BUNDLE_IDENTIFIER)`, inheriting from the Xcode project and matching `com.unal.pedia` after the team was set.
- **Development Team:** `26H5PSC634`, set with `CODE_SIGN_IDENTITY[sdk=macosx*] = "Apple Development"` across all three configurations.
- **Entitlements:** `DebugProfile.entitlements` has sandbox **disabled** (`com.apple.security.app-sandbox: false`), JIT allowed, outbound network access, location, and `keychain-access-groups` for `com.unal.pedia`, where the sandbox was disabled to fix keychain errors during development. `Release.entitlements` has sandbox **enabled** with outbound network, location, and `keychain-access-groups`, and must remain sandboxed for App Store/notarisation.
- **Google Sign-In:** `Info.plist` contains `GIDClientID` and `CFBundleURLSchemes`, using the same OAuth client as iOS (`324893784099-…`).
- **Permissions in `Info.plist`:** `NSLocationUsageDescription` and `NSLocationWhenInUseUsageDescription` for the map module.
- **Local networking:** `NSAllowsLocalNetworking: true`, same as iOS, permits HTTP to `localhost`.
- **SwiftPM package reference:** updated from `FlutterGeneratedPluginSwiftPackage` to `Flutter/ephemeral/Packages/FlutterGeneratedPluginSwiftPackage`, which fixed a path mismatch that prevented the macOS build from resolving Flutter plugins.

### Web

- Web is not a primary target; no web-specific configuration files (`web/index.html`, Firebase web config) have been committed.
- `kIsWeb` is imported in `auth_service.dart` to guard the Google Sign-In flow, where on web it uses `signInWithPopup`/`signInWithRedirect` but on native platforms it delegates to the `google_sign_in` package.
- `flutter_map`, `geolocator`, and `image_picker` all have web implementations in their packages, but browser permissions (geolocation, file input) must be handled separately if web support is added.

### Windows

- **Binary name:** `app`, set in `windows/CMakeLists.txt` (`set(BINARY_NAME "app")`), and should be renamed to `respira` before shipping.
- **Registered plugins** (`windows/flutter/generated_plugins.cmake`): `firebase_auth`, `firebase_core`, `geolocator_windows`, `file_selector_windows`, and the FFI plugin `jni`, all auto-generated and not to be edited manually.
- **DPI awareness:** the app manifest (`runner.exe.manifest`) declares `PerMonitorV2` DPI awareness and targets Windows 10/11 only.
- **Google Sign-In:** the `google_sign_in` package has no Windows implementation, and the `kIsWeb` guard in `auth_service.dart` only covers web, so a Windows-specific fallback (email/password only, or a webview-based OAuth flow) must be handled before enabling Google Sign-In on this platform.
- **Image picker:** `image_picker` on Windows uses `file_selector_windows` under the hood (included in the generated plugins), so profile photo picking should work but camera capture is not supported.
- **Backend URL:** `ApiConfig` falls back to `localhost:3000` on non-Android platforms, which works for Windows dev as-is.
- **Firebase config:** there is no `google-services` equivalent for Windows desktop, but Firebase Auth works via the FlutterFire C++ SDK bundled with the plugin, and the project must be registered in the Firebase console for the Windows app if it isn't already.
