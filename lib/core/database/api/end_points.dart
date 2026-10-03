/// Paths of the backend API (`../backend/contracts/openapi.json`), relative to `ApiConfig.baseUrl`.
/// Add a path here in the task that first uses it.
abstract class EndPoints {
  // auth
  static const String login = 'v1/auth/login';
  static const String refresh = 'v1/auth/refresh';
}
