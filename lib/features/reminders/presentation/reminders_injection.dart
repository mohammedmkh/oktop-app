import 'package:oktop_app/core/database/local/app_database.dart';
import 'package:oktop_app/core/services/service_locator.dart';
import 'package:oktop_app/features/reminders/data/local_notifications_scheduler.dart';
import 'package:oktop_app/features/reminders/data/reminders_repository_impl.dart';
import 'package:oktop_app/features/reminders/domain/repositories/reminder_scheduler.dart';
import 'package:oktop_app/features/reminders/domain/repositories/reminders_repository.dart';
import 'package:oktop_app/features/reminders/presentation/cubit/reminders_cubit.dart';

void initRemindersDependencies() {
  getIt.registerLazySingleton<ReminderScheduler>(
      () => LocalNotificationsScheduler());
  getIt.registerLazySingleton<RemindersRepository>(
    () => RemindersRepositoryImpl(
      db: getIt<AppDatabase>(),
      state: getIt(),
      customers: getIt(),
      scheduler: getIt(),
    ),
  );
  getIt.registerFactory(() => RemindersCubit(repository: getIt()));
}
