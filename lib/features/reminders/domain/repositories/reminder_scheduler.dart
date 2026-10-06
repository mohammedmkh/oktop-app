/// Shows a notification on a day, even when the app is closed. Local to the phone.
abstract class ReminderScheduler {
  /// Prepares the notifications (once, when the app opens).
  Future<void> init();

  /// Asks for the permission to show notifications; `true` when it is granted.
  Future<bool> requestPermission();

  /// Shows [title] and [body] at [when] (local time). [key] identifies it, so scheduling it again replaces it.
  Future<void> schedule(
      {required String key,
      required String title,
      required String body,
      required DateTime when});

  Future<void> cancel(String key);
}
