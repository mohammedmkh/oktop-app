import 'package:local_auth/local_auth.dart';
import 'package:oktop_app/core/database/cache/cache_helper.dart';
import 'package:oktop_app/features/app_lock/domain/repositories/app_lock_repository.dart';

class AppLockRepositoryImpl extends AppLockRepository {
  AppLockRepositoryImpl({required this.cache, required this.auth});

  static const _key = 'app_lock';

  final CacheHelper cache;
  final LocalAuthentication auth;

  @override
  bool get enabled => cache.getData(key: _key) == true;

  @override
  Future<void> setEnabled(bool value) async =>
      cache.saveData(key: _key, value: value);

  @override
  Future<bool> isSupported() async {
    try {
      return await auth.isDeviceSupported();
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> authenticate(String reason) async {
    try {
      // not biometric only: the phone's pin or pattern opens it too. Never persistAcrossBackgrounding: on older
      // Android the check is the system's own screen, so the app pauses, and the plugin would throw the success away
      // and ask again, several times over. A cancelled check leaves the «فتح» button.
      return await auth.authenticate(localizedReason: reason);
    } catch (_) {
      return false;
    }
  }
}
