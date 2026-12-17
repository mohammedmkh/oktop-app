import 'package:oktop_app/features/customers/presentation/cubit/deleted_cubit.dart';
import 'package:oktop_app/core/database/local/app_database.dart';
import 'package:oktop_app/core/services/service_locator.dart';
import 'package:oktop_app/features/customers/data/repositories/customers_repository_impl.dart';
import 'package:oktop_app/features/customers/data/datasources/phone_contacts_source_impl.dart';
import 'package:oktop_app/features/customers/data/statement_repository_impl.dart';
import 'package:oktop_app/features/customers/domain/repositories/statement_repository.dart';
import 'package:oktop_app/features/customers/domain/usecases/statement_usecases.dart';
import 'package:oktop_app/features/customers/presentation/cubit/statement_cubit.dart';
import 'package:oktop_app/features/customers/domain/repositories/customers_repository.dart';
import 'package:oktop_app/features/customers/domain/repositories/phone_contacts_source.dart';
import 'package:oktop_app/features/customers/domain/usecases/customers_usecases.dart';
import 'package:oktop_app/features/customers/presentation/cubit/add_customer_cubit.dart';
import 'package:oktop_app/features/customers/presentation/cubit/customers_cubits.dart';

void initCustomersDependencies() {
  // 1. Repository (reads the phone's database)
  getIt.registerLazySingleton<CustomersRepository>(() =>
      CustomersRepositoryImpl(
          db: getIt<AppDatabase>(), state: getIt(), outbox: getIt()));
  getIt.registerLazySingleton<PhoneContactsSource>(
      () => PhoneContactsSourceImpl());

  // 2. Use Cases
  getIt.registerLazySingleton(() => WatchCustomersUseCase(repository: getIt()));
  getIt.registerLazySingleton(() => WatchCustomerUseCase(repository: getIt()));
  getIt.registerLazySingleton(() => AddCustomerUseCase(repository: getIt()));
  getIt.registerLazySingleton(() => DeleteCustomerUseCase(repository: getIt()));
  getIt.registerLazySingleton(() => EditCustomerUseCase(repository: getIt()));
  getIt.registerLazySingleton(() => FindLookalikesUseCase(repository: getIt()));
  getIt
      .registerLazySingleton(() => RestoreCustomerUseCase(repository: getIt()));

  getIt.registerLazySingleton(() => WatchDeletedUseCase(repository: getIt()));

  getIt.registerLazySingleton<StatementRepository>(
      () => StatementRepositoryImpl());
  getIt.registerLazySingleton(
      () => CollectStatementEntriesUseCase(repository: getIt()));
  getIt.registerLazySingleton(() => WriteStatementUseCase(repository: getIt()));

  // 3. Cubits
  getIt.registerFactory(() => DeletedCubit(
      watchDeletedUseCase: getIt(), restoreCustomerUseCase: getIt()));
  getIt.registerFactory(() => StatementCubit(
        collectStatementEntriesUseCase: getIt(),
        writeStatementUseCase: getIt(),
        getLocalWindowDaysUseCase: getIt(),
      ));
  getIt.registerFactory(() => CustomersListCubit(
      watchCustomersUseCase: getIt(),
      watchEntriesUseCase: getIt(),
      watchVoiceEnabledUseCase: getIt(),
      watchPersonalUseCase: getIt()));
  getIt.registerFactory(() => AddCustomerCubit(
        addCustomerUseCase: getIt(),
        contacts: getIt(),
      ));
  getIt.registerFactory(() => CustomerCubit(
        watchCustomerUseCase: getIt(),
        watchEntriesUseCase: getIt(),
        fetchOnlineEntriesUseCase: getIt(),
        getLocalWindowDaysUseCase: getIt(),
        deleteCustomerUseCase: getIt(),
        restoreCustomerUseCase: getIt(),
        editCustomerUseCase: getIt(),
        findLookalikesUseCase: getIt(),
      ));
}
