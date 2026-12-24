import 'package:flutter/foundation.dart';

/// Application-wide configuration values.
class AppConfig {
  AppConfig._();

  static const String _definedBaseUrl = String.fromEnvironment('API_BASE_URL');

  /// Base URL for the FishPro (`fco-b`) REST API.
  ///
  /// Defaults to `http://10.0.2.2:8000/api` on Android emulator and
  /// `http://127.0.0.1:8000/api` on Linux/macOS/Windows/iOS/Web.
  ///
  /// Override at build/run time with:
  /// `flutter run --dart-define=API_BASE_URL=https://api.fishpro.id/api`
  static String get apiBaseUrl {
    if (_definedBaseUrl.isNotEmpty) return _definedBaseUrl;
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000/api';
    }
    return 'http://127.0.0.1:8000/api';
  }

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 20);
}
