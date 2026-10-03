import 'package:dio/dio.dart';

/// Where the API lives. Set it when running or building:
///   flutter run --dart-define=API_BASE_URL=http://192.168.1.20:3000/
/// The default reaches a backend on the computer from the Android *emulator*; a real phone needs the computer's
/// address on the same Wi-Fi.
abstract class ApiConfig {
  /// Sent at login with the device (`device.appVersion`); keep in step with `version:` in pubspec.yaml.
  static const String appVersion = '1.0.0';

  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:3000/',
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
        headers: {'Accept': 'application/json', 'Accept-Language': 'ar'},
      );
}
