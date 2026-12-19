import 'dart:math';

import 'package:oktop_app/core/database/local/app_database.dart';
import 'package:oktop_app/core/services/service_locator.dart';
import 'package:oktop_app/features/sync/data/datasources/changes_applier.dart';
import 'package:oktop_app/features/sync/data/datasources/entries_limit.dart';
import 'package:oktop_app/features/sync/data/datasources/outbox_store.dart';
import 'package:oktop_app/features/sync/data/datasources/sync_remote_data_source.dart';
import 'package:oktop_app/features/sync/data/datasources/sync_state_store.dart';
import 'package:oktop_app/features/sync/data/repositories/sync_repository_impl.dart';
import 'package:oktop_app/features/sync/domain/logic/subscription_access.dart';
import 'package:oktop_app/features/sync/domain/repositories/sync_repository.dart';
import 'package:oktop_app/features/sync/domain/usecases/schedule_subscription_notices_usecase.dart';
import 'package:oktop_app/features/sync/domain/usecases/watch_access_usecase.dart';
import 'package:oktop_app/features/sync/presentation/cubit/subscription_cubit.dart';
import 'package:oktop_app/features/sync/domain/usecases/sync_info_usecase.dart';
import 'package:oktop_app/features/sync/domain/usecases/sync_now_usecase.dart';
import 'package:oktop_app/features/sync/domain/usecases/watch_sync_progress_usecase.dart';
import 'package:oktop_app/features/sync/presentation/cubit/personal_cubit.dart';
import 'package:oktop_app/features/sync/presentation/cubit/sync_cubit.dart';

void initSyncDependencies() {
  // 1. Data Sources
  getIt.registerLazySingleton(() => SyncRemoteDataSource(getIt()));
  getIt.registerLazySingleton(() => ChangesApplier(getIt<AppDatabase>()));
  getIt.registerLazySingleton(() => SyncStateStore(getIt<AppDatabase>()));
  getIt.registerLazySingleton(() => OutboxStore(
        getIt<AppDatabase>(),
        // the dates the last sync brought: nothing new is recorded after the extra day, with or without internet
        readOnly: () async {
          final e = await getIt<SyncStateStore>()
              .readJson(SyncStateStore.entitlementsKey);
          return SubscriptionAccess.of(e, DateTime.now()).blocked;
        },
      ));
  getIt.registerLazySingleton(
      () => EntriesLimit(getIt<AppDatabase>(), getIt<SyncStateStore>()));

  // 2. Repository
  getIt.registerLazySingleton<SyncRepository>(
    () => SyncRepositoryImpl(
      networkInfo: getIt(),
      remote: getIt(),
      applier: getIt(),
      state: getIt(),
      outbox: getIt(),
      session: getIt(),
    ),
  );

  // 3. Use Cases
  getIt.registerLazySingleton(() => SyncNowUseCase(repository: getIt()));
  getIt.registerLazySingleton(() => SyncInfoUseCase(repository: getIt()));
  getIt.registerLazySingleton(
      () => WatchSyncProgressUseCase(repository: getIt()));

  // 4. Cubit: one for the whole app, the status is the same on every screen
  getIt.registerLazySingleton<SyncCubit>(
    () => SyncCubit(
      syncNowUseCase: getIt(),
      syncInfoUseCase: getIt(),
      connectivity: getIt(),
      watchSyncProgressUseCase: getIt(),
      // calm sync: the operator's delay plus a random extra, so phones do not all sync in the same second
      pacing: () async {
        final p = await getIt<SyncStateStore>().pacing;
        final extra = p.jitter > 0 ? Random().nextInt(p.jitter * 1000 + 1) : 0;
        return Duration(seconds: p.delay, milliseconds: extra);
      },
    ),
  );
  getIt.registerLazySingleton(
      () => WatchCaptureEnabledUseCase(repository: getIt()));
  getIt.registerLazySingleton(
      () => WatchVoiceEnabledUseCase(repository: getIt()));
  getIt.registerLazySingleton(() => WatchPersonalUseCase(repository: getIt()));
  getIt.registerLazySingleton(
      () => PersonalCubit(watchPersonalUseCase: getIt()));
  getIt.registerLazySingleton(() => WatchAccessUseCase(repository: getIt()));
  getIt.registerLazySingleton(() =>
      ScheduleSubscriptionNoticesUseCase(scheduler: getIt(), cache: getIt()));
  getIt.registerFactory(() => SubscriptionCubit(
      watchAccessUseCase: getIt(), scheduleNoticesUseCase: getIt()));
}
