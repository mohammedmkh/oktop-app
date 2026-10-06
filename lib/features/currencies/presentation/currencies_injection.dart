import 'package:oktop_app/core/services/service_locator.dart';
import 'package:oktop_app/features/currencies/data/repositories/currencies_repository_impl.dart';
import 'package:oktop_app/features/currencies/domain/repositories/currencies_repository.dart';
import 'package:oktop_app/features/currencies/domain/usecases/currencies_usecases.dart';
import 'package:oktop_app/features/currencies/presentation/cubit/currencies_cubit.dart';

void initCurrenciesDependencies() {
  getIt.registerLazySingleton<CurrenciesRepository>(
    () => CurrenciesRepositoryImpl(
      db: getIt(),
      state: getIt(),
      api: getIt(),
      networkInfo: getIt(),
    ),
  );
  getIt.registerLazySingleton(
      () => WatchCurrenciesUseCase(repository: getIt()));
  getIt.registerLazySingleton(() => SaveCurrenciesUseCase(repository: getIt()));
  getIt
      .registerLazySingleton(() => SaveOpeningCashUseCase(repository: getIt()));
  getIt.registerFactory(() => CurrenciesCubit(
        watchCurrenciesUseCase: getIt(),
        saveCurrenciesUseCase: getIt(),
      ));
}
