import 'package:oktop_app/core/database/local/app_database.dart';
import 'package:oktop_app/core/services/service_locator.dart';
import 'package:oktop_app/features/entries/data/repositories/entries_repository_impl.dart';
import 'package:oktop_app/features/entries/domain/repositories/entries_repository.dart';
import 'package:oktop_app/features/entries/domain/usecases/entries_usecases.dart';
import 'package:oktop_app/features/entries/presentation/cubit/entries_list_cubit.dart';
import 'package:oktop_app/features/entries/presentation/cubit/entry_details_cubit.dart';
import 'package:oktop_app/features/entries/presentation/cubit/trash_cubit.dart';
import 'package:oktop_app/features/entries/presentation/cubit/entry_form_cubit.dart';

void initEntriesDependencies() {
  // 1. Repository (reads and writes the phone's database, and queues what must be sent)
  getIt.registerLazySingleton<EntriesRepository>(
    () => EntriesRepositoryImpl(
      db: getIt<AppDatabase>(),
      outbox: getIt(),
      state: getIt(),
      currenciesRepository: getIt(),
      limit: getIt(),
      api: getIt(),
      networkInfo: getIt(),
    ),
  );

  // 2. Use Cases
  getIt.registerLazySingleton(() => WatchEntriesUseCase(repository: getIt()));
  getIt.registerLazySingleton(() => WatchEntryUseCase(repository: getIt()));
  getIt.registerLazySingleton(
      () => WatchVoidedEntriesUseCase(repository: getIt()));
  getIt.registerLazySingleton(
      () => DeleteEntryForeverUseCase(repository: getIt()));
  getIt.registerLazySingleton(
      () => FetchOnlineEntriesUseCase(repository: getIt()));
  getIt.registerLazySingleton(
      () => GetLocalWindowDaysUseCase(repository: getIt()));
  getIt.registerLazySingleton(
      () => GetEntryFormContextUseCase(repository: getIt()));
  getIt.registerLazySingleton(() => FindContactsUseCase(repository: getIt()));
  getIt.registerLazySingleton(() => AddEntryUseCase(repository: getIt()));
  getIt.registerLazySingleton(() => EditEntryUseCase(repository: getIt()));
  getIt.registerLazySingleton(() => SetEntryStatusUseCase(repository: getIt()));
  getIt.registerLazySingleton(
      () => ResolveDuplicateUseCase(repository: getIt()));

  // 3. Cubits
  getIt.registerFactory(() => EntriesListCubit(
        watchEntriesUseCase: getIt(),
        getLocalWindowDaysUseCase: getIt(),
        fetchOnlineEntriesUseCase: getIt(),
      ));
  getIt.registerFactory(() => EntryFormCubit(
        getEntryFormContextUseCase: getIt(),
        findContactsUseCase: getIt(),
        addEntryUseCase: getIt(),
        editEntryUseCase: getIt(),
      ));
  getIt.registerFactory(() => TrashCubit(
        watchVoidedUseCase: getIt(),
        deleteForeverUseCase: getIt(),
      ));
  getIt.registerFactory(() => EntryDetailsCubit(
        watchEntryUseCase: getIt(),
        getEntryFormContextUseCase: getIt(),
        setEntryStatusUseCase: getIt(),
        resolveDuplicateUseCase: getIt(),
        deleteForeverUseCase: getIt(),
      ));
}
