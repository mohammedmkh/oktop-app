/// Paths of the backend API (`../backend/contracts/openapi.json`), relative to `ApiConfig.baseUrl`.
/// Add a path here in the task that first uses it.
abstract class EndPoints {
  // auth
  static const String login = 'v1/auth/login';
  static const String changePassword = 'v1/auth/change-password';
  static const String refresh = 'v1/auth/refresh';

  static const String logout = 'v1/auth/logout';

  // ledger
  static const String ledgerSetup = 'v1/ledger/setup';
  static const String ledgerCurrencies = 'v1/ledger/currencies';

  // the business's settings (opening cash...)
  static const String settings = 'v1/settings';

  // entries older than the phone keeps, read online
  static const String transactions = 'v1/transactions';

  // captures (photographed notebook pages)
  static const String captures = 'v1/captures';
  static String capture(String id) => 'v1/captures/$id';
  static String captureRetry(String id) => 'v1/captures/$id/retry';
  static String captureDiscard(String id) => 'v1/captures/$id/discard';

  // mobile sync
  static const String bootstrap = 'v1/app/bootstrap';
  static const String bootstrapEntries = 'v1/app/bootstrap/entries';
  static const String syncPull = 'v1/app/sync/pull';
  static const String booksToday = 'v1/app/books/today';
  static const String syncPush = 'v1/app/sync/push';
}
