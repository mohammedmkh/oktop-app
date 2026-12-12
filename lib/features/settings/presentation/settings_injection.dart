import 'package:oktop_app/core/database/local/app_database.dart';
import 'package:oktop_app/core/services/service_locator.dart';
import 'package:oktop_app/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:oktop_app/features/settings/domain/repositories/settings_repository.dart';
import 'package:oktop_app/features/settings/domain/usecases/get_business_info_usecase.dart';
import 'package:oktop_app/features/settings/presentation/cubit/business_info_cubit.dart';

void initSettingsDependencies() {
  // 1. Repository (reads the phone's database)
  getIt.registerLazySingleton<SettingsRepository>(
      () => SettingsRepositoryImpl(
          db: getIt<AppDatabase>(),
          state: getIt(),
          api: getIt(),
          networkInfo: getIt()));

  // 2. Use Cases
  getIt
      .registerLazySingleton(() => GetBusinessInfoUseCase(repository: getIt()));

  getIt.registerLazySingleton(
      () => SaveMonthlyDebtLimitUseCase(repository: getIt()));

  getIt.registerLazySingleton(
      () => SaveHiddenCurrenciesUseCase(repository: getIt()));

  // 3. Cubit
  getIt.registerFactory(() => BusinessInfoCubit(
      getBusinessInfoUseCase: getIt(), saveMonthlyDebtLimitUseCase: getIt(),
      saveHiddenCurrenciesUseCase: getIt()));
}
