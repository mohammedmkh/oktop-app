import 'package:oktop_app/core/services/service_locator.dart';
import 'package:oktop_app/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:oktop_app/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:oktop_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:oktop_app/features/auth/domain/usecases/change_password_usecase.dart';
import 'package:oktop_app/features/auth/domain/usecases/login_usecase.dart';
import 'package:oktop_app/features/auth/domain/usecases/logout_usecase.dart';
import 'package:oktop_app/features/auth/presentation/cubit/change_password_cubit.dart';
import 'package:oktop_app/features/auth/presentation/cubit/login_cubit.dart';
import 'package:oktop_app/features/auth/presentation/cubit/logout_cubit.dart';

void initAuthDependencies() {
  // 1. Data Sources
  getIt.registerLazySingleton(() => AuthRemoteDataSource(getIt()));

  // 2. Repository
  getIt.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      networkInfo: getIt(),
      remote: getIt(),
      tokens: getIt(),
      deviceId: getIt(),
      syncState: getIt(),
      sync: getIt(),
    ),
  );

  // 3. Use Cases
  getIt.registerLazySingleton(() => LoginUseCase(repository: getIt()));
  getIt.registerLazySingleton(() => LogoutUseCase(repository: getIt()));
  getIt.registerLazySingleton(() => ChangePasswordUseCase(repository: getIt()));

  // 4. Cubits
  getIt.registerFactory(() => LoginCubit(loginUseCase: getIt()));
  getIt.registerFactory(() => LogoutCubit(logoutUseCase: getIt()));
  getIt.registerFactory(
      () => ChangePasswordCubit(changePasswordUseCase: getIt()));
}
