/// Application-wide configuration values.
class AppConfig {
  AppConfig._();

  /// Base URL for the FishPro (`fco-b`) REST API.
  ///
  /// Override at build/run time with:
  /// `flutter run --dart-define=API_BASE_URL=https://api.fishpro.id/api`
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8000/api',
  );

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 20);
}
