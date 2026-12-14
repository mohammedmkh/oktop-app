import 'package:oktop_app/core/database/local/app_database.dart';
import 'package:oktop_app/core/services/service_locator.dart';
import 'package:oktop_app/features/notifications/data/notifications_repository_impl.dart';
import 'package:oktop_app/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:oktop_app/features/notifications/domain/usecases/notifications_usecases.dart';
import 'package:oktop_app/features/notifications/presentation/cubit/notifications_cubit.dart';

void initNotificationsDependencies() {
  getIt.registerLazySingleton<NotificationsRepository>(
    () => NotificationsRepositoryImpl(
      db: getIt<AppDatabase>(),
      state: getIt(),
      reminders: getIt(),
      sync: getIt(),
    ),
  );
  getIt.registerLazySingleton(() => WatchNoticesUseCase(repository: getIt()));
  getIt
      .registerLazySingleton(() => MarkNoticesReadUseCase(repository: getIt()));
  getIt.registerLazySingleton(() => ClearNoticesUseCase(repository: getIt()));
  getIt.registerFactory(() => NotificationsCubit(
      watchNoticesUseCase: getIt(),
      markNoticesReadUseCase: getIt(),
      clearNoticesUseCase: getIt()));
}
