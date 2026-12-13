import 'package:local_auth/local_auth.dart';
import 'package:oktop_app/core/services/service_locator.dart';
import 'package:oktop_app/features/app_lock/data/repositories/app_lock_repository_impl.dart';
import 'package:oktop_app/features/app_lock/domain/repositories/app_lock_repository.dart';
import 'package:oktop_app/features/app_lock/domain/usecases/app_lock_usecases.dart';
import 'package:oktop_app/features/app_lock/presentation/cubit/app_lock_cubit.dart';

void initAppLockDependencies() {
  getIt.registerLazySingleton<AppLockRepository>(
      () => AppLockRepositoryImpl(cache: getIt(), auth: LocalAuthentication()));
  getIt.registerLazySingleton(() => MustLockUseCase(repository: getIt()));
  getIt.registerLazySingleton(() => UnlockUseCase(repository: getIt()));
  getIt.registerLazySingleton(() => ToggleAppLockUseCase(repository: getIt()));
  // one for the whole app, as the gate and the settings row share it
  getIt.registerLazySingleton(() => AppLockCubit(
        mustLockUseCase: getIt(),
        unlockUseCase: getIt(),
        toggleAppLockUseCase: getIt(),
      ));
}
