import 'package:flutter/foundation.dart' show kIsWeb;

// dart:io is unavailable on web; guard all Platform usage behind kIsWeb checks.
import 'dart:io' show Platform;

/// Shared API configuration. Resolves a platform-aware base URL so any feature
/// can build request URIs against the same backend.
///
/// On the Android emulator the host machine is reachable at `10.0.2.2`; on iOS
/// simulators and desktop it is `localhost`. For physical devices or other
/// environments, override with `--dart-define=API_BASE_URL=http://<host>:3000/api/v1`.
class ApiConfig {
  static const String _override = String.fromEnvironment('API_BASE_URL');

  /// Web OAuth client ID used as Google Sign-In's `serverClientId`. Required on
  /// Android and web so the native picker returns a Firebase-usable ID token.
  /// Defaults to the Web client from the Firebase project (ingesoft2-b0ef3).
  /// Override per-build with `--dart-define=GOOGLE_SERVER_CLIENT_ID=<id>`.
  static const String googleServerClientId = String.fromEnvironment(
    'GOOGLE_SERVER_CLIENT_ID',
    defaultValue:
        '324893784099-c2m354gjib80dkvpv4ra2af86f7mvif8.apps.googleusercontent.com',
  );

  static String get baseUrl {
    if (_override.isNotEmpty) return _override;
    if (kIsWeb) return 'http://localhost:3000/api/v1';
    final host = Platform.isAndroid ? '10.0.2.2' : 'localhost';
    return 'http://$host:3000/api/v1';
  }

  static Uri get signin => Uri.parse('$baseUrl/auth/signin');
  static Uri get signup => Uri.parse('$baseUrl/auth/signup');
  static Uri get weather => Uri.parse('$baseUrl/weather/current');
  static Uri get conditions => Uri.parse('$baseUrl/conditions');
  static Uri get children => Uri.parse('$baseUrl/children');
  static Uri child(String id) => Uri.parse('$baseUrl/children/$id');
  static Uri get consultations => Uri.parse('$baseUrl/consultations');
  static Uri consultation(String id) => Uri.parse('$baseUrl/consultations/$id');
  static Uri get chatbotMessage =>
      Uri.parse('$baseUrl/chatbot/conversation/message');

  static Uri placesNearby({
    required double lat,
    required double lon,
    required String keyword,
    int radiusMeters = 500,
  }) =>
      Uri.parse(
        '$baseUrl/places/nearby?lat=$lat&lon=$lon&keyword=$keyword&radius=$radiusMeters',
      );
}
