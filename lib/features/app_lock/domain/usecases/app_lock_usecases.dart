import 'package:oktop_app/features/app_lock/domain/repositories/app_lock_repository.dart';

/// Should the app be locked now? Only while the lock is on and the phone still has something to ask: a phone whose
/// screen lock was removed is never shut out of its own notebook.
class MustLockUseCase {
  MustLockUseCase({required this.repository});

  final AppLockRepository repository;

  bool get enabled => repository.enabled;

  Future<bool> call() async =>
      repository.enabled && await repository.isSupported();
}

class UnlockUseCase {
  UnlockUseCase({required this.repository});

  final AppLockRepository repository;

  Future<bool> call(String reason) => repository.authenticate(reason);
}

/// Turns the lock on or off; either way the owner verifies first. `null` = the phone has no screen lock.
class ToggleAppLockUseCase {
  ToggleAppLockUseCase({required this.repository});

  final AppLockRepository repository;

  Future<bool?> call(String reason) async {
    if (!repository.enabled && !await repository.isSupported()) return null;
    if (await repository.authenticate(reason)) {
      await repository.setEnabled(!repository.enabled);
    }
    return repository.enabled;
  }
}
