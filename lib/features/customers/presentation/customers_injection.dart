import 'package:oktop_app/core/database/local/app_database.dart';
import 'package:oktop_app/core/services/service_locator.dart';
import 'package:oktop_app/features/customers/data/repositories/customers_repository_impl.dart';
import 'package:oktop_app/features/customers/domain/repositories/customers_repository.dart';
import 'package:oktop_app/features/customers/domain/usecases/customers_usecases.dart';
import 'package:oktop_app/features/customers/presentation/cubit/customers_cubits.dart';

void initCustomersDependencies() {
  // 1. Repository (reads the phone's database)
  getIt.registerLazySingleton<CustomersRepository>(
      () => CustomersRepositoryImpl(db: getIt<AppDatabase>(), state: getIt()));

  // 2. Use Cases
  getIt.registerLazySingleton(() => WatchCustomersUseCase(repository: getIt()));
  getIt.registerLazySingleton(() => WatchCustomerUseCase(repository: getIt()));

  // 3. Cubits
  getIt.registerFactory(
      () => CustomersListCubit(watchCustomersUseCase: getIt()));
  getIt.registerFactory(() => CustomerCubit(
        watchCustomerUseCase: getIt(),
        watchEntriesUseCase: getIt(),
        fetchOnlineEntriesUseCase: getIt(),
        getLocalWindowDaysUseCase: getIt(),
      ));
}
