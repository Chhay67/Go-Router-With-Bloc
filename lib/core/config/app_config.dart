enum FlavorEnum { staging, dev, production }

// flutter run --dart-define=ENABLE_LOGS=true
// flutter run -d chrome --web-port=8080 --dart-define=ENABLE_LOGS=true
// flutter build apk --dart-define=ENABLE_LOGS=true
//flutter build web --dart-define=ENABLE_LOGS=true
class AppConfig {
  AppConfig._({
    required this.flavor,
    required this.baseUrl,
  });

  final FlavorEnum flavor;
  final String baseUrl;

  static late AppConfig instance;

  // ✅ compile-time value from --dart-define
  static const bool enableLogs = bool.fromEnvironment('ENABLE_LOGS', defaultValue: false);

  bool get enableNetworkLogger {
    final allowedByFlavor = flavor == FlavorEnum.dev || flavor == FlavorEnum.staging;
    return allowedByFlavor && enableLogs;
  }

  static Future<void> init({required FlavorEnum flavor}) async {
    switch (flavor) {
      case FlavorEnum.dev:
        instance = AppConfig._(flavor: flavor, baseUrl: 'https://api-dev.example.com');
        break;
      case FlavorEnum.staging:
        instance = AppConfig._(flavor: flavor, baseUrl: 'https://api-stg.example.com');
        break;
      case FlavorEnum.production:
        instance = AppConfig._(flavor: flavor, baseUrl: 'https://api.example.com');
        break;
    }
  }
}
