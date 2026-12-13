import 'package:flutter_test/flutter_test.dart';
import 'package:oktop_app/features/app_lock/domain/repositories/app_lock_repository.dart';
import 'package:oktop_app/features/app_lock/domain/usecases/app_lock_usecases.dart';
import 'package:oktop_app/features/app_lock/presentation/cubit/app_lock_cubit.dart';

class _Lock extends AppLockRepository {
  bool supported = true;
  @override
  bool get enabled => true;
  @override
  Future<void> setEnabled(bool value) async {}
  @override
  Future<bool> isSupported() async => supported;
  @override
  Future<bool> authenticate(String reason) async => true;
}

void main() {
  test(
      'locks on opening and after a long absence; never shuts out a phone with no screen lock',
      () async {
    final repo = _Lock();
    var now = DateTime(2026, 12, 13, 10);
    final cubit = AppLockCubit(
      mustLockUseCase: MustLockUseCase(repository: repo),
      unlockUseCase: UnlockUseCase(repository: repo),
      toggleAppLockUseCase: ToggleAppLockUseCase(repository: repo),
      clock: () => now,
    );
    expect(cubit.state.locked, isTrue);
    await cubit.unlock('r');
    expect(cubit.state.locked, isFalse);

    // a quick look elsewhere does not ask again, a long one does
    cubit.left();
    now = now.add(const Duration(seconds: 30));
    await cubit.returned();
    expect(cubit.state.locked, isFalse);
    cubit.left();
    now = now.add(const Duration(minutes: 2));
    await cubit.returned();
    expect(cubit.state.locked, isTrue);

    repo.supported = false;
    await cubit.start();
    expect(cubit.state.locked, isFalse);
    await cubit.close();
  });
}
