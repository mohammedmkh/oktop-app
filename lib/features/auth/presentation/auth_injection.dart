import 'package:oktop_app/core/services/service_locator.dart';
import 'package:oktop_app/features/auth/data/datasources/user_local_data_source.dart';
import 'package:oktop_app/features/auth/data/datasources/user_remote_data_source.dart';
import 'package:oktop_app/features/auth/data/repositories/user_repository_impl.dart';
import 'package:oktop_app/features/auth/domain/repositories/user_repository.dart';
import 'package:oktop_app/features/auth/domain/usecases/login_usecase.dart';
import 'package:oktop_app/features/auth/domain/usecases/resetpassword_usecase.dart';
import 'package:oktop_app/features/auth/domain/usecases/signup_usecase.dart';
import 'package:oktop_app/features/auth/presentation/auth_cubit/cubit/auth_cubit.dart';

void initAuthDependencies() {
  // 1. Data Sources
  getIt.registerLazySingleton<UserRemoteDataSource>(
    () => UserRemoteDataSource(api: getIt()),
  );
  getIt.registerLazySingleton<UserLocalDataSource>(
    () => UserLocalDataSource(cache: getIt()),
  );

  // 2. Repository
  getIt.registerLazySingleton<UserRepository>(
    () => UserRepositoryImpl(
      remoteDataSource: getIt(),
      localDataSource: getIt(),
      networkInfo: getIt(),
    ),
  );

  // 3. Use Cases
  getIt.registerLazySingleton(() => LogInUseCase(repository: getIt()));
  getIt.registerLazySingleton(() => SignUpUseCase(repository: getIt()));
  getIt.registerLazySingleton(() => ResetpasswordUseCase(repository: getIt()));

  // 4. Cubit
  getIt.registerFactory<AuthCubit>(
    () => AuthCubit(
      loginUseCase: getIt(),
      signupUseCase: getIt(),
      resetPasswordUseCase: getIt(),
    ),
  );
}
