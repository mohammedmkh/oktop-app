import 'package:dio/dio.dart';

/// Where the API lives. The default is the production server, so a plain build works for every merchant. To point a
/// build elsewhere (a test backend on the laptop, for example):
///   flutter build apk --dart-define=API_BASE_URL=https://your-server.example/
/// (the Android emulator reaches a backend on the computer at `http://10.0.2.2:3000/`).
abstract class ApiConfig {
  /// Sent at login with the device (`device.appVersion`); keep in step with `version:` in pubspec.yaml.
  static const String appVersion = '1.0.0';

  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://api.zadah.app/',
  );

  static const Duration connectTimeout = Duration(seconds: 20);

  /// Generous: a weak connection is normal, and a photo upload is slow.
  static const Duration receiveTimeout = Duration(seconds: 60);
  static const Duration sendTimeout = Duration(seconds: 60);

  /// The options of every Dio the app creates (the one with the auth interceptor and the plain one used to refresh).
  static BaseOptions get dioOptions => BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: connectTimeout,
        receiveTimeout: receiveTimeout,
        sendTimeout: sendTimeout,
        headers: {
          'Accept': 'application/json',
          'Accept-Language': 'ar',
          // ngrok's free plan shows a warning page to browsers; this header makes it answer the API directly
          'ngrok-skip-browser-warning': 'true',
        },
      );
}
