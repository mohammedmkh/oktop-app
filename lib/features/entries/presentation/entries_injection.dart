import 'package:oktop_app/core/database/local/app_database.dart';
import 'package:oktop_app/core/services/service_locator.dart';
import 'package:oktop_app/features/entries/data/repositories/entries_repository_impl.dart';
import 'package:oktop_app/features/entries/domain/repositories/entries_repository.dart';
import 'package:oktop_app/features/entries/domain/usecases/watch_recent_entries_usecase.dart';
import 'package:oktop_app/features/entries/presentation/cubit/recent_entries_cubit.dart';

void initEntriesDependencies() {
  // 1. Repository (reads the phone's database)
  getIt.registerLazySingleton<EntriesRepository>(
      () => EntriesRepositoryImpl(db: getIt<AppDatabase>()));

  // 2. Use Cases
  getIt.registerLazySingleton(
      () => WatchRecentEntriesUseCase(repository: getIt()));

  // 3. Cubit
  getIt.registerFactory(
      () => RecentEntriesCubit(watchRecentEntriesUseCase: getIt()));
}
