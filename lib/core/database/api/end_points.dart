/// Paths of the backend API (`../backend/contracts/openapi.json`), relative to `ApiConfig.baseUrl`.
/// Add a path here in the task that first uses it.
abstract class EndPoints {
  // auth
  static const String login = 'v1/auth/login';
  static const String refresh = 'v1/auth/refresh';

  static const String logout = 'v1/auth/logout';

  // ledger
  static const String ledgerSetup = 'v1/ledger/setup';

  // mobile sync
  static const String bootstrap = 'v1/app/bootstrap';
  static const String syncPull = 'v1/app/sync/pull';
  static const String syncPush = 'v1/app/sync/push';
}
