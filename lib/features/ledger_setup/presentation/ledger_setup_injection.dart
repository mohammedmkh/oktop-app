import 'package:oktop_app/core/services/service_locator.dart';
import 'package:oktop_app/features/ledger_setup/data/datasources/ledger_setup_remote_data_source.dart';
import 'package:oktop_app/features/ledger_setup/data/repositories/ledger_setup_repository_impl.dart';
import 'package:oktop_app/features/ledger_setup/domain/repositories/ledger_setup_repository.dart';
import 'package:oktop_app/features/ledger_setup/domain/usecases/ledger_setup_usecases.dart';
import 'package:oktop_app/features/ledger_setup/presentation/cubit/ledger_gate_cubit.dart';
import 'package:oktop_app/features/ledger_setup/presentation/cubit/ledger_setup_cubit.dart';

void initLedgerSetupDependencies() {
  // 1. Data Sources
  getIt.registerLazySingleton(() => LedgerSetupRemoteDataSource(getIt()));

  // 2. Repository
  getIt.registerLazySingleton<LedgerSetupRepository>(
    () => LedgerSetupRepositoryImpl(
      networkInfo: getIt(),
      remote: getIt(),
      sync: getIt(),
      db: getIt(),
    ),
  );

  // 3. Use Cases
  getIt.registerLazySingleton(() => CheckLedgerUseCase(repository: getIt()));
  getIt.registerLazySingleton(() => SetupLedgerUseCase(repository: getIt()));

  // 4. Cubits
  getIt.registerFactory(() => LedgerGateCubit(checkLedgerUseCase: getIt()));
  getIt.registerFactory(() => LedgerSetupCubit(
        setupLedgerUseCase: getIt(),
        saveOpeningCashUseCase: getIt(),
        watchCurrenciesUseCase: getIt(),
      ));
}
