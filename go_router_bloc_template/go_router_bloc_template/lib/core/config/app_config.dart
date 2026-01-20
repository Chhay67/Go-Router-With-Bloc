enum FlavorEnum {
  staging,
  dev,
  production,
}

class AppConfig {
  AppConfig._({
    required this.flavor,
    required this.baseUrl,
  });

  final FlavorEnum flavor;
  final String baseUrl;

  static late AppConfig instance;

  /// Enable/disable logs with: --dart-define=ENABLE_LOGS=true
  static const bool enableLogs = bool.fromEnvironment('ENABLE_LOGS', defaultValue: false);

  /// Optional: use fake remote datasource instead of real API
  /// --dart-define=MOCK_API=true
  static const bool mockApi = bool.fromEnvironment('MOCK_API', defaultValue: true);

  bool get enableNetworkLogger {
    final allowedByFlavor = flavor == FlavorEnum.dev || flavor == FlavorEnum.staging;
    return allowedByFlavor && enableLogs;
  }

  static Future<void> init({required FlavorEnum flavor}) async {
    switch (flavor) {
      case FlavorEnum.dev:
        instance = AppConfig._(
          flavor: flavor,
          baseUrl: 'https://api-dev.example.com',
        );
        break;
      case FlavorEnum.staging:
        instance = AppConfig._(
          flavor: flavor,
          baseUrl: 'https://api-stg.example.com',
        );
        break;
      case FlavorEnum.production:
        instance = AppConfig._(
          flavor: flavor,
          baseUrl: 'https://api.example.com',
        );
        break;
    }
  }
}
