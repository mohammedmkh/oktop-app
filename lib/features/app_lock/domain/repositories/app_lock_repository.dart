/// The app's lock: the phone's own fingerprint, pin or pattern (Z228). No code of the app's own.
abstract class AppLockRepository {
  bool get enabled;

  Future<void> setEnabled(bool value);

  /// The phone has a fingerprint or a screen lock to ask for.
  Future<bool> isSupported();

  /// Asks the phone to verify its owner; `false` when refused or cancelled.
  Future<bool> authenticate(String reason);
}
